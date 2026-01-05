import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../models/note_model.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(notesProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.backgroundColor,
              AppTheme.backgroundColor.withBlue(40),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Journey',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                notesAsync.when(
                  data: (notes) => _buildCalendar(notes),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error: $err')),
                ),
                const SizedBox(height: 24),
                _buildLegend(),
                const SizedBox(height: 24),
                Expanded(child: _buildSelectedDayDetails(notesAsync)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalendar(List<Note> notes) {
    return GlassContainer(
      padding: const EdgeInsets.all(12),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.now(),
        focusedDay: _focusedDay,
        calendarFormat: _calendarFormat,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        },
        onFormatChanged: (format) => setState(() => _calendarFormat = format),
        eventLoader: (day) {
          return notes.where((n) => isSameDay(n.date, day)).toList();
        },
        calendarBuilders: CalendarBuilders(
          markerBuilder: (context, day, events) {
            if (events.isEmpty) return null;
            final note = events.first as Note;
            Color moodColor = _getMoodColor(note.mood);
            
            return Positioned(
              bottom: 1,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: moodColor,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: moodColor.withOpacity(0.5), blurRadius: 4)],
                ),
              ),
            );
          },
          defaultBuilder: (context, day, focusedDay) {
             // Logic to show missed days in red if not today
             if (day.isBefore(DateTime.now().subtract(const Duration(days: 1))) && 
                 notes.where((n) => isSameDay(n.date, day)).isEmpty) {
               return Center(
                 child: Text(
                   '${day.day}',
                   style: const TextStyle(color: Colors.redAccent),
                 ),
               );
             }
             return null;
          },
        ),
        calendarStyle: CalendarStyle(
          todayDecoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.3),
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.primaryColor),
          ),
          selectedDecoration: const BoxDecoration(
            color: AppTheme.secondaryColor,
            shape: BoxShape.circle,
          ),
          defaultTextStyle: const TextStyle(color: Colors.white),
          weekendTextStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
        ),
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          leftChevronIcon: Icon(Icons.chevron_left, color: Colors.white),
          rightChevronIcon: Icon(Icons.chevron_right, color: Colors.white),
        ),
      ),
    );
  }

  Color _getMoodColor(String mood) {
    // Simple heatmap mapping
    switch (mood) {
      case '😊': return Colors.greenAccent;      // Happy
      case '💪': return Colors.blueAccent;       // Strong/Energetic
      case '🤔': return Colors.purpleAccent;     // Thoughtful/Neutral
      case '😴': return Colors.tealAccent;       // Tired/Calm
      case '😔': return Colors.orangeAccent;     // Sad
      case '😫': return Colors.deepOrangeAccent; // Stressed
      case '😡': return Colors.redAccent;        // Angry
      default: return AppTheme.accentColor;
    }
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendItem(AppTheme.accentColor, 'Written'),
        const SizedBox(width: 24),
        _legendItem(Colors.redAccent, 'Missed'),
        const SizedBox(width: 24),
        _legendItem(AppTheme.primaryColor.withOpacity(0.5), 'Current'),
      ],
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
      ],
    );
  }

  Widget _buildSelectedDayDetails(AsyncValue<List<Note>> notesAsync) {
    if (_selectedDay == null) {
      return const Center(child: Text('Select a day to see details', style: TextStyle(color: Colors.white70)));
    }

    return notesAsync.when(
      data: (notes) {
        final note = notes.cast<Note?>().firstWhere(
              (n) => isSameDay(n?.date, _selectedDay),
              orElse: () => null,
            );

        if (note == null) {
          bool isPast = _selectedDay!.isBefore(DateTime.now().subtract(const Duration(days: 1)));
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(isPast ? Icons.event_busy : Icons.edit_calendar, size: 48, color: Colors.white24),
                const SizedBox(height: 12),
                Text(
                  isPast ? 'You missed this day.' : 'No entry for this day yet.',
                  style: const TextStyle(color: Colors.white30),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          child: GlassContainer(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(note.mood, style: const TextStyle(fontSize: 32)),
                    Text(
                      'Energy: ${note.energyLevel.toInt()}/10',
                      style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  note.content,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
