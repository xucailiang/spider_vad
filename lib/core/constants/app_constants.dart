/// VAD应用常量定义
class AppConstants {
  // Platform Channel 名称
  static const String vadChannelName = 'com.example.spider_vad/vad';
  
  // Silero VAD 参数
  static const int sampleRate = 16000; // 16KHz
  static const int frameSize = 512;    // 512帧
  static const String vadMode = 'NORMAL';
  static const int silenceDurationMs = 300;  // 静默持续时间300ms
  static const int speechDurationMs = 50;    // 语音持续时间50ms
  
  // 录音参数
  static const int audioChannels = 1;         // 单声道
  static const int audioBitDepth = 16;        // 16位
  
  // 文件路径
  static const String recordingsPath = '/storage/emulated/0/SpiderVAD/recordings';
  
  // 消息类型
  static const String methodStartRecording = 'startRecording';
  static const String methodStopRecording = 'stopRecording';
  static const String methodInitVad = 'initVad';
  static const String methodReleaseVad = 'releaseVad';
  static const String methodProcessAudio = 'processAudio';
  
  // 事件类型
  static const String eventVadResult = 'vadResult';
  static const String eventAudioLevel = 'audioLevel';
  static const String eventError = 'error';
}