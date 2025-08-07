import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vad_config.dart';

/// VAD配置存储服务
class ConfigStorageService {
  static const String _configKey = 'vad_config';
  
  /// 保存VAD配置
  static Future<bool> saveConfig(VadConfig config) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final configJson = jsonEncode(config.toJson());
      final result = await prefs.setString(_configKey, configJson);
      print('📝 配置已保存: $configJson');
      return result;
    } catch (e) {
      print('❌ 保存配置失败: $e');
      return false;
    }
  }
  
  /// 加载VAD配置
  static Future<VadConfig?> loadConfig() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final configJson = prefs.getString(_configKey);
      
      if (configJson != null) {
        final configMap = jsonDecode(configJson) as Map<String, dynamic>;
        final config = VadConfig.fromJson(configMap);
        print('📖 配置已加载: $config');
        return config;
      }
      
      print('📖 未找到保存的配置，使用默认配置');
      return null;
    } catch (e) {
      print('❌ 加载配置失败: $e');
      return null;
    }
  }
  
  /// 清除配置
  static Future<bool> clearConfig() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_configKey);
    } catch (e) {
      print('❌ 清除配置失败: $e');
      return false;
    }
  }
}