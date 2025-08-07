/// VAD配置模型
class VadConfig {
  final int sampleRate;       // 采样率
  final int frameSize;        // 帧大小
  final String vadMode;       // VAD模式
  final int silenceDurationMs; // 静默持续时间(ms)
  final int speechDurationMs;  // 语音持续时间(ms)
  final double sensitivity;    // 灵敏度 (0.0-1.0)

  const VadConfig({
    this.sampleRate = 16000,
    this.frameSize = 512,
    this.vadMode = 'NORMAL',
    this.silenceDurationMs = 300,
    this.speechDurationMs = 50,
    this.sensitivity = 0.5,
  });

  /// 默认配置
  static const VadConfig defaultConfig = VadConfig();

  /// 高灵敏度配置
  static const VadConfig highSensitivity = VadConfig(
    silenceDurationMs: 100,  // 更短的静默时间
    speechDurationMs: 20,    // 更短的语音时间
    sensitivity: 0.9,        // 更高的灵敏度
  );

  /// 低灵敏度配置
  static const VadConfig lowSensitivity = VadConfig(
    silenceDurationMs: 500,
    speechDurationMs: 100,
    sensitivity: 0.3,
  );

  /// 复制并修改配置
  VadConfig copyWith({
    int? sampleRate,
    int? frameSize,
    String? vadMode,
    int? silenceDurationMs,
    int? speechDurationMs,
    double? sensitivity,
  }) {
    return VadConfig(
      sampleRate: sampleRate ?? this.sampleRate,
      frameSize: frameSize ?? this.frameSize,
      vadMode: vadMode ?? this.vadMode,
      silenceDurationMs: silenceDurationMs ?? this.silenceDurationMs,
      speechDurationMs: speechDurationMs ?? this.speechDurationMs,
      sensitivity: sensitivity ?? this.sensitivity,
    );
  }

  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'sampleRate': sampleRate,
      'frameSize': frameSize,
      'vadMode': vadMode,
      'silenceDurationMs': silenceDurationMs,
      'speechDurationMs': speechDurationMs,
      'sensitivity': sensitivity,
    };
  }

  /// 从Map创建
  factory VadConfig.fromMap(Map<String, dynamic> map) {
    return VadConfig(
      sampleRate: map['sampleRate']?.toInt() ?? 16000,
      frameSize: map['frameSize']?.toInt() ?? 512,
      vadMode: map['vadMode'] ?? 'NORMAL',
      silenceDurationMs: map['silenceDurationMs']?.toInt() ?? 300,
      speechDurationMs: map['speechDurationMs']?.toInt() ?? 50,
      sensitivity: map['sensitivity']?.toDouble() ?? 0.5,
    );
  }

  @override
  String toString() {
    return 'VadConfig(sampleRate: $sampleRate, frameSize: $frameSize, vadMode: $vadMode, silenceDurationMs: $silenceDurationMs, speechDurationMs: $speechDurationMs, sensitivity: $sensitivity)';
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'sampleRate': sampleRate,
      'frameSize': frameSize,
      'vadMode': vadMode,
      'silenceDurationMs': silenceDurationMs,
      'speechDurationMs': speechDurationMs,
      'sensitivity': sensitivity,
    };
  }

  /// 从JSON创建实例
  factory VadConfig.fromJson(Map<String, dynamic> json) {
    return VadConfig(
      sampleRate: json['sampleRate'] ?? 16000,
      frameSize: json['frameSize'] ?? 512,
      vadMode: json['vadMode'] ?? 'NORMAL',
      silenceDurationMs: json['silenceDurationMs'] ?? 500,
      speechDurationMs: json['speechDurationMs'] ?? 100,
      sensitivity: (json['sensitivity'] ?? 0.5).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VadConfig &&
        other.sampleRate == sampleRate &&
        other.frameSize == frameSize &&
        other.vadMode == vadMode &&
        other.silenceDurationMs == silenceDurationMs &&
        other.speechDurationMs == speechDurationMs &&
        other.sensitivity == sensitivity;
  }

  @override
  int get hashCode {
    return sampleRate.hashCode ^
        frameSize.hashCode ^
        vadMode.hashCode ^
        silenceDurationMs.hashCode ^
        speechDurationMs.hashCode ^
        sensitivity.hashCode;
  }
}