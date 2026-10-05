import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/salah_provider.dart';
import '../../providers/auth_provider.dart';
import '../../data/calculator/prayer_time_calculator.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<SalahProvider>(
        builder: (context, provider, child) {
          final prefs = provider.userPreferences;

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildSectionTitle('Location Settings'),
              Card(
                color: const Color(0xFF161616),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        prefs.selectedCity.isEmpty ? "Location: Unknown" : "Location: ${prefs.selectedCity}",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Coordinates: ${prefs.latitude.toStringAsFixed(4)}, ${prefs.longitude.toStringAsFixed(4)}\nTimezone Offset: GMT${prefs.timezoneOffset >= 0 ? '+' : ''}${prefs.timezoneOffset}",
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final provider = Provider.of<SalahProvider>(context, listen: false);
                          await provider.fetchCurrentLocation();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location updated')));
                          }
                        },
                        icon: const Icon(Icons.my_location, color: Colors.black),
                        label: const Text("Auto-Detect Location", style: TextStyle(fontWeight: FontWeight.w600)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('App Appearance Theme'),
              Card(
                color: const Color(0xFF161616),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Theme Palette", style: TextStyle(color: Colors.white54, fontSize: 12)),
                      const SizedBox(height: 8),
                      _buildDropdown(
                        value: "Minimalist (Black & White)",
                        items: ["Minimalist (Black & White)"],
                        onChanged: (v) {},
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Quran Recitation Settings'),
              Card(
                color: const Color(0xFF161616),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Arabic Script Style", style: TextStyle(color: Colors.white54, fontSize: 12)),
                      const SizedBox(height: 8),
                      _buildDropdown(
                        value: "Uthmani Script (Global)",
                        items: ["Uthmani Script (Global)"],
                        onChanged: (v) {},
                      ),
                      const SizedBox(height: 16),
                      const Text("Translations", style: TextStyle(color: Colors.white54, fontSize: 12)),
                      const SizedBox(height: 8),
                      _buildCheckbox("English Translation (Sahih International)", true, (v) {}),
                      _buildCheckbox("Urdu Translation (Jalandhari)", true, (v) {}),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Calculation Configuration'),
              Card(
                color: const Color(0xFF161616),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Calculation Method", style: TextStyle(color: Colors.white54, fontSize: 12)),
                      const SizedBox(height: 8),
                      _buildDropdown(
                        value: prefs.calculationMethod,
                        items: CalculationMethod.values.map((m) => m.name.toUpperCase()).toList(),
                        onChanged: (value) {},
                      ),
                      const SizedBox(height: 16),
                      const Text("Asr Juristic Method", style: TextStyle(color: Colors.white54, fontSize: 12)),
                      const SizedBox(height: 8),
                      _buildDropdown(
                        value: prefs.juristicMethod,
                        items: JuristicMethod.values.map((m) => m.name.toUpperCase()).toList(),
                        onChanged: (value) {},
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Notifications & Reminders'),
              Card(
                color: const Color(0xFF161616),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    _buildSwitch("Fajr Notification", prefs.fajrNotifEnabled, (v) {}),
                    _buildSwitch("Dhuhr Notification", prefs.dhuhrNotifEnabled, (v) {}),
                    _buildSwitch("Asr Notification", prefs.asrNotifEnabled, (v) {}),
                    _buildSwitch("Maghrib Notification", prefs.maghribNotifEnabled, (v) {}),
                    _buildSwitch("Isha Notification", prefs.ishaNotifEnabled, (v) {}),
                    const Divider(color: Colors.white12, height: 1),
                    _buildSwitch("Missed Prayer Qaza Reminders", prefs.missedPrayerRemindersEnabled, (v) {}),
                    _buildSwitch("Post-Salah Recitation Prompt", prefs.postSalahRecitationEnabled, (v) {}),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Islamic Calendar Settings'),
              Card(
                color: const Color(0xFF161616),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Hijri Adjustment (Days)", style: TextStyle(color: Colors.white54, fontSize: 12)),
                      const SizedBox(height: 8),
                      _buildDropdown(
                        value: "Standard (0)",
                        items: ["Standard (0)"],
                        onChanged: (v) {},
                      ),
                    ],
                  ),
                ),
              ),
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

  Widget _buildDropdown({required String value, required List<String> items, required Function(String?) onChanged}) {
    // Determine a mapped display string if needed, e.g., MUSLIM_WORLD_LEAGUE to Muslim World League (MWL)
    String displayValue = value;
    if (value == "MUSLIM_WORLD_LEAGUE" || value == "MWL") displayValue = "Muslim World League (MWL)";
    if (value == "STANDARD") displayValue = "Standard (Shafi'i, etc.)";
    if (value == "HANAFI") displayValue = "Hanafi";
    if (value == "KARACHI") displayValue = "University of Islamic Sciences, Karachi";
    if (value == "ISNA") displayValue = "Islamic Society of North America (ISNA)";
    
    return DropdownButtonFormField<String>(
      dropdownColor: const Color(0xFF1E1E1E),
      icon: const SizedBox.shrink(),
      alignment: Alignment.center,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF121212),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.white54),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      value: value,
      isExpanded: true,
      selectedItemBuilder: (BuildContext context) {
        return items.map<Widget>((String item) {
          String displayItem = item;
          if (item == "MUSLIM_WORLD_LEAGUE" || item == "MWL") displayItem = "Muslim World League (MWL)";
          if (item == "STANDARD") displayItem = "Standard (Shafi'i, etc.)";
          if (item == "HANAFI") displayItem = "Hanafi";
          if (item == "KARACHI") displayItem = "University of Islamic Sciences, Karachi";
          if (item == "ISNA") displayItem = "Islamic Society of North America (ISNA)";
          return Center(
            child: Text(
              displayItem,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            ),
          );
        }).toList();
      },
      style: const TextStyle(color: Colors.white),
      items: items.map((item) {
        String displayItem = item;
        if (item == "MUSLIM_WORLD_LEAGUE" || item == "MWL") displayItem = "Muslim World League (MWL)";
        if (item == "STANDARD") displayItem = "Standard (Shafi'i, etc.)";
        if (item == "HANAFI") displayItem = "Hanafi";
        if (item == "KARACHI") displayItem = "University of Islamic Sciences, Karachi";
        if (item == "ISNA") displayItem = "Islamic Society of North America (ISNA)";
        return DropdownMenuItem(
          value: item,
          child: Text(displayItem),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildCheckbox(String title, bool value, Function(bool?) onChanged) {
    return Theme(
      data: ThemeData(
        unselectedWidgetColor: Colors.white54,
        checkboxTheme: CheckboxThemeData(
          fillColor: MaterialStateProperty.resolveWith<Color>((states) {
            if (states.contains(MaterialState.selected)) {
              return Colors.white;
            }
            return Colors.transparent;
          }),
          checkColor: MaterialStateProperty.all(Colors.black),
        ),
      ),
      child: CheckboxListTile(
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
        value: value,
        onChanged: onChanged,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        dense: true,
      ),
    );
  }

  Widget _buildSwitch(String title, bool value, Function(bool) onChanged) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
      value: value,
      onChanged: onChanged,
      activeColor: Colors.grey[400],
      activeTrackColor: Colors.grey[700],
      inactiveThumbColor: Colors.grey[600],
      inactiveTrackColor: const Color(0xFF2A2A2A),
    );
  }
}
