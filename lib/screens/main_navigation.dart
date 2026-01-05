import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../providers/app_providers.dart';
import 'home_screen.dart';
import 'calendar_screen.dart';
import 'insights_screen.dart';
import 'catch_up_screen.dart';
import 'profile_screen.dart';

class MainNavigation extends ConsumerStatefulWidget {
  final Map<String, dynamic>? localizedStrings;
  final void Function(Locale)? onChangeLanguage;

  const MainNavigation({Key? key, this.localizedStrings, this.onChangeLanguage}) : super(key: key);

  @override
  ConsumerState<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends ConsumerState<MainNavigation> {
  int _selectedIndex = 0;

  List<Widget> get _screens => [
    HomeScreen(localizedStrings: widget.localizedStrings),
    const CalendarScreen(),
    ProfileScreen(localizedStrings: widget.localizedStrings),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkMissedDays();
    });
  }

  Future<void> _checkMissedDays() async {
    final db = ref.read(databaseProvider);
    final notes = await db.getNotes();
    if (notes.isEmpty) return;

    final latestNoteDate = notes.first.date;
    final today = DateTime.now();
    final difference = today.difference(latestNoteDate).inDays;

    if (difference > 1) {
      List<DateTime> missedDates = [];
      for (int i = 1; i < difference; i++) {
        missedDates.add(latestNoteDate.add(Duration(days: i)));
      }

      if (missedDates.isNotEmpty && mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppTheme.surfaceColor,
            title: const Text('Missed a few days?'),
            content: Text('You missed ${missedDates.length} days. Would you like to catch up on your reflections?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Maybe Later')),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CatchUpScreen(missedDates: missedDates)),
                  );
                },
                child: const Text('Catch Up'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.localizedStrings ?? {};
    return Scaffold(
      body: _screens[_selectedIndex],
      appBar: AppBar(
        title: Text(t['app_title'] ?? 'DailyTrace'),
        actions: [
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language),
            onSelected: (locale) {
              if (widget.onChangeLanguage != null) widget.onChangeLanguage!(locale);
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: const Locale('en'), child: Text('English')),
              PopupMenuItem(value: const Locale('ta'), child: Text('தமிழ்')),
            ],
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: AppTheme.primaryColor,
          unselectedItemColor: Colors.white.withOpacity(0.4),
          showSelectedLabels: true,
          showUnselectedLabels: false,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(icon: const Icon(Icons.edit_note_rounded), label: t['one_line_today'] ?? 'Daily'),
            BottomNavigationBarItem(icon: const Icon(Icons.calendar_month_rounded), label: 'Track'),
            BottomNavigationBarItem(icon: const Icon(Icons.insights_rounded), label: 'Insights'),
          ],
        ),
      ),
    );
  }
}
