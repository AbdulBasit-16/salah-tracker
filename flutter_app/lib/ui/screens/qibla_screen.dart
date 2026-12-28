import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:flutter_compass/flutter_compass.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../../providers/salah_provider.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  bool _hasPermissions = false;
  bool _isLocationServiceEnabled = true;
  double _qiblaBearingDegrees = 244.0;
  double _distanceToKaabaKm = 794.5;
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _fetchPermissionStatus();
  }

  void _fetchPermissionStatus() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    PermissionStatus status = await Permission.locationWhenInUse.status;
    
    if (mounted) {
      setState(() {
        _isLocationServiceEnabled = serviceEnabled;
        _hasPermissions = status == PermissionStatus.granted;
      });
      if (_hasPermissions && _isLocationServiceEnabled) {
        _getLocationAndCalculateQibla();
      }
    }
  }

  Future<void> _getLocationAndCalculateQibla() async {
    setState(() => _isLoadingLocation = true);
    try {
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 5),
          ),
        );
      } catch (_) {
        position = await Geolocator.getLastKnownPosition();
      }
      
      if (position == null) {
        if (mounted) {
          final provider = Provider.of<SalahProvider>(context, listen: false);
          if (provider.userPreferences.latitude != 0.0) {
            position = Position(
              longitude: provider.userPreferences.longitude,
              latitude: provider.userPreferences.latitude,
              timestamp: DateTime.now(),
              accuracy: 0.0,
              altitude: 0.0,
              altitudeAccuracy: 0.0,
              heading: 0.0,
              headingAccuracy: 0.0,
              speed: 0.0,
              speedAccuracy: 0.0,
            );
          }
        }
      }

      if (position != null) {
        // Makkah coordinates
        const double makkahLat = 21.422487;
        const double makkahLng = 39.826206;
        
        double bearing = Geolocator.bearingBetween(
          position.latitude, position.longitude, makkahLat, makkahLng,
        );
        if (bearing < 0) bearing += 360;

        double distance = Geolocator.distanceBetween(
          position.latitude, position.longitude, makkahLat, makkahLng,
        ) / 1000.0;

        if (mounted) {
          setState(() {
            _qiblaBearingDegrees = bearing;
            _distanceToKaabaKm = distance;
            _isLoadingLocation = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoadingLocation = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0E10),
      appBar: AppBar(
        title: const Text('Qibla Compass', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF0E0E10),
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<SalahProvider>(
        builder: (context, provider, child) {
          final city = provider.userPreferences.selectedCity.isEmpty
              ? "حي الملز"
              : provider.userPreferences.selectedCity;

          if (!_isLocationServiceEnabled) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_off, size: 64, color: Colors.white54),
                  const SizedBox(height: 16),
                  const Text("GPS is disabled", style: TextStyle(color: Colors.white, fontSize: 18)),
                  const SizedBox(height: 8),
                  const Text("Please enable location services to use the compass.", style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      await Geolocator.openLocationSettings();
                      _fetchPermissionStatus();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Open Location Settings'),
                  ),
                ],
              ),
            );
          }

          if (!_hasPermissions) {
            return Center(
              child: ElevatedButton(
                onPressed: () {
                  Permission.locationWhenInUse.request().then((_) {
                    _fetchPermissionStatus();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Allow Location Permission'),
              ),
            );
          }

          if (_isLoadingLocation) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF3A9AD9)),
                  SizedBox(height: 16),
                  Text("Locating Qibla...", style: TextStyle(color: Colors.white70)),
                ],
              ),
            );
          }

          return StreamBuilder<CompassEvent>(
            stream: FlutterCompass.events,
            builder: (context, snapshot) {
              double heading = snapshot.data?.heading ?? 0.0;
              if (heading < 0) heading += 360;

              // Angular difference between heading and Qibla
              double diff = (heading - _qiblaBearingDegrees).abs();
              if (diff > 180) diff = 360 - diff;
              final isAligned = diff < 3.5;

              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                children: [
                  // Top City & Kaaba Distance Card
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF19191C),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white10),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Current City: $city",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Distance to Kaaba: ${_distanceToKaabaKm.toStringAsFixed(1)} km",
                          style: const TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 36),

                  // Compass Center Dial
                  Center(
                    child: SizedBox(
                      width: 290,
                      height: 290,
                      child: CustomPaint(
                        painter: _QiblaCompassPainter(
                          headingDegrees: heading,
                          qiblaBearingDegrees: _qiblaBearingDegrees,
                          isAligned: isAligned,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 36),

                  // Alignment Feedback
                  Center(
                    child: Text(
                      isAligned ? "Aligned with Qibla!" : "Rotate phone towards Kaaba",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isAligned ? const Color(0xFF00E676) : Colors.white70,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Telemetry Stats Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text(
                            "Phone Heading",
                            style: TextStyle(color: Colors.white54, fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "${heading.toInt()}°",
                            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            "Qibla Angle",
                            style: TextStyle(color: Colors.white54, fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "${_qiblaBearingDegrees.toInt()}°",
                            style: const TextStyle(color: Color(0xFF00E676), fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _QiblaCompassPainter extends CustomPainter {
  final double headingDegrees;
  final double qiblaBearingDegrees;
  final bool isAligned;

  _QiblaCompassPainter({
    required this.headingDegrees,
    required this.qiblaBearingDegrees,
    required this.isAligned,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Dark Radar Background Dial
    final bgPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF0F261B), Color(0xFF0A140F), Color(0xFF070B08)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius - 4, bgPaint);

    // Radar Concentric Circles
    final radarPaint = Paint()
      ..color = const Color(0xFF1E4634)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius * 0.40, radarPaint);
    canvas.drawCircle(center, radius * 0.70, radarPaint);
    canvas.drawCircle(center, radius - 12, radarPaint);

    // Crosshairs
    canvas.drawLine(
      Offset(center.dx, center.dy - radius + 12),
      Offset(center.dx, center.dy + radius - 12),
      radarPaint,
    );
    canvas.drawLine(
      Offset(center.dx - radius + 12, center.dy),
      Offset(center.dx + radius - 12, center.dy),
      radarPaint,
    );

    // Compass Ring with Degree Ticks that rotate with phone heading
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-headingDegrees * math.pi / 180);

    final tickPaint = Paint()..strokeCap = StrokeCap.round;
    for (int deg = 0; deg < 360; deg += 6) {
      final rad = deg * math.pi / 180;
      final isCardinal = deg % 90 == 0;
      final isMajor = deg % 30 == 0;
      final tickLen = isCardinal ? 14.0 : (isMajor ? 9.0 : 5.0);

      tickPaint.color = isCardinal ? Colors.white : Colors.white30;
      tickPaint.strokeWidth = isCardinal ? 2.5 : (isMajor ? 1.5 : 1.0);

      final startX = (radius - 12 - tickLen) * math.sin(rad);
      final startY = -(radius - 12 - tickLen) * math.cos(rad);
      final endX = (radius - 12) * math.sin(rad);
      final endY = -(radius - 12) * math.cos(rad);

      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), tickPaint);
    }

    // Cardinal Labels N, E, S, W
    _drawCardinal(canvas, "N", 0, -(radius - 32), const Color(0xFFFF5252), 18);
    _drawCardinal(canvas, "E", radius - 32, 0, Colors.white70, 16);
    _drawCardinal(canvas, "S", 0, radius - 32, Colors.white70, 16);
    _drawCardinal(canvas, "W", -(radius - 32), 0, Colors.white70, 16);

    // Kaaba Pointer Needle (Fixed at Qibla Bearing relative to North)
    final qiblaRad = qiblaBearingDegrees * math.pi / 180;
    final needlePaint = Paint()
      ..color = const Color(0xFF00E676)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final kaabaTarget = Offset(
      (radius * 0.76) * math.sin(qiblaRad),
      -(radius * 0.76) * math.cos(qiblaRad),
    );

    // Glowing needle line towards Kaaba
    canvas.drawLine(Offset.zero, kaabaTarget, needlePaint);

    // Kaaba Arrowhead
    final arrowPaint = Paint()
      ..color = const Color(0xFF00E676)
      ..style = PaintingStyle.fill;
    final arrowPath = Path();
    final arrowTip = Offset((radius - 18) * math.sin(qiblaRad), -(radius - 18) * math.cos(qiblaRad));
    final arrowBaseL = Offset((radius - 34) * math.sin(qiblaRad - 0.08), -(radius - 34) * math.cos(qiblaRad - 0.08));
    final arrowBaseR = Offset((radius - 34) * math.sin(qiblaRad + 0.08), -(radius - 34) * math.cos(qiblaRad + 0.08));
    arrowPath.moveTo(arrowTip.dx, arrowTip.dy);
    arrowPath.lineTo(arrowBaseL.dx, arrowBaseL.dy);
    arrowPath.lineTo(arrowBaseR.dx, arrowBaseR.dy);
    arrowPath.close();
    canvas.drawPath(arrowPath, arrowPaint);

    // Kaaba Icon Cube on needle
    final kaabaBoxCenter = Offset((radius * 0.52) * math.sin(qiblaRad), -(radius * 0.52) * math.cos(qiblaRad));
    final kaabaRect = Rect.fromCenter(center: kaabaBoxCenter, width: 22, height: 22);
    canvas.drawRRect(
      RRect.fromRectAndRadius(kaabaRect, const Radius.circular(3)),
      Paint()..color = const Color(0xFF121214),
    );
    // Gold Kiswah band
    canvas.drawRect(
      Rect.fromLTWH(kaabaRect.left, kaabaRect.top + 4, 22, 3),
      Paint()..color = const Color(0xFFFFD700),
    );
    // Kaaba border
    canvas.drawRRect(
      RRect.fromRectAndRadius(kaabaRect, const Radius.circular(3)),
      Paint()
        ..color = Colors.white70
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    canvas.restore();

    // Phone Heading Pointer at top (12 o'clock)
    final topPointerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final topPath = Path()
      ..moveTo(center.dx, center.dy - radius + 2)
      ..lineTo(center.dx - 7, center.dy - radius + 15)
      ..lineTo(center.dx + 7, center.dy - radius + 15)
      ..close();
    canvas.drawPath(topPath, topPointerPaint);

    // Center pivot dot
    canvas.drawCircle(center, 6, Paint()..color = Colors.white);
    canvas.drawCircle(center, 3, Paint()..color = isAligned ? const Color(0xFF00E676) : const Color(0xFF1E2832));
  }

  void _drawCardinal(Canvas canvas, String text, double x, double y, Color color, double fontSize) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.bold),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _QiblaCompassPainter oldDelegate) => true;
}
