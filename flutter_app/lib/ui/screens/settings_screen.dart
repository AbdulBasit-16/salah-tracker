import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/salah_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0E10),
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF0E0E10),
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<SalahProvider>(
        builder: (context, provider, child) {
          final prefs = provider.userPreferences;
          final city = prefs.selectedCity.isEmpty ? "حي الملز" : prefs.selectedCity;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            children: [
              // Section 1: Location Settings
              _buildSectionTitle('Location Settings'),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF19191C),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Text(
                      "Location: $city",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Coordinates: ${prefs.latitude.toStringAsFixed(4)}, ${prefs.longitude.toStringAsFixed(4)}\nTimezone Offset: GMT${prefs.timezoneOffset >= 0 ? '+' : ''}${prefs.timezoneOffset.toStringAsFixed(1)}",
                      style: const TextStyle(color: Colors.white54, fontSize: 12, height: 1.4),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () async {
                        await provider.fetchCurrentLocation();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Location updated successfully')),
                          );
                        }
                      },
                      icon: const Icon(Icons.my_location, color: Colors.black, size: 18),
                      label: const Text("Auto-Detect Location", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => _showManualCityPicker(context, provider),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: const BorderSide(color: Colors.white12),
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("Select City Manually"),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Section 2: App Appearance Theme
              _buildSectionTitle('App Appearance Theme'),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF19191C),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Theme Palette", style: TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 10),
                    _buildContainerDropdown(
                      value: "Minimalist (Black & White)",
                      items: const ["Minimalist (Black & White)", "Emerald & Gold", "Midnight Blue"],
                      onChanged: (v) {},
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Section 3: Quran Recitation Settings
              _buildSectionTitle('Quran Recitation Settings'),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF19191C),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Arabic Script Style", style: TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 10),
                    _buildContainerDropdown(
                      value: "Uthmani Script (Global)",
                      items: const ["Uthmani Script (Global)", "Indo-Pak Script (South Asia)"],
                      onChanged: (v) {},
                    ),
                    const SizedBox(height: 18),
                    const Text("Translations", style: TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 10),
                    _buildCheckbox("English Translation (Sahih International)", true, (v) {}),
                    _buildCheckbox("Urdu Translation (Jalandhari)", true, (v) {}),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Section 4: Calculation Configuration (Salatuk features)
              _buildSectionTitle('Calculation Configuration'),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF19191C),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Calculation Method", style: TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 10),
                    _buildCalculationDropdown(
                      value: prefs.calculationMethod,
                      onChanged: (val) {
                        if (val != null) provider.updateCalculationMethod(val);
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text("Asr Juristic Method", style: TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 10),
                    _buildJuristicDropdown(
                      value: prefs.juristicMethod,
                      onChanged: (val) {
                        if (val != null) provider.updateJuristicMethod(val);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Section 5: Notifications & Reminders
              _buildSectionTitle('Notifications & Reminders'),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF19191C),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    _buildSwitch("Fajr Notification", prefs.fajrNotifEnabled, (v) => provider.updateNotificationSetting('fajr', v)),
                    _buildSwitch("Dhuhr Notification", prefs.dhuhrNotifEnabled, (v) => provider.updateNotificationSetting('dhuhr', v)),
                    _buildSwitch("Asr Notification", prefs.asrNotifEnabled, (v) => provider.updateNotificationSetting('asr', v)),
                    _buildSwitch("Maghrib Notification", prefs.maghribNotifEnabled, (v) => provider.updateNotificationSetting('maghrib', v)),
                    _buildSwitch("Isha Notification", prefs.ishaNotifEnabled, (v) => provider.updateNotificationSetting('isha', v)),
                    const Divider(color: Colors.white10, height: 1),
                    _buildSwitch("Missed Prayer Qaza Reminders", prefs.missedPrayerRemindersEnabled, (v) => provider.updateNotificationSetting('missed', v)),
                    _buildSwitch("Post-Salah Recitation Prompt", prefs.postSalahRecitationEnabled, (v) => provider.updateNotificationSetting('post', v)),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Section 6: Islamic Calendar Settings
              _buildSectionTitle('Islamic Calendar Settings'),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF19191C),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Hijri Adjustment (Days)", style: TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 10),
                    _buildHijriAdjustmentDropdown(
                      adjustment: prefs.hijriAdjustment,
                      onChanged: (val) {
                        if (val != null) provider.updateHijriAdjustment(val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, left: 4.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }

  Widget _buildContainerDropdown({
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF242428),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          dropdownColor: const Color(0xFF1E1E22),
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white54),
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildCalculationDropdown({
    required String value,
    required Function(String?) onChanged,
  }) {
    final Map<String, String> methods = {
      "MWL": "Muslim World League (MWL)",
      "MAKKAH": "Umm Al-Qura University, Makkah",
      "EGYPT": "Egyptian General Authority of Survey",
      "KARACHI": "University of Islamic Sciences, Karachi",
      "ISNA": "Islamic Society of North America (ISNA)",
    };

    String current = methods.containsKey(value) ? value : "MWL";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF242428),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          dropdownColor: const Color(0xFF1E1E22),
          value: current,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white54),
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
          items: methods.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildJuristicDropdown({
    required String value,
    required Function(String?) onChanged,
  }) {
    final Map<String, String> juristics = {
      "STANDARD": "Standard (Shafi'i, Maliki, Hanbali)",
      "HANAFI": "Hanafi",
    };

    String current = juristics.containsKey(value) ? value : "STANDARD";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF242428),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          dropdownColor: const Color(0xFF1E1E22),
          value: current,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white54),
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
          items: juristics.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildHijriAdjustmentDropdown({
    required int adjustment,
    required Function(int?) onChanged,
  }) {
    final Map<int, String> options = {
      -2: "-2 Days",
      -1: "-1 Day",
      0: "Standard (0)",
      1: "+1 Day",
      2: "+2 Days",
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF242428),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          dropdownColor: const Color(0xFF1E1E22),
          value: options.containsKey(adjustment) ? adjustment : 0,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white54),
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
          items: options.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildSwitch(String label, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF3A9AD9),
            activeTrackColor: const Color(0xFF3A9AD9).withOpacity(0.35),
            inactiveThumbColor: Colors.white54,
            inactiveTrackColor: const Color(0xFF2E2E32),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckbox(String label, bool value, Function(bool?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        children: [
          Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF3A9AD9),
            checkColor: Colors.white,
            side: const BorderSide(color: Colors.white24),
          ),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _showManualCityPicker(BuildContext context, SalahProvider provider) {
    final List<Map<String, dynamic>> cities = [
      {"name": "حي الملز (Riyadh)", "lat": 24.6782, "lng": 46.7405, "tz": 3.0},
      {"name": "Makkah", "lat": 21.4225, "lng": 39.8262, "tz": 3.0},
      {"name": "Madinah", "lat": 24.5247, "lng": 39.5692, "tz": 3.0},
      {"name": "Jeddah", "lat": 21.5433, "lng": 39.1728, "tz": 3.0},
      {"name": "Dubai", "lat": 25.2048, "lng": 55.2708, "tz": 4.0},
      {"name": "Cairo", "lat": 30.0444, "lng": 31.2357, "tz": 2.0},
      {"name": "London", "lat": 51.5074, "lng": -0.1278, "tz": 0.0},
      {"name": "Karachi", "lat": 24.8607, "lng": 67.0011, "tz": 5.0},
      {"name": "Lahore", "lat": 31.5204, "lng": 74.3587, "tz": 5.0},
      {"name": "Islamabad", "lat": 33.6844, "lng": 73.0479, "tz": 5.0},
      {"name": "New York", "lat": 40.7128, "lng": -74.0060, "tz": -5.0},
      {"name": "Toronto", "lat": 43.6532, "lng": -79.3832, "tz": -5.0},
      {"name": "Kuala Lumpur", "lat": 3.1390, "lng": 101.6869, "tz": 8.0},
      {"name": "Jakarta", "lat": -6.2088, "lng": 106.8456, "tz": 7.0},
      {"name": "Istanbul", "lat": 41.0082, "lng": 28.9784, "tz": 3.0},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF19191C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(
                "Choose City",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(color: Colors.white10),
            ...cities.map((c) => ListTile(
              title: Text(c["name"], style: const TextStyle(color: Colors.white)),
              trailing: Text("GMT+${c['tz']}", style: const TextStyle(color: Colors.white54)),
              onTap: () {
                provider.updateCityManually(c["name"], c["lat"], c["lng"], c["tz"]);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Updated location to ${c["name"]}')),
                );
              },
            )),
          ],
        );
      },
    );
  }
}
