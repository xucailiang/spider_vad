import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import '../models/vad_result.dart';
import '../models/vad_config.dart';
import '../../core/constants/app_constants.dart';

/// 简化版VAD录音检测服务
class SimpleVadService {
  static final SimpleVadService _instance = SimpleVadService._internal();
  factory SimpleVadService() => _instance;
  SimpleVadService._internal();

  // Platform Channel
  static const MethodChannel _methodChannel = MethodChannel(AppConstants.vadChannelName);

  // 录音器
  final AudioRecorder _recorder = AudioRecorder();
  
  // Streams
  StreamSubscription<Uint8List>? _audioSubscription;
  final StreamController<bool> _speechDetectedController = StreamController<bool>.broadcast();
  final StreamController<double> _audioLevelController = StreamController<double>.broadcast();
  
  // 状态
  bool _isRecording = false;
  bool _isVadInitialized = false;
  VadConfig _currentConfig = VadConfig.defaultConfig;

  /// 语音检测状态流 (true: 检测到语音, false: 静默)
  Stream<bool> get speechDetectedStream => _speechDetectedController.stream;
  
  /// 音频音量级别流 (0.0 - 1.0)
  Stream<double> get audioLevelStream => _audioLevelController.stream;
  
  /// 是否正在录音
  bool get isRecording => _isRecording;
  VadConfig get currentConfig => _currentConfig;

  /// 初始化VAD
  Future<bool> _initializeVad() async {
    try {
      if (_isVadInitialized) return true;

      final result = await _methodChannel.invokeMethod(
        AppConstants.methodInitVad,
        {
          'sampleRate': _currentConfig.sampleRate,
          'frameSize': _currentConfig.frameSize,
          'mode': _currentConfig.vadMode,
          'silenceDurationMs': _currentConfig.silenceDurationMs,
          'speechDurationMs': _currentConfig.speechDurationMs,
          'sensitivity': _currentConfig.sensitivity,
        },
      );

      _isVadInitialized = result == true;
      return _isVadInitialized;
    } catch (e) {
      print('VAD初始化失败: $e');
      return false;
    }
  }

  /// 检查录音权限
  Future<bool> _checkPermissions() async {
    try {
      final microphoneStatus = await Permission.microphone.status;
      if (microphoneStatus.isDenied) {
        final result = await Permission.microphone.request();
        return result.isGranted;
      }
      return microphoneStatus.isGranted;
    } catch (e) {
      print('权限检查失败: $e');
      return false;
    }
  }

  /// 开始VAD检测
  Future<bool> start() async {
    try {
      if (_isRecording) return true;

      // 检查权限
      final hasPermissions = await _checkPermissions();
      if (!hasPermissions) {
        print('缺少录音权限');
        return false;
      }

      // 初始化VAD
      final vadInitialized = await _initializeVad();
      if (!vadInitialized) {
        print('VAD初始化失败');
        return false;
      }

      // 配置录音参数
      const config = RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: AppConstants.sampleRate,
        numChannels: AppConstants.audioChannels,
      );

      // 开始录音流
      final stream = await _recorder.startStream(config);
      
      // 监听音频数据流
      _audioSubscription = stream.listen(_processAudioData);

      _isRecording = true;
      return true;
    } catch (e) {
      print('开始VAD检测失败: $e');
      return false;
    }
  }

  /// 停止VAD检测
  Future<void> stop() async {
    try {
      if (!_isRecording) return;

      // 停止录音流
      await _audioSubscription?.cancel();
      _audioSubscription = null;

      // 停止录音器
      await _recorder.stop();
      
      _isRecording = false;
      
      // 发送静默状态
      _speechDetectedController.add(false);
      _audioLevelController.add(0.0);
    } catch (e) {
      print('停止VAD检测失败: $e');
    }
  }

  /// 处理音频数据并进行VAD检测
  Future<void> _processAudioData(Uint8List audioData) async {
    try {
      if (!_isVadInitialized || audioData.isEmpty) return;

      // 计算音频级别 (简单的RMS计算)
      final audioLevel = _calculateAudioLevel(audioData);
      _audioLevelController.add(audioLevel);

      // 调用原生VAD处理
      final result = await _methodChannel.invokeMethod(
        AppConstants.methodProcessAudio,
        {
          'audioData': audioData,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );

      if (result != null) {
        final vadResult = VadResult.fromMap(Map<String, dynamic>.from(result));
        _speechDetectedController.add(vadResult.isSpeech);
      }
    } catch (e) {
      print('音频处理失败: $e');
    }
  }

  /// 计算音频级别 (0.0 - 1.0)
  double _calculateAudioLevel(Uint8List audioData) {
    if (audioData.isEmpty) return 0.0;
    
    double sum = 0.0;
    for (int i = 0; i < audioData.length; i += 2) {
      if (i + 1 < audioData.length) {
        // 16位PCM数据
        int sample = audioData[i] | (audioData[i + 1] << 8);
        if (sample > 32767) sample -= 65536;
        sum += sample * sample;
      }
    }
    
    double rms = (audioData.length > 1) ? (sum / (audioData.length / 2)) : 0.0;
    double level = (rms > 0) ? (rms / (32767 * 32767)) : 0.0;
    return level.clamp(0.0, 1.0);
  }

  /// 更新VAD配置
  Future<void> updateConfig(VadConfig newConfig) async {
    try {
      print('🔧 更新VAD配置: $newConfig');
      
      // 保存新配置
      _currentConfig = newConfig;
      
      // 如果VAD已初始化，需要重新初始化
      if (_isVadInitialized) {
        // 释放当前VAD资源
        await _methodChannel.invokeMethod(AppConstants.methodReleaseVad);
        _isVadInitialized = false;
        
        // 重新初始化VAD
        await _initializeVad();
        print('✅ VAD模型已重新初始化');
      }
    } catch (e) {
      print('❌ VAD配置更新失败: $e');
      rethrow;
    }
  }

  /// 释放资源
  Future<void> dispose() async {
    await stop();
    if (_isVadInitialized) {
      try {
        await _methodChannel.invokeMethod(AppConstants.methodReleaseVad);
      } catch (e) {
        print('VAD资源释放失败: $e');
      }
    }
    await _speechDetectedController.close();
    await _audioLevelController.close();
    await _recorder.dispose();
  }
}