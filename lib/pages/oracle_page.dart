import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/storage_service.dart';
import '../services/translation_service.dart';
import '../services/ai_advisor_service.dart';

class OraclePage extends StatefulWidget {
  const OraclePage({super.key});

  @override
  State<OraclePage> createState() => _OraclePageState();
}

class _OraclePageState extends State<OraclePage>
    with TickerProviderStateMixin {
  final StorageService _storage = Get.find<StorageService>();
  final LanguageController _langCtrl = Get.find<LanguageController>();
  final AIAdvisorService _aiService = AIAdvisorService();

  late AnimationController _breatheController;
  late AnimationController _fadeController;
  late Animation<double> _breatheAnimation;
  late Animation<double> _fadeAnimation;

  bool _isChanneling = false;
  bool _hasResult = false;
  String _oracleMessage = '';

  @override
  void initState() {
    super.initState();
    
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    
    _breatheAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _breatheController, curve: Curves.easeInOut),
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _breatheController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _channelOracle() async {
    setState(() {
      _isChanneling = true;
      _hasResult = false;
      _oracleMessage = '';
    });

    final records = _storage.getLast30DaysRecords();
    records.sort((a, b) => a.date.compareTo(b.date));

    // Simulate mystical delay
    await Future.delayed(const Duration(seconds: 2));

    final insight = await _aiService.generateInsight(
      records: records,
      isChinese: _langCtrl.isChinese,
    );

    if (mounted) {
      setState(() {
        _isChanneling = false;
        _hasResult = true;
        _oracleMessage = insight;
      });
      _fadeController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A), // Deep mystical blue-black
      body: SafeArea(
        child: Stack(
          children: [
            // Mystical background gradient
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.3),
                  radius: 1.5,
                  colors: [
                    Color(0xFF1B3A4B),
                    Color(0xFF0D1B2A),
                    Color(0xFF000814),
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),
            
            // Subtle star particles effect
            ...List.generate(20, (index) => _buildStar(index)),
            
            // Main content
            Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
                        color: Colors.white70,
                        onPressed: () => Get.back(),
                      ),
                      const Spacer(),
                      Text(
                        _langCtrl.isChinese ? '智能决策官' : 'AI Oracle',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.white70,
                          letterSpacing: 2,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                
                const Spacer(),
                
                // Oracle orb
                AnimatedBuilder(
                  animation: _breatheAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _breatheAnimation.value,
                      child: _buildOracleOrb(),
                    );
                  },
                ),
                
                const SizedBox(height: 40),
                
                // Message area
                Expanded(
                  flex: 2,
                  child: _buildMessageArea(),
                ),
                
                // Disclaimer
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _langCtrl.isChinese 
                        ? '✨ 神谕仅供参考，请结合实际情况判断' 
                        : '✨ Oracle insights are for reference only',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.4),
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                
                const SizedBox(height: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStar(int index) {
    final random = index * 17 % 100;
    final size = 1.0 + (random % 3);
    final left = (random * 3.7) % 100;
    final top = (random * 2.3) % 80;
    final opacity = 0.2 + (random % 30) / 100;
    
    return Positioned(
      left: MediaQuery.of(context).size.width * left / 100,
      top: MediaQuery.of(context).size.height * top / 100,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(opacity),
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Widget _buildOracleOrb() {
    return GestureDetector(
      onTap: _isChanneling ? null : _channelOracle,
      child: Container(
        width: 180,
        height: 180,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: _isChanneling
                ? [
                    const Color(0xFF6366F1).withOpacity(0.8),
                    const Color(0xFF8B5CF6).withOpacity(0.4),
                    Colors.transparent,
                  ]
                : [
                    const Color(0xFF06B6D4).withOpacity(0.6),
                    const Color(0xFF8B5CF6).withOpacity(0.3),
                    Colors.transparent,
                  ],
          ),
          boxShadow: [
            BoxShadow(
              color: _isChanneling
                  ? const Color(0xFF8B5CF6).withOpacity(0.5)
                  : const Color(0xFF06B6D4).withOpacity(0.4),
              blurRadius: 60,
              spreadRadius: 20,
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.white.withOpacity(0.15),
                  Colors.white.withOpacity(0.05),
                  Colors.transparent,
                ],
              ),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Center(
              child: _isChanneling
                  ? _buildChannelingIndicator()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 32,
                          color: Colors.white.withOpacity(0.8),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _langCtrl.isChinese ? '点击感应' : 'Tap to Channel',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.7),
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChannelingIndicator() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              Colors.white.withOpacity(0.8),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _langCtrl.isChinese ? '感应中...' : 'Channeling...',
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.7),
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildMessageArea() {
    if (!_hasResult && !_isChanneling) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _langCtrl.isChinese 
                  ? '轻触水晶球\n感应你的情感能量' 
                  : 'Touch the crystal orb\nto sense your emotional energy',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.5),
                height: 1.6,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      );
    }

    if (_isChanneling) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _langCtrl.isChinese 
                  ? '正在解读你的情感能量场...' 
                  : 'Reading your emotional energy field...',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.6),
                height: 1.6,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      );
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: Text(
                _oracleMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.9),
                  height: 1.8,
                  letterSpacing: 0.3,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: _channelOracle,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  _langCtrl.isChinese ? '再次感应' : 'Channel Again',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.7),
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

