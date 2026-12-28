import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/quran_provider.dart';
import '../../data/models/surah_data.dart';
import 'surah_reader_screen.dart';

class QuranHubScreen extends StatelessWidget {
  const QuranHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFF0E0E10),
        appBar: AppBar(
          title: const Text('Quran Hub', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          backgroundColor: const Color(0xFF0E0E10),
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          bottom: const TabBar(
            tabs: [
              Tab(text: "Recitation Tracker"),
              Tab(text: "Recite Quran"),
            ],
            indicatorColor: Color(0xFF3A9AD9),
            labelColor: Color(0xFF3A9AD9),
            unselectedLabelColor: Colors.white54,
          ),
        ),
        body: const TabBarView(
          children: [
            _RecitationTrackerTab(),
            _ReciteQuranTab(),
          ],
        ),
      ),
    );
  }
}

class _RecitationTrackerTab extends StatelessWidget {
  const _RecitationTrackerTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<QuranProvider>(
      builder: (context, provider, child) {
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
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
                  const Text("Overall Quran Progress", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                  const SizedBox(height: 6),
                  Text("Page ${provider.currentReadPage} / 604", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: provider.overallProgressPercentage / 100,
                      backgroundColor: const Color(0xFF262629),
                      color: const Color(0xFF3A9AD9),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text("${provider.overallProgressPercentage.toStringAsFixed(1)}% Completed", style: const TextStyle(fontSize: 13, color: Colors.white54)),
                ],
              ),
            ),
            const SizedBox(height: 18),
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
                  Text("Juz ${provider.currentJuzState.juzNumber}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text("Page range: ${provider.currentJuzState.startPage} - ${provider.currentJuzState.endPage}", style: const TextStyle(color: Colors.white54, fontSize: 13)),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: provider.currentJuzState.completionPercentage / 100,
                      backgroundColor: const Color(0xFF262629),
                      color: const Color(0xFF3A9AD9),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text("${provider.currentJuzState.completionPercentage.toStringAsFixed(0)}% of Juz ${provider.currentJuzState.juzNumber} completed", style: const TextStyle(fontSize: 13, color: Colors.white54)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                _showLogRecitationDialog(context, provider);
              },
              icon: const Icon(Icons.add, color: Colors.black),
              label: const Text("Log Recitation Session", style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
              ),
            ),
            const SizedBox(height: 28),
            const Text("Recitation History", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            if (provider.recentQuranLogs.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text("No recitation logged yet. Record your progress to begin.", textAlign: TextAlign.center, style: TextStyle(color: Colors.white38)),
                ),
              )
            else
              ...provider.recentQuranLogs.map((log) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF19191C),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white10),
                ),
                child: ListTile(
                  title: Text(log.surah, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text("Pages ${log.startPage} - ${log.endPage}", style: const TextStyle(color: Colors.white54)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () => provider.deleteLog(log),
                  ),
                ),
              )),
          ],
        );
      },
    );
  }

  void _showLogRecitationDialog(BuildContext context, QuranProvider provider) {
    int startPage = provider.currentReadPage;
    int endPage = provider.currentReadPage + 1;
    String surahName = "Al-Fatihah";

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E22),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              title: const Text("Log Recitation", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: "Surah Name",
                      labelStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: const Color(0xFF262629),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    controller: TextEditingController(text: surahName),
                    onChanged: (val) => surahName = val,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: "Start Page",
                            labelStyle: const TextStyle(color: Colors.white54),
                            filled: true,
                            fillColor: const Color(0xFF262629),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          controller: TextEditingController(text: "$startPage"),
                          onChanged: (val) => startPage = int.tryParse(val) ?? startPage,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: "End Page",
                            labelStyle: const TextStyle(color: Colors.white54),
                            filled: true,
                            fillColor: const Color(0xFF262629),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          controller: TextEditingController(text: "$endPage"),
                          onChanged: (val) => endPage = int.tryParse(val) ?? endPage,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
                ),
                ElevatedButton(
                  onPressed: () {
                    provider.logRecitation(surahName, 1, 1, startPage, endPage);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _ReciteQuranTab extends StatelessWidget {
  const _ReciteQuranTab();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: SurahData.surahs.length,
      itemBuilder: (context, index) {
        final surah = SurahData.surahs[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF19191C),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white10),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF262629),
              child: Text(
                "${surah.number}",
                style: const TextStyle(color: Color(0xFF3A9AD9), fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(surah.nameEnglish, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            subtitle: Text("${surah.revelationType} • ${surah.verseCount} verses", style: const TextStyle(color: Colors.white54)),
            trailing: Text(
              surah.nameArabic,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF3A9AD9)),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SurahReaderScreen(surah: surah),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
