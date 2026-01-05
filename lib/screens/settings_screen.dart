import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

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
          ],
        ),
      ),
    );
  }
}
