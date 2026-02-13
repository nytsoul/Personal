import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'settings_screen.dart';
import 'profile_screen.dart';
import 'manage_habits_screen.dart';
import '../models/habit_model.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../models/note_model.dart';
import '../services/database_service.dart';
import '../services/prompt_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? localizedStrings;

  const HomeScreen({Key? key, this.localizedStrings}) : super(key: key);

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _tagController = TextEditingController();
  List<String> _tags = [];
  String _selectedMood = '😊';
  double _energyLevel = 5.0;
  late String _prompt;
  bool _isOneLineMode = false;

  @override
  void initState() {
    super.initState();
    _prompt = "Loading...";
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isOneLineMode = prefs.getBool('one_line_mode') ?? false;
      String mode = prefs.getString('life_mode') ?? 'General';
      _prompt = PromptService.getRandomPrompt(mode);
    });
  }

  Future<void> _toggleOneLineMode(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('one_line_mode', val);
    setState(() {
      _isOneLineMode = val;
    });
  }

  final List<String> _moods = ['😊', '😔', '😫', '😡', '😴', '💪', '🤔'];

  @override
  Widget build(BuildContext context) {
    final todayNoteAsync = ref.watch(todayNoteProvider);
    final streakAsync = ref.watch(streakProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.backgroundColor,
              AppTheme.backgroundColor.withBlue(60),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(streakAsync),
                const SizedBox(height: 24),
                _buildHabitTracker(ref),
                const SizedBox(height: 24),
                Expanded(
                  child: todayNoteAsync.when(
                    data: (note) {
                      if (note != null) {
                        return _buildAlreadyWrittenNote(note);
                      }
                      return _buildNoteEditor();
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AsyncValue<int> streakAsync) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DayZero',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              'Miss nothing. Reflect everything.',
              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12),
            ),
          ],
        ),
        Row(
          children: [
            streakAsync.when(
              data: (streak) => GlassContainer(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Text(
                      '$streak',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ],
                ),
              ).animate().scale(),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(width: 12),
            IconButton(
              onPressed: () => Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const ProfileScreen())
              ).then((_) => _loadSettings()),
              icon: const Icon(Icons.person_rounded, color: Colors.white),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNoteEditor() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isOneLineMode
                    ? (widget.localizedStrings?['one_line_today'] ?? 'One Line Today')
                    : (widget.localizedStrings?['how_was_your_day'] ?? 'How was your day?'),
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
              ),
              Switch(
                value: _isOneLineMode,
                onChanged: _toggleOneLineMode,
                activeColor: AppTheme.accentColor,
              ),
            ],
          ),
          const SizedBox(height: 20),
          GlassContainer(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              maxLines: _isOneLineMode ? 1 : 10,
              decoration: InputDecoration(
                hintText: _isOneLineMode
                    ? (widget.localizedStrings?['note_hint'] ?? 'Summarize your day in one line...')
                    : _prompt,
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
              ),
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ).animate().fadeIn(duration: 500.ms),
          const SizedBox(height: 18),
          // Tag input
          GlassContainer(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _tagController,
                        decoration: const InputDecoration(
                          hintText: 'Add a tag (e.g. #work, #happy)',
                          border: InputBorder.none,
                        ),
                        onSubmitted: (val) {
                          if (val.trim().isNotEmpty && !_tags.contains(val.trim())) {
                            setState(() {
                              _tags.add(val.trim());
                              _tagController.clear();
                            });
                          }
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, color: Colors.white70),
                      onPressed: () {
                        final val = _tagController.text.trim();
                        if (val.isNotEmpty && !_tags.contains(val)) {
                          setState(() {
                            _tags.add(val);
                            _tagController.clear();
                          });
                        }
                      },
                    ),
                  ],
                ),
                if (_tags.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    children: _tags.map((tag) => Chip(
                      label: Text(tag, style: const TextStyle(color: Colors.white)),
                      backgroundColor: AppTheme.secondaryColor.withOpacity(0.7),
                      deleteIcon: const Icon(Icons.close, size: 16, color: Colors.white70),
                      onDeleted: () {
                        setState(() {
                          _tags.remove(tag);
                        });
                      },
                    )).toList(),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _buildMoodPicker(),
          const SizedBox(height: 18),
          _buildEnergySlider(),
          const SizedBox(height: 28),
          Center(
            child: ElevatedButton(
              onPressed: _saveNote,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentColor,
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                elevation: 8,
              ),
              child: const Text('Save Entry', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Today\'s Mood', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _moods.map((m) => GestureDetector(
            onTap: () => setState(() => _selectedMood = m),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _selectedMood == m ? AppTheme.primaryColor.withOpacity(0.3) : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: _selectedMood == m ? AppTheme.primaryColor : Colors.white.withOpacity(0.1),
                ),
              ),
              child: Text(m, style: const TextStyle(fontSize: 24)),
            ),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildEnergySlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Energy Level', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            Text('${_energyLevel.toInt()}/10', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: _energyLevel,
          min: 1,
          max: 10,
          divisions: 9,
          activeColor: AppTheme.primaryColor,
          onChanged: (val) => setState(() => _energyLevel = val),
        ),
      ],
    );
  }

  Widget _buildAlreadyWrittenNote(Note note) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('✨', style: TextStyle(fontSize: 64)),
        const SizedBox(height: 16),
        Text(
          'Your day is tracked!',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
        ),
        const SizedBox(height: 12),
        Text(
          'You\'ve already written your note for today. Great job keeping the habit!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16),
        ),
        const SizedBox(height: 32),
        GlassContainer(
          padding: const EdgeInsets.all(20),
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(note.mood, style: const TextStyle(fontSize: 32)),
                  Text(
                    'Energy: ${note.energyLevel.toInt()}/10',
                    style: TextStyle(color: AppTheme.accentColor, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (note.tags.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Wrap(
                    spacing: 8,
                    children: note.tags.map((tag) => Chip(
                      label: Text(tag, style: const TextStyle(color: Colors.white)),
                      backgroundColor: AppTheme.secondaryColor.withOpacity(0.7),
                    )).toList(),
                  ),
                ),
              Text(
                note.content,
                style: const TextStyle(fontSize: 16, height: 1.5, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ).animate().slideY(begin: 0.1, duration: 500.ms).fadeIn(),
      ],
    );
  }

  Widget _buildHabitTracker(WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);
    final logsAsync = ref.watch(todayHabitLogsProvider);

    return habitsAsync.when(
      data: (habits) {
        if (habits.isEmpty) {
          return GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Start tracking habits!', style: TextStyle(color: Colors.white70)),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ManageHabitsScreen()),
                  ).then((_) {
                    ref.invalidate(habitsProvider);
                    ref.invalidate(todayHabitLogsProvider);
                  }),
                  child: const Text('Add Habits'),
                )
              ],
            ),
          );
        }

        return logsAsync.when(
          data: (logs) {
            return SizedBox(
              height: 90,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: habits.length + 1,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  if (index == habits.length) {
                    return Center(
                      child: IconButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ManageHabitsScreen()),
                        ).then((_) {
                           ref.invalidate(habitsProvider);
                           ref.invalidate(todayHabitLogsProvider);
                        }),
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.edit, size: 20, color: Colors.white70),
                        ),
                      ),
                    );
                  }

                  final habit = habits[index];
                  final isCompleted = logs.any((l) => l.habitId == habit.id && l.isCompleted);

                  return Column(
                    children: [
                      InkWell(
                        onTap: () async {
                           final log = HabitLog(
                             habitId: habit.id!,
                             date: DateTime.now(),
                             isCompleted: !isCompleted
                           );
                           await ref.read(databaseProvider).logHabit(log);
                           ref.invalidate(todayHabitLogsProvider);
                        },
                        child: AnimatedContainer(
                          duration: 300.ms,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isCompleted ? AppTheme.accentColor : Colors.white.withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isCompleted ? AppTheme.accentColor : Colors.white.withOpacity(0.2)
                            )
                          ),
                          child: Text(
                            habit.icon,
                            style: TextStyle(
                              fontSize: 24,
                              color: isCompleted ? Colors.white : Colors.white.withOpacity(0.5)
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        habit.title,
                        style: TextStyle(
                          fontSize: 12,
                          color: isCompleted ? Colors.white : Colors.white.withOpacity(0.5)
                        ),
                      ),
                    ],
                  ).animate(target: isCompleted ? 1 : 0).scale(begin: const Offset(1,1), end: const Offset(1.1, 1.1));
                },
              ),
            );
          },
          loading: () => const SizedBox(height: 90, child: Center(child: CircularProgressIndicator())),
          error: (_, __) => const SizedBox.shrink(),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  void _saveNote() async {
    if (_controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write something first!')),
      );
      return;
    }

    final note = Note(
      content: _controller.text.trim(),
      date: DateTime.now(),
      mood: _selectedMood,
      energyLevel: _energyLevel,
      tags: List<String>.from(_tags),
    );

    await ref.read(databaseProvider).insertNote(note);
    ref.invalidate(todayNoteProvider);
    ref.invalidate(streakProvider);
    ref.invalidate(notesProvider);
    ref.invalidate(consistencyProvider);

    setState(() {
      _controller.clear();
      _tags.clear();
      _tagController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Note saved successfully! 🔥')),
    );
  }
}
