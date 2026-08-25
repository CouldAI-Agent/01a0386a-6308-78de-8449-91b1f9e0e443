import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../state/time_tracker_state.dart';

class WeeklySummaryScreen extends StatelessWidget {
  const WeeklySummaryScreen({super.key});

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    return "${duration.inHours}h ${twoDigitMinutes}m";
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TimeTrackerState>(
      builder: (context, state, child) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final now = DateTime.now();
        // Calculate start of the week (assuming Monday as start)
        final int currentDay = now.weekday;
        final DateTime startOfWeek = now.subtract(Duration(days: currentDay - 1));
        
        final weeklyTotal = state.getWeeklyDuration(startOfWeek);
        
        return CustomScrollView(
          slivers: [
            SliverAppBar(
              title: const Text('Weekly Summary'),
              centerTitle: true,
              floating: true,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Text(
                      'This Week',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _formatDuration(weeklyTotal),
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${DateFormat.MMMd().format(startOfWeek)} - ${DateFormat.MMMd().format(startOfWeek.add(const Duration(days: 6)))}',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final date = startOfWeek.add(Duration(days: index));
                    final dailyTotal = state.getTotalDurationForDate(date);
                    final isToday = date.day == now.day && date.month == now.month && date.year == now.year;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8.0),
                      elevation: isToday ? 2 : 0,
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                          color: isToday 
                              ? Theme.of(context).colorScheme.primary 
                              : Theme.of(context).colorScheme.outlineVariant,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: Container(
                          width: 48,
                          alignment: Alignment.center,
                          child: Text(
                            DateFormat.E().format(date),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                              color: isToday ? Theme.of(context).colorScheme.primary : null,
                            ),
                          ),
                        ),
                        title: Text(DateFormat.MMMd().format(date)),
                        trailing: Text(
                          _formatDuration(dailyTotal),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: dailyTotal > Duration.zero 
                                ? null 
                                : Colors.grey,
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: 7,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
