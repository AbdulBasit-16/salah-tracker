import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import '../../providers/salah_provider.dart';
import '../../data/models/qaza_counter.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0E10),
      appBar: AppBar(
        title: const Text('Insights & Qaza', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF0E0E10),
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<SalahProvider>(
        builder: (context, provider, child) {
          final todayLogs = provider.todayPrayerLogs;
          final qazaBalances = provider.qazaBalances;
          
          final obligatoryLogs = todayLogs.where((log) => 
            ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"].contains(log.prayerName)
          ).toList();

          int offeredCount = obligatoryLogs.where((l) => l.status.startsWith("Offered")).length;
          int missedCount = obligatoryLogs.where((l) => l.status == "Missed/Qaza").length;
          int excusedCount = obligatoryLogs.where((l) => l.status == "Excused").length;
          int pendingCount = obligatoryLogs.where((l) => l.status == "Pending").length;

          final completedRatio = (offeredCount + excusedCount) / 5.0;
          final percent = (completedRatio * 100).toInt();

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            children: [
              // Today's Progress Section
              const Text(
                "Today's Progress",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF19191C),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                padding: const EdgeInsets.all(22),
                child: Row(
                  children: [
                    // Donut Chart
                    SizedBox(
                      width: 104,
                      height: 104,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(104, 104),
                            painter: _DonutChartPainter(
                              offered: offeredCount,
                              excused: excusedCount,
                              missed: missedCount,
                              pending: pendingCount,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "$percent%",
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
                              ),
                              const Text(
                                "Done",
                                style: TextStyle(fontSize: 12, color: Colors.white54),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 28),
                    // Legend Items
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _LegendItem(color: Colors.white, label: "Offered: $offeredCount"),
                          const SizedBox(height: 8),
                          _LegendItem(color: const Color(0xFF4DD0E1), label: "Excused: $excusedCount"),
                          const SizedBox(height: 8),
                          _LegendItem(color: const Color(0xFF7986CB), label: "Missed: $missedCount"),
                          const SizedBox(height: 8),
                          _LegendItem(color: const Color(0xFF2E2E32), label: "Pending: $pendingCount"),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Habit Streak Section
              const Text(
                "Habit Streak",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF19191C),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                padding: const EdgeInsets.all(20),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "You are doing great! Keep up the consistency.",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _StreakDay(day: "SUN", isChecked: true),
                        _StreakDay(day: "SAT", isChecked: true),
                        _StreakDay(day: "FRI", isChecked: true),
                        _StreakDay(day: "THU", isChecked: true),
                        _StreakDay(day: "WED", isChecked: true),
                        _StreakDay(day: "TUE", isChecked: true),
                        _StreakDay(day: "MON", isChecked: true),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Qaza Balances Section
              const Text(
                "Qaza Balances",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF19191C),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  children: List.generate(qazaBalances.length, (index) {
                    final counter = qazaBalances[index];
                    final isLast = index == qazaBalances.length - 1;
                    return Column(
                      children: [
                        _QazaEditorRow(
                          counter: counter,
                          onIncrement: () => provider.incrementQaza(counter.prayerName),
                          onDecrement: () => provider.decrementQaza(counter.prayerName),
                        ),
                        if (!isLast) const Divider(color: Colors.white10, height: 1, indent: 16, endIndent: 16),
                      ],
                    );
                  }),
                ),
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: color == const Color(0xFF2E2E32) ? Border.all(color: Colors.white24) : null,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white),
        ),
      ],
    );
  }
}

class _StreakDay extends StatelessWidget {
  final String day;
  final bool isChecked;

  const _StreakDay({required this.day, required this.isChecked});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFF222226),
            shape: BoxShape.circle,
            border: Border.all(color: isChecked ? Colors.white30 : Colors.white12),
          ),
          child: Icon(
            Icons.check,
            color: isChecked ? Colors.white : Colors.white24,
            size: 20,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          day,
          style: const TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _QazaEditorRow extends StatelessWidget {
  final QazaCounter counter;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _QazaEditorRow({
    required this.counter,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  counter.prayerName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                ),
                const SizedBox(height: 3),
                Text(
                  "${counter.count} prayers owed",
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),
              ],
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: counter.count > 0 ? onDecrement : null,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF242428),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Icon(
                    Icons.remove,
                    color: counter.count > 0 ? Colors.white : Colors.white24,
                    size: 18,
                  ),
                ),
              ),
              SizedBox(
                width: 44,
                child: Text(
                  "${counter.count}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Colors.white),
                ),
              ),
              GestureDetector(
                onTap: onIncrement,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF242428),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white12),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final int offered;
  final int excused;
  final int missed;
  final int pending;

  _DonutChartPainter({
    required this.offered,
    required this.excused,
    required this.missed,
    required this.pending,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 10.0;
    final total = offered + excused + missed + pending;

    // Background track
    final bgPaint = Paint()
      ..color = const Color(0xFF242428)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius - strokeWidth / 2, bgPaint);

    if (total == 0) return;

    double startAngle = -math.pi / 2;
    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    void drawSegment(int count, Color color) {
      if (count <= 0) return;
      final sweep = (count / total) * 2 * math.pi;
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }

    drawSegment(offered, Colors.white);
    drawSegment(excused, const Color(0xFF4DD0E1));
    drawSegment(missed, const Color(0xFF7986CB));
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) => true;
}
