/// API Configuration Template
/// 
/// Copy this file to 'api_config.dart' and fill in your actual API credentials.
/// The 'api_config.dart' file is ignored by git to protect your API keys.
///
/// 使用说明：
/// 1. 复制此文件并重命名为 'api_config.dart'
/// 2. 填入你的真实 API 密钥
/// 3. api_config.dart 已被 .gitignore 忽略，不会上传到 GitHub

class ApiConfig {
  // DeepSeek API Configuration
  // 从 https://platform.deepseek.com/ 获取你的 API 密钥
  static const String apiKey = 'YOUR_API_KEY_HERE';
  static const String apiUrl = 'https://api.deepseek.com/v1/chat/completions';
  static const String model = 'deepseek-chat';
}

