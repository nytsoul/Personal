import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../services/database_service.dart';
import '../models/note_model.dart';
import '../models/habit_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedMode = 'General';
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedMode = prefs.getString('life_mode') ?? 'General';
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    });
  }

  Future<void> _setMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('life_mode', mode);
    setState(() {
      _selectedMode = mode;
    });
  }

  Future<void> _exportData() async {
    try {
      final db = DatabaseService();
      final notes = await db.getNotes();
      final logs = await db.getAllHabitLogs();

      // create CSV for notes
      String noteCsv = "Date,Content,Mood,Energy,CatchUp\n";
      for (var n in notes) {
        String cleanContent = n.content.replaceAll((","), " ").replaceAll("\n", " ");
        noteCsv += "${n.date.toIso8601String()},${cleanContent},${n.mood},${n.energyLevel},${n.isCatchUp}\n";
      }

      // create CSV for logs
      String logCsv = "HabitID,Date,Completed\n";
      for (var l in logs) {
        logCsv += "${l.habitId},${l.date.toIso8601String()},${l.isCompleted}\n";
      }

      final dir = await getTemporaryDirectory();
      final noteFile = File('${dir.path}/dailytrace_notes.csv');
      final logFile = File('${dir.path}/dailytrace_habits.csv');

      await noteFile.writeAsString(noteCsv);
      await logFile.writeAsString(logCsv);

      await Share.shareXFiles([XFile(noteFile.path), XFile(logFile.path)], text: 'DailyTrace Export Data');
    } catch (e) {
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DayZero Settings')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Life Mode', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Choose the prompts that fit your life.', style: TextStyle(color: Colors.white54)),
            const SizedBox(height: 20),
            GlassContainer(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: ['General', 'Student', 'Professional', 'Wellness'].map((mode) {
                  final isSelected = _selectedMode == mode;
                  return ListTile(
                    title: Text(mode, style: const TextStyle(fontWeight: FontWeight.bold)),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: AppTheme.accentColor)
                        : const Icon(Icons.circle_outlined, color: Colors.white24),
                    onTap: () => _setMode(mode),
                    tileColor: isSelected ? Colors.white.withOpacity(0.05) : null,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 32),
            const Text('Data Management', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            GlassContainer(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: const Icon(Icons.download_rounded, color: AppTheme.primaryColor),
                title: const Text('Export Date to CSV', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Save your journal and habits.', style: TextStyle(color: Colors.white54, fontSize: 12)),
                onTap: _exportData,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
