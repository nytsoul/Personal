import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../models/note_model.dart';
import 'package:intl/intl.dart';

class CatchUpScreen extends ConsumerStatefulWidget {
  final List<DateTime> missedDates;
  const CatchUpScreen({super.key, required this.missedDates});

  @override
  ConsumerState<CatchUpScreen> createState() => _CatchUpScreenState();
}

class _CatchUpScreenState extends ConsumerState<CatchUpScreen> {
  final TextEditingController _controller = TextEditingController();
  int _currentIndex = 0;

  void _saveCurrentAndNext() async {
    if (_controller.text.trim().isEmpty) return;

    final note = Note(
      content: _controller.text.trim(),
      date: widget.missedDates[_currentIndex],
      mood: '🤔',
      energyLevel: 5.0,
      isCatchUp: true,
    );

    await ref.read(databaseProvider).insertNote(note);
    
    if (_currentIndex < widget.missedDates.length - 1) {
      setState(() {
        _currentIndex++;
        _controller.clear();
      });
    } else {
      ref.invalidate(todayNoteProvider);
      ref.invalidate(streakProvider);
      ref.invalidate(notesProvider);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = widget.missedDates[_currentIndex];

    return Scaffold(
      appBar: AppBar(title: const Text('Catch-Up Mode')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Text(
              'Reflecting on ${DateFormat('EEEE, MMM d').format(date)}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Step ${_currentIndex + 1} of ${widget.missedDates.length}',
              style: TextStyle(color: Colors.white.withOpacity(0.5)),
            ),
            const SizedBox(height: 32),
            Expanded(
              child: GlassContainer(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _controller,
                  maxLines: null,
                  decoration: const InputDecoration(
                    hintText: 'What happened this day? Even a sentence helps.',
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveCurrentAndNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondaryColor,
                minimumSize: const Size(double.infinity, 56),
              ),
              child: Text(_currentIndex < widget.missedDates.length - 1 ? 'Next Date' : 'Finish Catch-Up'),
            ),
          ],
        ),
      ),
    );
  }
}
