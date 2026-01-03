import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';

import '../models/daily_record.dart';
import '../services/storage_service.dart';
import '../services/translation_service.dart';
import '../theme/app_theme.dart';
import '../widgets/elegant_card.dart';
import '../widgets/calendar_heatmap.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final StorageService _storage = Get.find<StorageService>();
  final LanguageController _langCtrl = Get.find<LanguageController>();

  @override
  Widget build(BuildContext context) {
    final records = _storage.getLast30DaysRecords();
    records.sort((a, b) => a.date.compareTo(b.date));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          color: AppColors.textPrimary,
          onPressed: () => Get.back(),
        ),
        title: Text(
          _langCtrl.isChinese ? '情感仪表盘' : 'Emotion Dashboard',
          style: AppTextStyles.headline.copyWith(color: AppColors.textPrimary),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Investment vs Response Chart
              _buildChartSection(records),
              const SizedBox(height: 24),
              
              // Calendar Heatmap
              _buildHeatmapSection(records),
              const SizedBox(height: 24),
              
              // Legend
              _buildLegend(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartSection(List<DailyRecord> records) {
    return ElegantCard(
      radius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _langCtrl.isChinese ? '投入 vs 回应趋势' : 'Investment vs Response',
            style: AppTextStyles.title.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _langCtrl.isChinese 
                ? '红线持续飙升而绿线趴在地上？是时候反思了' 
                : 'Red line rising while green stays low? Time to reflect.',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 220,
            child: _buildDualLineChart(records),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legendItem(
                _langCtrl.isChinese ? '你的投入' : 'Your Investment',
                const Color(0xFFFF6B6B),
              ),
              const SizedBox(width: 24),
              _legendItem(
                _langCtrl.isChinese ? '对方回应' : 'Their Response',
                const Color(0xFF4ECDC4),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildDualLineChart(List<DailyRecord> records) {
    if (records.isEmpty) {
      return Center(
        child: Text(
          _langCtrl.isChinese ? '暂无数据' : 'No data yet',
          style: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
        ),
      );
    }

    // Calculate investment score (your effort) and response score (their response)
    final investmentSpots = <FlSpot>[];
    final responseSpots = <FlSpot>[];

    for (int i = 0; i < records.length; i++) {
      final r = records[i];
      
      // Investment score: initiated chat, money spent, gifts given, emotional effort
      double investment = 0;
      if (r.initiatedChat) investment += 25;
      if (r.myEffortMoney) investment += 20 + (r.myEffortMoneyAmount / 100).clamp(0, 30);
      if (r.myEffortGift) investment += 20;
      if (r.myEffortEmotional) investment += 15;
      investment = investment.clamp(0, 100);
      
      // Response score: received chat, serious reply quality, reply speed, her effort
      double response = 0;
      if (r.receivedChat) response += 30;
      response += (6 - r.seriousReply) * 8; // Lower is better, so invert
      response += (6 - r.replyLatency) * 6; // Lower is better
      if (r.hasDate) response += 15;
      if (r.physicalContact) response += 10;
      if (r.herEffortMoney || r.herEffortGift || r.herEffortEmotional) response += 15;
      response = response.clamp(0, 100);
      
      investmentSpots.add(FlSpot(i.toDouble(), investment));
      responseSpots.add(FlSpot(i.toDouble(), response));
    }

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 100,
        minX: 0,
        maxX: (records.length - 1).toDouble().clamp(0, double.infinity),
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
                        fontSize: 10,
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
                if (idx < 0 || idx >= records.length) return const SizedBox.shrink();
                final showLabel = idx == 0 || idx == records.length - 1 || 
                    (records.length > 5 && idx == records.length ~/ 2);
                if (!showLabel) return const SizedBox.shrink();
                final date = records[idx].date;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '${date.month}/${date.day}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textTertiary,
                      fontSize: 10,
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
            getTooltipColor: (spot) => AppColors.textPrimary.withOpacity(0.9),
            tooltipRoundedRadius: 8,
            getTooltipItems: (spots) {
              return spots.map((spot) {
                final isInvestment = spot.barIndex == 0;
                return LineTooltipItem(
                  '${spot.y.toInt()}',
                  TextStyle(
                    color: isInvestment ? const Color(0xFFFF6B6B) : const Color(0xFF4ECDC4),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          // Investment line (Red)
          LineChartBarData(
            spots: investmentSpots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: const Color(0xFFFF6B6B),
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: const Color(0xFFFF6B6B),
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFFFF6B6B).withOpacity(0.1),
            ),
          ),
          // Response line (Green/Teal)
          LineChartBarData(
            spots: responseSpots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: const Color(0xFF4ECDC4),
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: const Color(0xFF4ECDC4),
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFF4ECDC4).withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeatmapSection(List<DailyRecord> records) {
    return ElegantCard(
      radius: 20,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _langCtrl.isChinese ? '关系热力图' : 'Relationship Heatmap',
            style: AppTextStyles.title.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _langCtrl.isChinese 
                ? '颜色越深代表关系越健康，灰色代表"单机游戏"' 
                : 'Darker = healthier relationship, Gray = "playing solo"',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          CalendarHeatmap(
            records: records,
            weeksToShow: 12,
          ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return ElegantCard(
      radius: 16,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _langCtrl.isChinese ? '热力图图例' : 'Heatmap Legend',
            style: AppTextStyles.callout.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _heatmapLegendItem(
                const Color(0xFF2ECC71),
                _langCtrl.isChinese ? '甜蜜' : 'Sweet',
              ),
              _heatmapLegendItem(
                const Color(0xFF82E0AA),
                _langCtrl.isChinese ? '健康' : 'Healthy',
              ),
              _heatmapLegendItem(
                const Color(0xFFF7DC6F),
                _langCtrl.isChinese ? '一般' : 'Normal',
              ),
              _heatmapLegendItem(
                const Color(0xFFE59866),
                _langCtrl.isChinese ? '警告' : 'Warning',
              ),
              _heatmapLegendItem(
                const Color(0xFFD5D8DC),
                _langCtrl.isChinese ? '冷战' : 'Cold War',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heatmapLegendItem(Color color, String label) {
    return Column(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

