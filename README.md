# Spider VAD - 语音活动检测应用

[![Flutter](https://img.shields.io/badge/Flutter-3.8.1-blue.svg)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.8.1-blue.svg)](https://dart.dev/)
[![Android](https://img.shields.io/badge/Android-API%2021+-green.svg)](https://developer.android.com/)

一个基于Flutter开发的实时语音活动检测(VAD)应用，专为小屏幕设备（如智能手表）优化，提供持续录音和智能语音检测功能。

## 🎯 项目概述

Spider VAD是一个高性能的语音活动检测应用，结合了Flutter跨平台框架和Android原生VAD算法，实现了实时语音监听、智能检测和可视化反馈。应用特别针对2英寸小屏幕设备进行了深度优化。

## ✨ 核心功能

### 🎤 语音活动检测
- **实时VAD检测**：基于能量阈值的智能语音活动检测算法
- **持续录音监听**：支持一键开启/关闭的持续音频监听
- **高精度识别**：可配置的灵敏度参数，适应不同环境
- **低延迟响应**：毫秒级语音检测响应时间

### 🎨 用户界面
- **动态可视化**：语音检测时的动态圆圈特效和脉冲动画
- **音频级别指示器**：实时显示音频输入级别
- **小屏幕优化**：完美适配2英寸智能手表屏幕
- **居中布局**：所有界面元素精确居中对齐

### ⚙️ 配置管理
- **参数配置**：支持灵敏度、检测时间、静默时间等参数调节
- **预设模式**：提供默认、高灵敏、低灵敏三种预设配置
- **持久化存储**：配置自动保存，应用重启后恢复设置
- **实时更新**：配置修改立即生效，无需重启应用

## 🏗️ 技术架构

### 架构设计
```
┌─────────────────────────────────────────────┐
│                UI Layer                     │
├─────────────────────────────────────────────┤
│  VadScreen (主界面)  │  VadConfigScreen     │
├─────────────────────────────────────────────┤
│              State Management               │
├─────────────────────────────────────────────┤
│                VadProvider                  │
├─────────────────────────────────────────────┤
│               Service Layer                 │
├─────────────────────────────────────────────┤
│ SimpleVadService │ ConfigStorageService     │
├─────────────────────────────────────────────┤
│             Platform Channel                │
├─────────────────────────────────────────────┤
│            Android Native VAD              │
└─────────────────────────────────────────────┘
```

### 核心组件
- **Flutter UI层**：响应式界面组件和用户交互
- **Provider状态管理**：集中管理应用状态和数据流
- **Platform Channels**：Flutter与Android原生代码通信桥梁
- **Android原生VAD**：基于Kotlin的高性能音频处理算法

## 📁 项目结构

```
spider_vad/
├── lib/
│   ├── core/
│   │   └── constants/
│   │       └── app_constants.dart          # 应用常量定义
│   ├── features/
│   │   └── vad/
│   │       ├── vad_screen.dart             # 主界面UI（120x120px可视化）
│   │       └── vad_config_screen.dart      # 配置界面（小屏幕优化）
│   ├── shared/
│   │   ├── models/
│   │   │   ├── vad_config.dart             # 配置数据模型（含序列化）
│   │   │   └── vad_result.dart             # VAD检测结果模型
│   │   ├── providers/
│   │   │   └── vad_provider.dart           # 状态管理（含配置持久化）
│   │   └── services/
│   │       ├── simple_vad_service.dart     # VAD服务封装
│   │       └── config_storage_service.dart # 配置存储服务
│   └── main.dart                           # 应用入口
├── android/
│   └── app/src/main/kotlin/com/example/spider_vad/
│       ├── MainActivity.kt                 # Android主Activity
│       └── VadPlugin.kt                    # 原生VAD插件实现
├── pubspec.yaml                            # 项目依赖配置
└── README.md                               # 项目文档
```

## 🚀 快速开始

### 环境要求
- Flutter SDK >= 3.8.1
- Dart SDK >= 3.8.1
- Android SDK >= 21 (Android 5.0)
- Android NDK 27.0.12077973

### 安装步骤

1. **克隆项目**
```bash
git clone https://github.com/your-repo/spider_vad.git
cd spider_vad
```

2. **安装依赖**
```bash
flutter pub get
```

3. **连接设备**
```bash
# 确保设备已连接并启用开发者模式
flutter devices
```

4. **运行应用**
```bash
flutter run
```

### 构建发布版本
```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release
```

## ⚙️ 配置说明

### VAD参数配置
- **灵敏度 (Sensitivity)**：0.1-1.0，控制语音检测的敏感程度
- **静默时间 (Silence Duration)**：100-1000ms，连续静默时间阈值
- **语音时间 (Speech Duration)**：20-200ms，最小语音持续时间
- **采样率 (Sample Rate)**：16000Hz，音频采样频率
- **帧大小 (Frame Size)**：512，音频处理帧大小

### 预设配置
- **默认模式**：平衡的检测效果，适合大多数场景
- **高灵敏模式**：更容易检测到轻微语音，适合安静环境
- **低灵敏模式**：减少误检，适合嘈杂环境

## 🛠️ 技术栈

### 前端技术
- **Flutter 3.8.1**：跨平台UI框架
- **Dart 3.8.1**：编程语言
- **Provider 6.1.2**：状态管理
- **SharedPreferences 2.3.2**：本地数据存储

### 音频处理
- **Record 6.0.0**：音频录制
- **AudioSession 0.1.19**：音频会话管理
- **Permission Handler 11.3.1**：权限管理

### 原生开发
- **Kotlin**：Android原生开发语言
- **Android SDK 35**：Android开发工具包
- **Platform Channels**：Flutter-Android通信

## 📱 界面展示

### 主界面特性
- **紧凑布局**：专为2英寸屏幕设计
- **动态效果**：语音检测时的脉冲动画
- **状态指示**：清晰的录音和检测状态显示
- **音频可视化**：实时音频级别条形图

### 配置界面特性
- **滑块控制**：直观的参数调节方式
- **预设按钮**：快速切换常用配置
- **实时预览**：参数修改即时反馈
- **滚动支持**：防止小屏幕内容溢出

## 🔧 开发指南

### 添加新功能
1. 在`lib/features/`目录下创建新功能模块
2. 在`lib/shared/models/`添加数据模型
3. 在`lib/shared/services/`实现业务逻辑
4. 更新`VadProvider`添加状态管理

### 调试技巧
```bash
# 查看详细日志
flutter run --verbose

# 性能分析
flutter run --profile

# 热重载开发
# 修改代码后按 'r' 进行热重载
```

### 代码规范
- 遵循Flutter官方代码规范
- 使用const构造函数优化性能
- 及时释放资源和监听器
- 添加详细的代码注释

## 🐛 问题排查

### 常见问题
1. **权限问题**：确保应用已获得录音权限
2. **设备兼容性**：检查Android版本是否≥5.0
3. **音频问题**：验证设备麦克风功能正常
4. **界面适配**：确认设备屏幕分辨率支持

### 调试日志
应用提供详细的调试日志，可在开发工具中查看：
- VAD检测状态变化
- 配置参数更新
- 音频级别监控
- 错误信息追踪

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情。

## 🤝 贡献指南

欢迎提交Issue和Pull Request来改进项目！

1. Fork本项目
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启Pull Request

## 📞 联系方式

如有问题或建议，请通过以下方式联系：
- 提交GitHub Issue
- 发送邮件至：[your-email@example.com]

---

**Spider VAD** - 让语音检测更智能，让交互更自然 🎤✨
