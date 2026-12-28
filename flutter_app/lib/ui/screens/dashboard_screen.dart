import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:hijri/hijri_calendar.dart';
import '../../providers/salah_provider.dart';
import '../../providers/auth_provider.dart';
import '../../data/models/prayer_log.dart';
import 'insights_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'qibla_screen.dart';
import 'quran_hub_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: const Color(0xFF0E0E10),
      drawer: _buildAppDrawer(context),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E0E10),
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => scaffoldKey.currentState?.openDrawer(),
        ),
        title: Consumer<SalahProvider>(
          builder: (context, provider, child) {
            final city = provider.userPreferences.selectedCity.isEmpty 
                ? "حي الملز" 
                : provider.userPreferences.selectedCity;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.place, color: Color(0xFF3A9AD9), size: 18),
                    const SizedBox(width: 4),
                    Text(
                      city,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                const Text(
                  "Location detected automatically",
                  style: TextStyle(fontSize: 12, color: Colors.white54),
                ),
              ],
            );
          },
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.grid_view_rounded, color: Colors.white70),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InsightsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.white, size: 28),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer2<SalahProvider, AuthProvider>(
        builder: (context, provider, authProvider, child) {
          if (provider.errorMessage != null) {
            return Center(
              child: Text(provider.errorMessage!, style: const TextStyle(color: Colors.red)),
            );
          }

          final todayLogs = provider.todayPrayerLogs;
          final obligatoryLogs = todayLogs
              .where((l) => ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"].contains(l.prayerName))
              .toList();
          final optionalLogs = todayLogs
              .where((l) => ["Tahajjud", "Sunnah", "Nafl"].contains(l.prayerName))
              .toList();

          final userName = authProvider.currentUser?.displayName?.isNotEmpty == true
              ? authProvider.currentUser!.displayName!
              : "Guest";

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            children: [
              // Greeting
              Text(
                "Salam, $userName",
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 20),

              // Analog Clock with Active Prayer Arc
              Center(
                child: SizedBox(
                  width: 280,
                  height: 280,
                  child: CustomPaint(
                    painter: _AnalogClockPainter(
                      currentTime: DateTime.now(),
                      arcStartAngle: provider.clockArcStartAngle,
                      arcSweepAngle: provider.clockArcSweepAngle,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Next Prayer Name, Time & Countdown
              Center(
                child: Column(
                  children: [
                    Text(
                      provider.nextPrayerName ?? "Next Prayer",
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    if (provider.nextPrayerTimeStr != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        provider.nextPrayerTimeStr!,
                        style: const TextStyle(fontSize: 15, color: Colors.white54, fontWeight: FontWeight.w500),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      "- ${provider.timeLeftStr ?? '00:00:00'}",
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Gregorian Date
                    Text(
                      DateFormat('EEEE, d MMMM yyyy').format(provider.currentDate),
                      style: const TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),

                    // Hijri Date Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E22),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Builder(
                        builder: (context) {
                          final adjustedDate = provider.currentDate
                              .add(Duration(days: provider.userPreferences.hijriAdjustment));
                          final hDate = HijriCalendar.fromDate(adjustedDate);
                          return Text(
                            "🌙 ${hDate.hDay} ${hDate.getLongMonthName()} ${hDate.hYear} AH",
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Obligatory Prayers Section
              const Text(
                "Obligatory Prayers",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF19191C),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  children: List.generate(obligatoryLogs.length, (index) {
                    final log = obligatoryLogs[index];
                    final isLast = index == obligatoryLogs.length - 1;
                    return Column(
                      children: [
                        _PrayerRow(
                          log: log,
                          provider: provider,
                          timeString: provider.getPrayerTimeString(log.prayerName),
                          isUpcoming: provider.isPrayerUpcoming(log.prayerName) && log.status == "Pending",
                        ),
                        if (!isLast) const Divider(color: Colors.white10, height: 1, indent: 16, endIndent: 16),
                      ],
                    );
                  }),
                ),
              ),

              const SizedBox(height: 28),

              // Optional Prayers Section
              const Text(
                "Optional Prayers",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF19191C),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  children: List.generate(optionalLogs.length, (index) {
                    final log = optionalLogs[index];
                    final isLast = index == optionalLogs.length - 1;
                    return Column(
                      children: [
                        _PrayerRow(
                          log: log,
                          provider: provider,
                          timeString: null,
                          isUpcoming: false,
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

  Widget _buildAppDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF121214),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFF1A1A1F),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3A9AD9).withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.mosque, color: Color(0xFF3A9AD9), size: 30),
                    ),
                    const SizedBox(width: 14),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Salah Tracker",
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "Salatuk Edition • v1.0.0",
                          style: TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.access_time, color: Color(0xFF3A9AD9)),
            title: const Text("Dashboard & Prayer Times", style: TextStyle(color: Colors.white)),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.menu_book, color: Colors.white70),
            title: const Text("Quran Hub", style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const QuranHubScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.alarm, color: Colors.white70),
            title: const Text("Insights & Qaza Tracker", style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const InsightsScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.explore, color: Colors.white70),
            title: const Text("Qibla Compass", style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const QiblaScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings, color: Colors.white70),
            title: const Text("Settings & Calculation", style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_circle, color: Colors.white70),
            title: const Text("Account & Cloud Backup", style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
          ),
          const Divider(color: Colors.white12),
          ListTile(
            leading: const Icon(Icons.share, color: Colors.white54),
            title: const Text("Share App", style: TextStyle(color: Colors.white70)),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.star, color: Colors.white54),
            title: const Text("Rate on Play Store", style: TextStyle(color: Colors.white70)),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  final PrayerLog log;
  final SalahProvider provider;
  final String? timeString;
  final bool isUpcoming;

  const _PrayerRow({
    required this.log,
    required this.provider,
    required this.timeString,
    required this.isUpcoming,
  });

  @override
  Widget build(BuildContext context) {
    Color badgeBg;
    Color textColor;
    String textVal;
    IconData icon;

    if (isUpcoming) {
      badgeBg = const Color(0xFF242428);
      textColor = Colors.white54;
      textVal = "Upcoming";
      icon = Icons.lock_outline;
    } else {
      switch (log.status) {
        case "Offered On-Time":
          badgeBg = Colors.teal.withOpacity(0.18);
          textColor = Colors.tealAccent;
          textVal = "On-Time";
          icon = Icons.check;
          break;
        case "Offered Late":
          badgeBg = Colors.orange.withOpacity(0.18);
          textColor = Colors.orangeAccent;
          textVal = "Late";
          icon = Icons.check;
          break;
        case "Missed/Qaza":
          badgeBg = Colors.red.withOpacity(0.18);
          textColor = Colors.redAccent;
          textVal = "Missed";
          icon = Icons.close;
          break;
        case "Excused":
          badgeBg = Colors.blue.withOpacity(0.18);
          textColor = Colors.lightBlueAccent;
          textVal = "Excused";
          icon = Icons.block;
          break;
        default:
          badgeBg = const Color(0xFF242428);
          textColor = Colors.white60;
          textVal = "Pending";
          icon = Icons.access_time;
      }
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        if (!provider.isPrayerTimePassed(log.prayerName) && isUpcoming) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("You cannot log ${log.prayerName} before its Adhan time."),
              backgroundColor: const Color(0xFF262629),
              duration: const Duration(seconds: 2),
            ),
          );
          return;
        }

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E22),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: Text("Log ${log.prayerName}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StatusButton("Offered On-Time", Colors.tealAccent, () {
                  provider.updatePrayerStatus(log, "Offered On-Time");
                  Navigator.pop(context);
                }),
                _StatusButton("Offered Late", Colors.orangeAccent, () {
                  provider.updatePrayerStatus(log, "Offered Late");
                  Navigator.pop(context);
                }),
                _StatusButton("Missed (Adds to Qaza)", Colors.redAccent, () {
                  provider.updatePrayerStatus(log, "Missed/Qaza");
                  Navigator.pop(context);
                }),
                _StatusButton("Excused", Colors.lightBlueAccent, () {
                  provider.updatePrayerStatus(log, "Excused");
                  Navigator.pop(context);
                }),
                _StatusButton("Mark Pending", Colors.white60, () {
                  provider.updatePrayerStatus(log, "Pending");
                  Navigator.pop(context);
                }),
              ],
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.prayerName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                  ),
                  if (timeString != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      timeString!,
                      style: const TextStyle(fontSize: 13, color: Colors.white54, fontWeight: FontWeight.w400),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: textColor, size: 15),
                  const SizedBox(width: 6),
                  Text(
                    textVal,
                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _StatusButton(this.label, this.color, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color.withOpacity(0.6)),
          minimumSize: const Size.fromHeight(46),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _AnalogClockPainter extends CustomPainter {
  final DateTime currentTime;
  final double arcStartAngle;
  final double arcSweepAngle;

  _AnalogClockPainter({
    required this.currentTime,
    required this.arcStartAngle,
    required this.arcSweepAngle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width / 2, size.height / 2);

    // Clock background dial
    final bgPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF222226), Color(0xFF141416)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bgPaint);

    // Active prayer window arc along rim
    if (arcSweepAngle > 0.05) {
      final arcPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 3),
        arcStartAngle,
        arcSweepAngle,
        false,
        arcPaint,
      );
    }

    // 60 tick marks
    final tickPaint = Paint()..strokeCap = StrokeCap.round;
    for (int i = 0; i < 60; i++) {
      final angle = i * 6 * math.pi / 180;
      final isMajor = i % 5 == 0;
      final tickLength = isMajor ? 13.0 : 6.0;
      tickPaint.color = isMajor ? Colors.white : Colors.white24;
      tickPaint.strokeWidth = isMajor ? 2.5 : 1.2;
      
      final startX = center.dx + (radius - 8 - tickLength) * math.cos(angle);
      final startY = center.dy + (radius - 8 - tickLength) * math.sin(angle);
      final endX = center.dx + (radius - 8) * math.cos(angle);
      final endY = center.dy + (radius - 8) * math.sin(angle);
      
      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), tickPaint);
    }

    // Numerals 1 to 12
    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: ui.TextDirection.ltr,
    );
    for (int i = 1; i <= 12; i++) {
      final angle = (i * 30 - 90) * math.pi / 180;
      final x = center.dx + (radius * 0.70) * math.cos(angle);
      final y = center.dy + (radius * 0.70) * math.sin(angle);
      
      textPainter.text = TextSpan(
        text: i.toString(),
        style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x - textPainter.width / 2, y - textPainter.height / 2));
    }

    // Hands
    final hourAngle = (currentTime.hour % 12 + currentTime.minute / 60) * 30 * math.pi / 180 - math.pi / 2;
    final minuteAngle = (currentTime.minute * 6 + currentTime.second * 0.1) * math.pi / 180 - math.pi / 2;
    final secondAngle = (currentTime.second * 6) * math.pi / 180 - math.pi / 2;

    // Hour hand
    final hourPaint = Paint()..color = Colors.white..strokeWidth = 4..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      Offset(center.dx + radius * 0.44 * math.cos(hourAngle), center.dy + radius * 0.44 * math.sin(hourAngle)),
      hourPaint,
    );

    // Minute hand with circular ring near tip (Salatuk style)
    final minutePaint = Paint()..color = Colors.white..strokeWidth = 3..strokeCap = StrokeCap.round;
    final minuteEndX = center.dx + radius * 0.68 * math.cos(minuteAngle);
    final minuteEndY = center.dy + radius * 0.68 * math.sin(minuteAngle);
    canvas.drawLine(center, Offset(minuteEndX, minuteEndY), minutePaint);

    // Ring near minute hand
    final ringCenter = Offset(center.dx + radius * 0.58 * math.cos(minuteAngle), center.dy + radius * 0.58 * math.sin(minuteAngle));
    canvas.drawCircle(ringCenter, 5, Paint()..color = Colors.white..style = PaintingStyle.fill);

    // Second hand
    final secondPaint = Paint()..color = Colors.white54..strokeWidth = 1.2..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      Offset(center.dx + radius * 0.72 * math.cos(secondAngle), center.dy + radius * 0.72 * math.sin(secondAngle)),
      secondPaint,
    );

    // Center pivot cap
    canvas.drawCircle(center, 5.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _AnalogClockPainter oldDelegate) {
    return true;
  }
}
