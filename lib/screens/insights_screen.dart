import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../models/note_model.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesProvider);
    final consistencyAsync = ref.watch(consistencyProvider);
    final longestStreakAsync = ref.watch(longestStreakProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.backgroundColor,
              AppTheme.backgroundColor.withRed(40),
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
                  'Mind Insights',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                _buildStatsRow(consistencyAsync, longestStreakAsync),
                const SizedBox(height: 32),
                _buildSmartSuggestion(ref),
                const SizedBox(height: 32),
                _buildTimeInsights(notesAsync),
                const SizedBox(height: 32),
                Text(
                  'Mood Trends',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: notesAsync.when(
                    data: (notes) => _buildMoodList(notes),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(child: Text('Error: $err')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSmartSuggestion(WidgetRef ref) {
    final suggestionAsync = ref.watch(suggestionProvider);
    
    return suggestionAsync.when(
      data: (msg) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [AppTheme.secondaryColor.withOpacity(0.2), AppTheme.backgroundColor]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.secondaryColor.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            const Icon(Icons.auto_awesome, color: AppTheme.primaryColor, size: 30),
            const SizedBox(width: 16),
            Expanded(child: Text(msg, style: const TextStyle(fontSize: 16, color: Colors.white))),
          ],
        ),
      ).animate().shimmer(duration: 2.seconds, color: Colors.white10),
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildStatsRow(AsyncValue<double> consistency, AsyncValue<int> longest) {
    return Row(
      children: [
        Expanded(
          child: GlassContainer(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text('Consistency', style: TextStyle(color: Colors.white60)),
                const SizedBox(height: 8),
                consistency.when(
                  data: (val) => Text('${val.toInt()}%', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.accentColor)),
                  loading: () => const Text('...', style: TextStyle(fontSize: 24)),
                  error: (_, __) => const Text('0%', style: TextStyle(fontSize: 24)),
                ),
                const Text('Last 7 days', style: TextStyle(fontSize: 10, color: Colors.white30)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: GlassContainer(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text('Best Streak', style: TextStyle(color: Colors.white60)),
                const SizedBox(height: 8),
                longest.when(
                  data: (val) => Text('$val Days', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.secondaryColor)),
                  loading: () => const Text('...', style: TextStyle(fontSize: 24)),
                  error: (_, __) => const Text('0', style: TextStyle(fontSize: 24)),
                ),
                const Text('All-time record', style: TextStyle(fontSize: 10, color: Colors.white30)),
              ],
            ),
          ),
        ),
      ],
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildMoodList(List<Note> notes) {
    if (notes.isEmpty) {
      return const Center(child: Text('Start writing to see trends!', style: TextStyle(color: Colors.white38)));
    }

    Map<String, int> moodFreq = {};
    for (var n in notes) {
      moodFreq[n.mood] = (moodFreq[n.mood] ?? 0) + 1;
    }
    
    var sortedMoods = moodFreq.entries.toList()..sort((a,b) => b.value.compareTo(a.value));

    return ListView.builder(
      itemCount: sortedMoods.length,
      itemBuilder: (context, index) {
        final entry = sortedMoods[index];
        final percentage = (entry.value / notes.length) * 100;
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Text(entry.key, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Frequency', style: TextStyle(color: Colors.white.withOpacity(0.8), fontWeight: FontWeight.bold)),
                          Text('${percentage.toInt()}%', style: const TextStyle(color: AppTheme.primaryColor)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: entry.value / notes.length,
                          backgroundColor: Colors.white.withOpacity(0.05),
                          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor.withOpacity(0.6)),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1);
      },
    );
  }

  Widget _buildTimeInsights(AsyncValue<List<Note>> notesAsync) {
    return notesAsync.when(
      data: (notes) {
        if (notes.isEmpty) return const SizedBox.shrink();

        Map<String, int> timeSlots = {'Morning': 0, 'Afternoon': 0, 'Evening': 0, 'Night': 0};
        for (var n in notes) {
          int hour = n.date.hour;
          if (hour >= 5 && hour < 12) timeSlots['Morning'] = timeSlots['Morning']! + 1;
          else if (hour >= 12 && hour < 17) timeSlots['Afternoon'] = timeSlots['Afternoon']! + 1;
          else if (hour >= 17 && hour < 21) timeSlots['Evening'] = timeSlots['Evening']! + 1;
          else timeSlots['Night'] = timeSlots['Night']! + 1;
        }

        var favoriteSlot = timeSlots.entries.reduce((a, b) => a.value > b.value ? a : b);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Writing Patterns', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            GlassContainer(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Icon(Icons.access_time_filled, color: AppTheme.primaryColor, size: 32),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Peak Writing Time', style: TextStyle(color: Colors.white60)),
                      Text(favoriteSlot.key, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
