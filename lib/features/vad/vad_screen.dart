import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../shared/providers/vad_provider.dart';
import 'vad_config_screen.dart';

/// VAD检测主界面
class VadScreen extends StatelessWidget {
  const VadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'Spider VAD',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => _openConfigScreen(context),
            icon: const Icon(Icons.settings, color: Colors.white, size: 20),
            tooltip: '配置',
          ),
        ],
      ),
      body: Consumer<VadProvider>(
        builder: (context, vadProvider, child) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(
                  200.0, // 最小高度保底
                  MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    kToolbarHeight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                // 错误信息显示
                if (vadProvider.hasError) ...[
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0),
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.0),
                      border: Border.all(color: Colors.red),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error, color: Colors.red, size: 18),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: Text(
                            vadProvider.errorMessage!,
                            style: const TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                        IconButton(
                          onPressed: vadProvider.clearError,
                          icon: const Icon(Icons.close, color: Colors.red, size: 16),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                
                // 语音检测视觉效果 (小屏幕版本) - 居中
                Center(
                  child: VoiceVisualization(
                    isRecording: vadProvider.isRecording,
                    isSpeechDetected: vadProvider.isSpeechDetected,
                    audioLevel: vadProvider.audioLevel,
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // 状态文本 (小屏幕优化) - 居中
                Center(
                  child: Text(
                    _getStatusText(vadProvider),
                    style: TextStyle(
                      color: _getStatusColor(vadProvider),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // 控制按钮 (小屏幕版本) - 居中
                Center(
                  child: VadControlButton(
                    isRecording: vadProvider.isRecording,
                    onPressed: () {
                      print('🔘 按钮被点击');
                      vadProvider.toggleVad();
                    },
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // 音频级别指示器 (紧凑版本) - 居中
                if (vadProvider.isRecording)
                  Center(
                    child: AudioLevelIndicator(audioLevel: vadProvider.audioLevel),
                  ),
              ],
            ),
          ),
        );
        },
      ),
    );
  }

  String _getStatusText(VadProvider provider) {
    if (provider.hasError) return '错误';
    if (!provider.isRecording) return '点击开始';
    if (provider.isSpeechDetected) return '检测到语音';
    return '静默中...';
  }

  Color _getStatusColor(VadProvider provider) {
    if (provider.hasError) return Colors.red;
    if (!provider.isRecording) return Colors.grey;
    if (provider.isSpeechDetected) return Colors.green;
    return Colors.blue;
  }

  /// 打开配置界面
  void _openConfigScreen(BuildContext context) async {
    final vadProvider = Provider.of<VadProvider>(context, listen: false);
    
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const VadConfigScreen(),
      ),
    );
    
    if (result != null) {
      // 应用新的配置
      print('新配置: $result');
      await vadProvider.updateConfig(result);
    }
  }
}

/// 语音可视化组件
class VoiceVisualization extends StatefulWidget {
  final bool isRecording;
  final bool isSpeechDetected;
  final double audioLevel;

  const VoiceVisualization({
    super.key,
    required this.isRecording,
    required this.isSpeechDetected,
    required this.audioLevel,
  });

  @override
  State<VoiceVisualization> createState() => _VoiceVisualizationState();
}

class _VoiceVisualizationState extends State<VoiceVisualization>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _waveController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(VoiceVisualization oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.isSpeechDetected && !oldWidget.isSpeechDetected) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isSpeechDetected && oldWidget.isSpeechDetected) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: _getGradientColors(),
              stops: const [0.3, 0.7, 1.0],
            ),
            boxShadow: widget.isSpeechDetected
                ? [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.5),
                      blurRadius: 20.0 * widget.audioLevel,
                      spreadRadius: 5.0 * widget.audioLevel,
                    ),
                  ]
                : null,
          ),
          transform: Matrix4.identity()
            ..scale(_pulseAnimation.value * (1.0 + widget.audioLevel * 0.2)),
          child: Center(
            child: Icon(
              widget.isRecording ? Icons.mic : Icons.mic_off,
              size: 40,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }

  List<Color> _getGradientColors() {
    if (!widget.isRecording) {
      return [Colors.grey.shade600, Colors.grey.shade800, Colors.grey.shade900];
    }
    
    if (widget.isSpeechDetected) {
      return [
        Colors.green.withOpacity(0.8),
        Colors.green.withOpacity(0.6),
        Colors.green.withOpacity(0.4),
      ];
    }
    
    return [
      Colors.blue.withOpacity(0.8),
      Colors.blue.withOpacity(0.6),
      Colors.blue.withOpacity(0.4),
    ];
  }
}

/// VAD控制按钮
class VadControlButton extends StatelessWidget {
  final bool isRecording;
  final VoidCallback onPressed;

  const VadControlButton({
    super.key,
    required this.isRecording,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(35),
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: isRecording ? Colors.red : Colors.green,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: (isRecording ? Colors.red : Colors.green).withOpacity(0.3),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(
            isRecording ? Icons.stop : Icons.play_arrow,
            size: 30,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

/// 音频级别指示器
class AudioLevelIndicator extends StatelessWidget {
  final double audioLevel;

  const AudioLevelIndicator({
    super.key,
    required this.audioLevel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '音频级别',
          style: TextStyle(
            color: Colors.grey.shade400,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 150,
          height: 6,
          decoration: BoxDecoration(
            color: Colors.grey.shade800,
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: audioLevel,
            child: Container(
              decoration: BoxDecoration(
                color: audioLevel > 0.7 ? Colors.orange : Colors.blue,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${(audioLevel * 100).toInt()}%',
          style: TextStyle(
            color: Colors.grey.shade400,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}