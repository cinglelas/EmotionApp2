import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';

import '../models/daily_record.dart';
import '../services/storage_service.dart';
import '../services/translation_service.dart';
import '../theme/app_theme.dart';
import '../widgets/elegant_card.dart';
import 'ai_advisor_page.dart';
import 'dashboard_page.dart';
import 'input_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final StorageService _storage = Get.find<StorageService>();
  final LanguageController _langCtrl = Get.find<LanguageController>();
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final records = _storage.getLast30DaysRecords();
    final today = DateTime.now();
    final selectedRecord = _recordForDate(records, _selectedDate);

    final last7Records = records
        .where((r) => !r.date.isBefore(
              DateTime(today.year, today.month, today.day - 6),
            ))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    final double selectedScore =
        selectedRecord?.calculatedScore ?? selectedRecord?.calculateScore() ?? 0;
    final String statusLabel =
        selectedRecord != null ? _getLocalizedStatus(selectedRecord.statusLabel) : 'no_entry'.tr;

    final scoreColors = _gradientForScore(selectedScore);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'app_title'.tr,
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w600,
                            letterSpacing: _langCtrl.isChinese ? 1.5 : 0,
                            color: AppColors.textPrimary,
                            fontFamily: _langCtrl.isChinese ? 'PingFang SC' : null,
                            fontFamilyFallback: const ['.SF UI Display', 'Helvetica Neue', 'sans-serif'],
                          ),
                        ),
                        const SizedBox(height: 4),
                        GestureDetector(
                          onTap: _pickDate,
                          child: Row(
                            children: [
                              Text(
                                _formatDate(_selectedDate),
                                style: AppTextStyles.callout.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 20,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    // Top right buttons
                    Row(
                      children: [
                        // Dashboard Button
                        GestureDetector(
                          onTap: () => Get.to(() => const DashboardPage()),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border, width: 1),
                            ),
                            child: Icon(
                              Icons.dashboard_rounded,
                              size: 18,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Oracle/AI Advisor Button
                        GestureDetector(
                          onTap: () => Get.to(() => const AiAdvisorPage()),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF8B5CF6), Color(0xFF06B6D4)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.auto_awesome,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Language Switch Button
                        Obx(() => GestureDetector(
                          onTap: () {
                            _langCtrl.toggleLanguage();
                            setState(() {});
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border, width: 1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.language_rounded,
                                  size: 18,
                                  color: AppColors.accent,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _langCtrl.isChinese ? 'EN' : '中',
                                  style: AppTextStyles.callout.copyWith(
                                    color: AppColors.accent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Score Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: ElegantCard(
                  gradientColors: scoreColors,
                  radius: 24,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
                  child: Column(
                    children: [
                      Text(
                        selectedScore.toStringAsFixed(0),
                        style: AppTextStyles.largeTitle.copyWith(
                          fontSize: 72,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusLabel,
                          style: AppTextStyles.title.copyWith(
                            color: Colors.white.withOpacity(0.95),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Chart Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: ElegantCard(
                  radius: 20,
                  padding: const EdgeInsets.fromLTRB(8, 20, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 12, bottom: 16),
                        child: Text(
                          'recent_trend'.tr,
                          style: AppTextStyles.title.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 180,
                        child: LineChart(_buildChartData(last7Records, scoreColors)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Spacer
            const SliverToBoxAdapter(
              child: SizedBox(height: 20),
            ),
          ],
        ),
      ),
      
      // Floating Record Button
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: FloatingActionButton.extended(
          onPressed: () async {
            final result = await Get.to(() => InputPage(initialDate: _selectedDate));
            if (result != null && mounted) {
              setState(() {});
            }
          },
          backgroundColor: scoreColors.first,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          icon: const Icon(Icons.add_rounded),
          label: Text(
            'record'.tr,
            style: AppTextStyles.title.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  String _getLocalizedStatus(String status) {
    switch (status) {
      case '赶紧表白 (Confess!)':
        return 'status_confess'.tr;
      case '甜蜜期 (Sweet)':
        return 'status_sweet'.tr;
      case '观察期 (Watch)':
        return 'status_watch'.tr;
      case '备胎预警 (Backup)':
        return 'status_backup'.tr;
      case '舔狗期 (Simp)':
        return 'status_simp'.tr;
      case '赶紧跑 (Run!)':
        return 'status_run'.tr;
      default:
        return status;
    }
  }

  LineChartData _buildChartData(List<DailyRecord> records, List<Color> colors) {
    if (records.isEmpty) {
      return LineChartData(
        titlesData: const FlTitlesData(show: false),
        gridData: const FlGridData(show: false),
        lineBarsData: [],
        borderData: FlBorderData(show: false),
      );
    }

    final sorted = [...records]..sort((a, b) => a.date.compareTo(b.date));
    final spots = sorted.asMap().entries.map((entry) {
      final x = entry.key.toDouble();
      final y = entry.value.calculatedScore;
      return FlSpot(x, y);
    }).toList();

    return LineChartData(
      titlesData: FlTitlesData(
        show: true,
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 32,
            interval: 25,
            getTitlesWidget: (value, meta) {
              if (value == 0 || value == 50 || value == 100) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    value.toInt().toString(),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textTertiary,
                      fontSize: 11,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final idx = value.toInt();
              if (idx < 0 || idx >= sorted.length) return const SizedBox.shrink();
              final showLabel = idx == 0 || idx == sorted.length - 1 || 
                  (sorted.length > 4 && idx == sorted.length ~/ 2);
              if (!showLabel) return const SizedBox.shrink();
              final date = sorted[idx].date;
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${date.month}/${date.day}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textTertiary,
                    fontSize: 11,
                  ),
                ),
              );
            },
          ),
        ),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 25,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: AppColors.divider,
            strokeWidth: 0.5,
          );
        },
      ),
      borderData: FlBorderData(show: false),
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (spot) => AppColors.textPrimary,
          tooltipRoundedRadius: 12,
          tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              final idx = spot.x.toInt();
              final date = idx >= 0 && idx < sorted.length ? sorted[idx].date : DateTime.now();
              return LineTooltipItem(
                '${date.month}/${date.day}  ',
                AppTextStyles.caption.copyWith(
                  color: Colors.white70,
                ),
                children: [
                  TextSpan(
                    text: spot.y.toStringAsFixed(0),
                    style: AppTextStyles.title.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              );
            }).toList();
          },
        ),
        getTouchedSpotIndicator: (barData, spotIndexes) {
          return spotIndexes.map((idx) {
            return TouchedSpotIndicatorData(
              FlLine(color: Colors.transparent),
              FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 6,
                    color: colors.first,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
            );
          }).toList();
        },
        handleBuiltInTouches: true,
      ),
      minY: 0,
      maxY: 100,
      minX: 0,
      maxX: (spots.length - 1).toDouble().clamp(0, double.infinity),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          curveSmoothness: 0.35,
          preventCurveOverShooting: true,
          barWidth: 3,
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 4,
                color: Colors.white,
                strokeWidth: 2,
                strokeColor: colors.first,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                colors.first.withOpacity(0.2),
                colors.last.withOpacity(0.05),
                Colors.transparent,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.6, 1.0],
            ),
          ),
        ),
      ],
    );
  }

  List<Color> _gradientForScore(double score) {
    if (score >= 80) return AppGradients.high;
    if (score >= 50) return AppGradients.mid;
    return AppGradients.low;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
      helpText: 'select_date'.tr,
      cancelText: _langCtrl.isChinese ? '取消' : 'Cancel',
      confirmText: _langCtrl.isChinese ? '确定' : 'OK',
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  String _formatDate(DateTime date) {
    if (_langCtrl.isChinese) {
      return '${date.year}年${date.month}月${date.day}日';
    } else {
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  DailyRecord? _recordForDate(List<DailyRecord> records, DateTime date) {
    for (final r in records) {
      if (_isSameDay(r.date, date)) return r;
    }
    return null;
  }
}
