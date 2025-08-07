import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../shared/models/vad_config.dart';
import '../../shared/providers/vad_provider.dart';

/// VAD配置界面 (小屏幕优化)
class VadConfigScreen extends StatefulWidget {
  const VadConfigScreen({super.key});

  @override
  State<VadConfigScreen> createState() => _VadConfigScreenState();
}

class _VadConfigScreenState extends State<VadConfigScreen> {
  late VadConfig _config;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    // 从Provider获取当前配置来初始化界面
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vadProvider = Provider.of<VadProvider>(context, listen: false);
      setState(() {
        _config = vadProvider.currentConfig;
      });
    });
    _config = VadConfig.defaultConfig; // 临时默认值，会在addPostFrameCallback中更新
  }

  void _updateConfig(VadConfig newConfig) {
    setState(() {
      _config = newConfig;
      _hasChanges = true;
    });
  }

  void _saveConfig() {
    // 这里可以添加保存到本地存储的逻辑
    Navigator.pop(context, _config);
  }

  void _resetToDefault() {
    setState(() {
      _config = VadConfig.defaultConfig;
      _hasChanges = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'VAD配置',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _hasChanges ? _saveConfig : null,
            child: Text(
              '保存',
              style: TextStyle(
                color: _hasChanges ? Colors.green : Colors.grey,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 预设配置
            _buildPresetSection(),
            const SizedBox(height: 15),
            
            // 灵敏度调节
            _buildSensitivitySection(),
            const SizedBox(height: 15),
            
            // 时间参数调节
            _buildTimeParametersSection(),
            const SizedBox(height: 15),
            
            // 音频参数
            _buildAudioParametersSection(),
            const SizedBox(height: 20),
            
            // 重置按钮
            _buildResetButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetSection() {
    return Card(
      color: Colors.grey[900],
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '预设配置',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildPresetButton('默认', VadConfig.defaultConfig),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildPresetButton('高灵敏', VadConfig.highSensitivity),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildPresetButton('低灵敏', VadConfig.lowSensitivity),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetButton(String label, VadConfig preset) {
    return ElevatedButton(
      onPressed: () => _updateConfig(preset),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue.withOpacity(0.7),
        padding: const EdgeInsets.symmetric(vertical: 6),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  Widget _buildSensitivitySection() {
    return Card(
      color: Colors.grey[900],
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '灵敏度: ${(_config.sensitivity * 100).toInt()}%',
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
            ),
            Slider(
              value: _config.sensitivity,
              min: 0.1,
              max: 1.0,
              divisions: 9,
              activeColor: Colors.green,
              onChanged: (value) {
                _updateConfig(_config.copyWith(sensitivity: value));
              },
            ),
            const Text(
              '高灵敏度：更容易检测到轻微语音\n低灵敏度：减少误检，适合噪音环境',
              style: TextStyle(color: Colors.grey, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeParametersSection() {
    return Card(
      color: Colors.grey[900],
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '时间参数',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            
            // 静默时间
            Text(
              '静默时间: ${_config.silenceDurationMs}ms',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
            Slider(
              value: _config.silenceDurationMs.toDouble(),
              min: 100,
              max: 1000,
              divisions: 18,
              activeColor: Colors.blue,
              onChanged: (value) {
                _updateConfig(_config.copyWith(silenceDurationMs: value.toInt()));
              },
            ),
            
            const SizedBox(height: 8),
            
            // 语音时间
            Text(
              '语音时间: ${_config.speechDurationMs}ms',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
            Slider(
              value: _config.speechDurationMs.toDouble(),
              min: 20,
              max: 200,
              divisions: 18,
              activeColor: Colors.orange,
              onChanged: (value) {
                _updateConfig(_config.copyWith(speechDurationMs: value.toInt()));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioParametersSection() {
    return Card(
      color: Colors.grey[900],
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '音频参数',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildInfoRow('采样率', '${_config.sampleRate} Hz'),
            _buildInfoRow('帧大小', '${_config.frameSize}'),
            _buildInfoRow('VAD模式', _config.vadMode),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildResetButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _resetToDefault,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red.withOpacity(0.7),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        child: const Text(
          '重置为默认',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
    );
  }
}