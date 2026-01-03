import 'package:flutter/material.dart';
import '../models/daily_record.dart';
import '../theme/app_theme.dart';

/// GitHub-style calendar heatmap for relationship health visualization
class CalendarHeatmap extends StatelessWidget {
  final List<DailyRecord> records;
  final int weeksToShow;

  const CalendarHeatmap({
    super.key,
    required this.records,
    this.weeksToShow = 12,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final startDate = today.subtract(Duration(days: weeksToShow * 7));
    
    // Create a map of date -> record for quick lookup
    final recordMap = <String, DailyRecord>{};
    for (final r in records) {
      final key = _dateKey(r.date);
      recordMap[key] = r;
    }

    // Build weeks
    final weeks = <List<DateTime?>>[];
    var currentDate = startDate;
    
    // Adjust to start from Sunday
    while (currentDate.weekday != DateTime.sunday) {
      currentDate = currentDate.subtract(const Duration(days: 1));
    }
    
    while (currentDate.isBefore(today) || _isSameDay(currentDate, today)) {
      final week = <DateTime?>[];
      for (int i = 0; i < 7; i++) {
        if (currentDate.isAfter(today)) {
          week.add(null);
        } else {
          week.add(currentDate);
        }
        currentDate = currentDate.add(const Duration(days: 1));
      }
      weeks.add(week);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Day labels
        Padding(
          padding: const EdgeInsets.only(left: 24, bottom: 4),
          child: Row(
            children: weeks.take(10).map((week) {
              return Container(
                width: 14,
                margin: const EdgeInsets.only(right: 3),
                child: const SizedBox.shrink(),
              );
            }).toList(),
          ),
        ),
        // Heatmap grid
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Weekday labels
            Column(
              children: [
                _weekdayLabel(''),
                _weekdayLabel('Mon'),
                _weekdayLabel(''),
                _weekdayLabel('Wed'),
                _weekdayLabel(''),
                _weekdayLabel('Fri'),
                _weekdayLabel(''),
              ],
            ),
            const SizedBox(width: 4),
            // Grid
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: weeks.map((week) {
                    return Column(
                      children: week.map((date) {
                        if (date == null) {
                          return _emptyCell();
                        }
                        final key = _dateKey(date);
                        final record = recordMap[key];
                        final color = _getColorForRecord(record);
                        return _dayCell(color, date, record);
                      }).toList(),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _weekdayLabel(String label) {
    return SizedBox(
      height: 17,
      width: 20,
      child: label.isEmpty
          ? null
          : Text(
              label,
              style: AppTextStyles.caption.copyWith(
                fontSize: 9,
                color: AppColors.textTertiary,
              ),
            ),
    );
  }

  Widget _emptyCell() {
    return Container(
      width: 14,
      height: 14,
      margin: const EdgeInsets.all(1.5),
    );
  }

  Widget _dayCell(Color color, DateTime date, DailyRecord? record) {
    return Tooltip(
      message: _getTooltipMessage(date, record),
      child: Container(
        width: 14,
        height: 14,
        margin: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(
            color: color == AppColors.divider 
                ? AppColors.border 
                : color.withOpacity(0.3),
            width: 0.5,
          ),
        ),
      ),
    );
  }

  Color _getColorForRecord(DailyRecord? record) {
    if (record == null) {
      return AppColors.divider; // No entry - gray
    }

    final score = record.calculatedScore;
    
    // Calculate relationship health based on mutual interaction
    // Check for one-sided behavior
    final isOneSided = record.initiatedChat && !record.receivedChat;
    final isMutual = record.initiatedChat && record.receivedChat;
    final theyInitiated = record.receivedChat && !record.initiatedChat;
    
    if (score >= 80 && isMutual) {
      return const Color(0xFF2ECC71); // Deep green - Sweet/Healthy
    } else if (score >= 70 || theyInitiated) {
      return const Color(0xFF82E0AA); // Light green - Good
    } else if (score >= 50 && !isOneSided) {
      return const Color(0xFFF7DC6F); // Yellow - Normal
    } else if (score >= 30 || isOneSided) {
      return const Color(0xFFE59866); // Orange - Warning (one-sided)
    } else {
      return const Color(0xFFD5D8DC); // Gray - Cold war
    }
  }

  String _getTooltipMessage(DateTime date, DailyRecord? record) {
    final dateStr = '${date.month}/${date.day}';
    if (record == null) {
      return '$dateStr: No entry';
    }
    
    final score = record.calculatedScore.toInt();
    final status = record.statusLabel;
    return '$dateStr: $score - $status';
  }

  String _dateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

