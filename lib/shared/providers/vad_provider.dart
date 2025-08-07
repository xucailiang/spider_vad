import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/simple_vad_service.dart';
import '../services/config_storage_service.dart';
import '../models/vad_config.dart';

/// VAD状态管理Provider
class VadProvider extends ChangeNotifier {
  final SimpleVadService _vadService = SimpleVadService();
  
  // 状态
  bool _isRecording = false;
  bool _isSpeechDetected = false;
  double _audioLevel = 0.0;
  String? _errorMessage;
  VadConfig _currentConfig = VadConfig.defaultConfig;
  bool _isInitialized = false;
  
  // Stream订阅
  StreamSubscription<bool>? _speechSubscription;
  StreamSubscription<double>? _audioLevelSubscription;
  
  /// 初始化Provider，加载保存的配置
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      final savedConfig = await ConfigStorageService.loadConfig();
      if (savedConfig != null) {
        _currentConfig = savedConfig;
        print('📖 已加载保存的配置: $_currentConfig');
      } else {
        print('📖 使用默认配置: $_currentConfig');
      }
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      print('❌ 加载配置失败: $e');
      _isInitialized = true;
      notifyListeners();
    }
  }

  // Getters
  bool get isRecording => _isRecording;
  bool get isSpeechDetected => _isSpeechDetected;
  double get audioLevel => _audioLevel;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  VadConfig get currentConfig => _currentConfig;
  bool get isInitialized => _isInitialized;

  /// 开始VAD检测
  Future<void> startVad() async {
    try {
      _clearError();
      
      final success = await _vadService.start();
      if (success) {
        _isRecording = true;
        _listenToVadResults();
        notifyListeners();
      } else {
        _setError('启动VAD检测失败');
      }
    } catch (e) {
      _setError('启动失败: $e');
    }
  }

  /// 停止VAD检测
  Future<void> stopVad() async {
    try {
      await _vadService.stop();
      _stopListening();
      _isRecording = false;
      _isSpeechDetected = false;
      _audioLevel = 0.0;
      _clearError();
      notifyListeners();
    } catch (e) {
      _setError('停止失败: $e');
    }
  }

  /// 切换VAD状态
  Future<void> toggleVad() async {
    if (_isRecording) {
      await stopVad();
    } else {
      await startVad();
    }
  }

  /// 监听VAD结果
  void _listenToVadResults() {
    _speechSubscription = _vadService.speechDetectedStream.listen(
      (isSpeech) {
        _isSpeechDetected = isSpeech;
        notifyListeners();
      },
      onError: (error) {
        _setError('语音检测错误: $error');
      },
    );

    _audioLevelSubscription = _vadService.audioLevelStream.listen(
      (level) {
        _audioLevel = level;
        notifyListeners();
      },
      onError: (error) {
        _setError('音频级别检测错误: $error');
      },
    );
  }

  /// 停止监听
  void _stopListening() {
    _speechSubscription?.cancel();
    _audioLevelSubscription?.cancel();
    _speechSubscription = null;
    _audioLevelSubscription = null;
  }

  /// 设置错误信息
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// 清除错误信息
  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// 清除错误（供UI调用）
  void clearError() {
    _clearError();
  }

  /// 更新VAD配置
  Future<void> updateConfig(VadConfig newConfig) async {
    try {
      _clearError();
      
      // 如果正在录音，需要先停止
      final wasRecording = _isRecording;
      if (wasRecording) {
        await stopVad();
      }
      
      // 更新配置
      _currentConfig = newConfig;
      await _vadService.updateConfig(newConfig);
      
      // 保存配置到本地存储
      final saveSuccess = await ConfigStorageService.saveConfig(newConfig);
      if (!saveSuccess) {
        print('⚠️ 配置保存失败，但VAD配置仍然生效');
      }
      
      // 如果之前在录音，重新开始
      if (wasRecording) {
        await startVad();
      }
      
      notifyListeners();
      print('✅ VAD配置已更新并保存: $newConfig');
    } catch (e) {
      _setError('配置更新失败: $e');
    }
  }

  @override
  void dispose() {
    _stopListening();
    _vadService.dispose();
    super.dispose();
  }
}