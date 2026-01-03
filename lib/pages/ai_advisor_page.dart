import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../config/api_config.dart';
import '../models/daily_record.dart';
import '../services/storage_service.dart';
import '../services/translation_service.dart';

class AiAdvisorPage extends StatefulWidget {
  const AiAdvisorPage({super.key});

  @override
  State<AiAdvisorPage> createState() => _AiAdvisorPageState();
}

class _AiAdvisorPageState extends State<AiAdvisorPage>
    with TickerProviderStateMixin {
  final StorageService _storage = Get.find<StorageService>();
  final LanguageController _langCtrl = Get.find<LanguageController>();

  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;

  bool _isAnalyzing = false;
  bool _hasResult = false;
  String _oracleMessage = '';
  List<String> _revealedLines = [];
  int _currentLineIndex = 0;
  Timer? _revealTimer;

  // API settings from config file (lib/config/api_config.dart)
  static const String _apiKey = ApiConfig.apiKey;
  static const String _apiUrl = ApiConfig.apiUrl;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    _revealTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              const Color(0xFF1A1A2E),
              const Color(0xFF0A0A0F),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: _hasResult ? _buildOracleResult() : _buildOracleOrb(),
              ),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white54),
            onPressed: () => Get.back(),
          ),
          Expanded(
            child: Text(
              _langCtrl.isChinese ? '智能决策官' : 'AI Oracle',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildOracleOrb() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Mystical orb
          ScaleTransition(
            scale: _pulseAnimation,
            child: GestureDetector(
              onTap: _isAnalyzing ? null : _startAnalysis,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: _isAnalyzing
                        ? [
                            const Color(0xFF6C63FF).withOpacity(0.8),
                            const Color(0xFF3F3D56).withOpacity(0.4),
                            Colors.transparent,
                          ]
                        : [
                            const Color(0xFF9D4EDD).withOpacity(0.6),
                            const Color(0xFF5A189A).withOpacity(0.3),
                            Colors.transparent,
                          ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _isAnalyzing
                          ? const Color(0xFF6C63FF).withOpacity(0.5)
                          : const Color(0xFF9D4EDD).withOpacity(0.4),
                      blurRadius: 60,
                      spreadRadius: 20,
                    ),
                  ],
                ),
                child: Center(
                  child: _isAnalyzing
                      ? _buildLoadingIndicator()
                      : _buildOrbIcon(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
          // Instructions
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: _isAnalyzing
                ? Text(
                    _langCtrl.isChinese ? '正在感知你的能量...' : 'Sensing your energy...',
                    key: const ValueKey('analyzing'),
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.6),
                      letterSpacing: 1,
                    ),
                  )
                : Text(
                    _langCtrl.isChinese ? '轻触水晶球，聆听神谕' : 'Touch the orb to receive guidance',
                    key: const ValueKey('instruction'),
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.5),
                      letterSpacing: 1,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrbIcon() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.auto_awesome,
          size: 48,
          color: Colors.white.withOpacity(0.8),
        ),
        const SizedBox(height: 8),
        Text(
          _langCtrl.isChinese ? '智能分析' : 'Analyze',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withOpacity(0.7),
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingIndicator() {
    return SizedBox(
      width: 60,
      height: 60,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(
          Colors.white.withOpacity(0.6),
        ),
      ),
    );
  }

  Widget _buildOracleResult() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Oracle header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF9D4EDD).withOpacity(0.2),
                    const Color(0xFF5A189A).withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF9D4EDD).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF9D4EDD),
                          const Color(0xFF5A189A),
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _langCtrl.isChinese ? '神谕指引' : 'Oracle Guidance',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _langCtrl.isChinese ? '基于你的情感数据分析' : 'Based on your emotional data',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Revealed wisdom lines
            ..._revealedLines.asMap().entries.map((entry) {
              final line = entry.value;
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 500),
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 10 * (1 - value)),
                      child: child,
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                  child: Text(
                    line,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 32),
            // Try again button
            GestureDetector(
              onTap: _resetOracle,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFF9D4EDD).withOpacity(0.5),
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  _langCtrl.isChinese ? '再次感知' : 'Consult Again',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Text(
        _langCtrl.isChinese
            ? '✦ 智能分析仅供参考，请结合实际情况做出判断 ✦'
            : '✦ AI analysis is for reference only ✦',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 11,
          color: Colors.white.withOpacity(0.3),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Future<void> _startAnalysis() async {
    setState(() {
      _isAnalyzing = true;
    });

    try {
      final records = _storage.getLast30DaysRecords();
      final analysis = await _analyzeWithAI(records);
      
      setState(() {
        _oracleMessage = analysis;
        _isAnalyzing = false;
        _hasResult = true;
      });
      
      _fadeController.forward();
      _startRevealingLines();
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _oracleMessage = _langCtrl.isChinese
            ? '神谕暂时无法传达...\n\n请检查网络连接或API配置，稍后再试。\n\n错误: $e'
            : 'The oracle is temporarily silent...\n\nPlease check your connection and try again.\n\nError: $e';
        _hasResult = true;
      });
      _fadeController.forward();
      _startRevealingLines();
    }
  }

  void _startRevealingLines() {
    final lines = _oracleMessage.split('\n').where((l) => l.trim().isNotEmpty).toList();
    _revealedLines = [];
    _currentLineIndex = 0;

    _revealTimer = Timer.periodic(const Duration(milliseconds: 600), (timer) {
      if (_currentLineIndex < lines.length) {
        setState(() {
          _revealedLines.add(lines[_currentLineIndex]);
          _currentLineIndex++;
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _resetOracle() {
    _revealTimer?.cancel();
    _fadeController.reset();
    setState(() {
      _hasResult = false;
      _oracleMessage = '';
      _revealedLines = [];
      _currentLineIndex = 0;
    });
  }

  Future<String> _analyzeWithAI(List<DailyRecord> records) async {
    // Build context from records
    final summary = _buildDataSummary(records);
    
    final prompt = _langCtrl.isChinese
        ? '''你是一位富有智慧和同理心的情感顾问。请基于以下关系数据，以温暖但直接的方式给出建议。

数据摘要：
$summary

请用3-4段简短的话语给出你的洞见和建议。每段话要直击要点，既有温度又有深度。不要使用列表格式，用自然的段落表达。语气像一位睿智的朋友在真诚地与用户交流。'''
        : '''You are a wise and empathetic relationship advisor. Based on the following relationship data, provide warm but direct guidance.

Data Summary:
$summary

Please provide your insights in 3-4 short paragraphs. Each paragraph should be direct and meaningful, with both warmth and depth. Don't use list format, express naturally in paragraphs. Speak like a wise friend having a sincere conversation.''';

    // If API key is not set, return a demo response
    if (_apiKey == 'YOUR_API_KEY') {
      await Future.delayed(const Duration(seconds: 2));
      return _generateDemoResponse(records);
    }

    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': ApiConfig.model,
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
          'stream': false,
        }),
      );

      if (response.statusCode == 200) {
        // Decode with UTF-8 to properly handle Chinese characters
        final responseBody = utf8.decode(response.bodyBytes);
        final data = jsonDecode(responseBody);
        return data['choices'][0]['message']['content'];
      } else {
        // Also decode error response with UTF-8
        final errorBody = utf8.decode(response.bodyBytes);
        throw Exception('API error: ${response.statusCode} - $errorBody');
      }
    } catch (e) {
      // Show error message instead of silently returning demo
      rethrow;
    }
  }

  String _buildDataSummary(List<DailyRecord> records) {
    if (records.isEmpty) {
      return _langCtrl.isChinese ? '暂无记录数据' : 'No records available';
    }

    records.sort((a, b) => b.date.compareTo(a.date));
    final recent = records.take(7).toList();
    
    int youInitiated = recent.where((r) => r.initiatedChat).length;
    int theyInitiated = recent.where((r) => r.receivedChat).length;
    int meetups = recent.where((r) => r.hasDate).length;
    double avgScore = recent.isEmpty ? 0 : recent.map((r) => r.calculatedScore).reduce((a, b) => a + b) / recent.length;
    
    double yourEffort = recent.where((r) => r.myEffortMoney || r.myEffortGift || r.myEffortEmotional).length.toDouble();
    double theirEffort = recent.where((r) => r.herEffortMoney || r.herEffortGift || r.herEffortEmotional).length.toDouble();

    if (_langCtrl.isChinese) {
      return '''
近7天数据分析：
- 平均关系分数：${avgScore.toStringAsFixed(1)}分
- 你主动联系：$youInitiated次
- 对方主动联系：$theyInitiated次
- 见面次数：$meetups次
- 你的付出次数：${yourEffort.toInt()}次
- 对方付出次数：${theirEffort.toInt()}次
- 互动平衡度：${_getBalanceDescription(youInitiated, theyInitiated)}
''';
    } else {
      return '''
Last 7 days analysis:
- Average relationship score: ${avgScore.toStringAsFixed(1)}
- Times you initiated: $youInitiated
- Times they initiated: $theyInitiated
- Meetups: $meetups
- Your effort count: ${yourEffort.toInt()}
- Their effort count: ${theirEffort.toInt()}
- Interaction balance: ${_getBalanceDescription(youInitiated, theyInitiated)}
''';
    }
  }

  String _getBalanceDescription(int you, int they) {
    if (you == 0 && they == 0) {
      return _langCtrl.isChinese ? '无互动' : 'No interaction';
    }
    final ratio = they == 0 ? 10.0 : you / they;
    if (ratio > 2) {
      return _langCtrl.isChinese ? '你付出较多' : 'You give more';
    } else if (ratio < 0.5) {
      return _langCtrl.isChinese ? '对方付出较多' : 'They give more';
    } else {
      return _langCtrl.isChinese ? '相对均衡' : 'Relatively balanced';
    }
  }

  String _generateDemoResponse(List<DailyRecord> records) {
    if (records.isEmpty) {
      return _langCtrl.isChinese
          ? '''你的情感数据还是一片空白，就像一本未曾翻开的书。每一段关系都值得被记录和理解。

从今天开始，试着记录下你们之间的点滴互动。不需要完美，只需要真实。当数据积累起来，你会更清晰地看到这段关系的全貌。

记录本身就是一种自我觉察的练习。它帮助你从情绪的漩涡中抽离出来，用更客观的视角审视这段关系。'''
          : '''Your emotional data is still a blank canvas, like an unopened book. Every relationship deserves to be recorded and understood.

Start today by noting down the little interactions between you. It doesn't need to be perfect, just honest. As data accumulates, you'll see the full picture more clearly.

Recording itself is an exercise in self-awareness. It helps you step back from emotional turbulence and view the relationship more objectively.''';
    }

    records.sort((a, b) => b.date.compareTo(a.date));
    final recent = records.take(7).toList();
    int youInitiated = recent.where((r) => r.initiatedChat).length;
    int theyInitiated = recent.where((r) => r.receivedChat).length;
    double avgScore = recent.map((r) => r.calculatedScore).reduce((a, b) => a + b) / recent.length;

    if (youInitiated > theyInitiated * 2) {
      return _langCtrl.isChinese
          ? '''我看到你在这段关系中投入了大量的主动和热情。这份真诚值得被珍惜，但也需要被平等地回应。

当一个人总是在追逐，而另一个人总是在逃避时，这段关系就像是一场永远无法同步的舞蹈。也许是时候停下来，让对方有机会向你走来。

真正健康的感情应该像呼吸一样自然——有进有退，有给予有接收。试着后退一步，观察对方是否会主动靠近。这不是游戏，而是在寻找真正的答案。'''
          : '''I see you've been pouring a lot of initiative and passion into this relationship. This sincerity deserves to be treasured, but it also needs equal response.

When one person is always chasing while the other is always retreating, the relationship becomes a dance that can never synchronize. Perhaps it's time to pause and give them a chance to come to you.

A truly healthy relationship should be as natural as breathing — giving and receiving, advancing and retreating. Try stepping back and observe if they move closer. This isn't a game, it's seeking the real answer.''';
    } else if (avgScore >= 70) {
      return _langCtrl.isChinese
          ? '''这段关系正在绽放出美丽的光芒。你们之间的互动显示出健康的双向流动，这是非常珍贵的。

然而，即使是最美好的事物也需要持续的呵护。不要因为现在感觉良好就放松警惕，继续保持真诚的沟通和相互的关心。

记住，长久的感情不是靠激情维持的，而是靠每一天的小小善意和理解。继续你正在做的事情，同时保持对这段关系的敏感和觉察。'''
          : '''This relationship is radiating beautiful light. The interaction between you shows healthy two-way flow, which is precious.

However, even the most beautiful things need continuous nurturing. Don't let your guard down just because things feel good now. Keep up the sincere communication and mutual care.

Remember, lasting relationships aren't maintained by passion alone, but by small daily kindnesses and understanding. Continue what you're doing while staying sensitive and aware of this relationship.''';
    } else {
      return _langCtrl.isChinese
          ? '''数据显示这段关系正处于一个微妙的时期。分数的波动反映出你内心的不确定和担忧。

在感情中感到迷茫是正常的，但重要的是不要在迷茫中迷失自己。无论这段关系走向何方，你首先要学会善待自己。

也许现在最需要的不是更多的付出，而是一次真诚的对话。把你的感受表达出来，看看对方如何回应。答案往往就藏在那些被我们回避的对话里。'''
          : '''The data shows this relationship is in a delicate phase. The fluctuating scores reflect your inner uncertainty and concerns.

Feeling lost in love is normal, but it's important not to lose yourself in that confusion. Wherever this relationship goes, you must first learn to be kind to yourself.

Perhaps what's needed now isn't more giving, but an honest conversation. Express your feelings and see how they respond. Answers often hide in the conversations we avoid.''';
    }
  }
}

