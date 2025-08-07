/// VAD检测结果数据模型
class VadResult {
  final bool isSpeech;
  final double confidence;
  final int timestamp;
  final double audioLevel;
  
  const VadResult({
    required this.isSpeech,
    required this.confidence,
    required this.timestamp,
    required this.audioLevel,
  });
  
  factory VadResult.fromMap(Map<String, dynamic> map) {
    return VadResult(
      isSpeech: map['isSpeech'] ?? false,
      confidence: (map['confidence'] ?? 0.0).toDouble(),
      timestamp: map['timestamp'] ?? 0,
      audioLevel: (map['audioLevel'] ?? 0.0).toDouble(),
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'isSpeech': isSpeech,
      'confidence': confidence,
      'timestamp': timestamp,
      'audioLevel': audioLevel,
    };
  }
  
  @override
  String toString() {
    return 'VadResult(isSpeech: $isSpeech, confidence: $confidence, timestamp: $timestamp, audioLevel: $audioLevel)';
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is VadResult &&
        other.isSpeech == isSpeech &&
        other.confidence == confidence &&
        other.timestamp == timestamp &&
        other.audioLevel == audioLevel;
  }
  
  @override
  int get hashCode {
    return isSpeech.hashCode ^
        confidence.hashCode ^
        timestamp.hashCode ^
        audioLevel.hashCode;
  }
}