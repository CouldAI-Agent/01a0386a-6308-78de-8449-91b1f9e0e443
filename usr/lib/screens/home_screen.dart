import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../state/time_tracker_state.dart';
import 'weekly_summary_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _DailyView(),
      const WeeklySummaryScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.date_range_outlined),
            selectedIcon: Icon(Icons.date_range),
            label: 'Weekly',
          ),
        ],
      ),
    );
  }
}

class _DailyView extends StatelessWidget {
  const _DailyView();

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
        final todayEntries = state.getEntriesForDate(now);
        final totalToday = state.getTotalDurationForDate(now);
        
        return CustomScrollView(
          slivers: [
            SliverAppBar(
              title: const Text('Time Stamp'),
              centerTitle: true,
              floating: true,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Text(
                      DateFormat.yMMMMEEEEd().format(now),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _formatDuration(totalToday),
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const Text('Total Today'),
                    const SizedBox(height: 48),
                    _PunchButton(
                      isPunchedIn: state.isCurrentlyPunchedIn,
                      onPressed: () {
                        if (state.isCurrentlyPunchedIn) {
                          state.punchOut();
                        } else {
                          state.punchIn();
                        }
                      },
                    ),
                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Text(
                          'Today\'s Activity',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      );
                    }
                    
                    final entry = todayEntries[todayEntries.length - index];
                    final inFormat = DateFormat.jm().format(entry.punchIn);
                    final outFormat = entry.punchOut != null
                        ? DateFormat.jm().format(entry.punchOut!)
                        : 'Active';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8.0),
                      child: ListTile(
                        onTap: () => _showEditDialog(context, entry, state),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: entry.isOngoing 
                              ? Colors.green.withOpacity(0.1) 
                              : Theme.of(context).colorScheme.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            entry.isOngoing ? Icons.play_arrow : Icons.stop,
                            color: entry.isOngoing ? Colors.green : Colors.grey,
                          ),
                        ),
                        title: Text('$inFormat - $outFormat'),
                        trailing: Text(
                          _formatDuration(entry.duration),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  },
                  childCount: todayEntries.length + 1,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showEditDialog(BuildContext context, TimeEntry entry, TimeTrackerState state) async {
    TimeOfDay? newInTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(entry.punchIn),
      helpText: 'Edit Punch In Time',
    );

    if (newInTime == null) return;

    TimeOfDay? newOutTime;
    if (entry.punchOut != null) {
      if (!context.mounted) return;
      newOutTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(entry.punchOut!),
        helpText: 'Edit Punch Out Time',
      );
      if (newOutTime == null) return;
    }

    final updatedPunchIn = DateTime(
      entry.punchIn.year,
      entry.punchIn.month,
      entry.punchIn.day,
      newInTime.hour,
      newInTime.minute,
    );

    DateTime? updatedPunchOut;
    if (newOutTime != null && entry.punchOut != null) {
      updatedPunchOut = DateTime(
        entry.punchOut!.year,
        entry.punchOut!.month,
        entry.punchOut!.day,
        newOutTime.hour,
        newOutTime.minute,
      );
    }

    final updatedEntry = TimeEntry(
      id: entry.id,
      punchIn: updatedPunchIn,
      punchOut: updatedPunchOut ?? entry.punchOut,
    );

    state.updateEntry(updatedEntry);
  }
}

class _PunchButton extends StatelessWidget {
  final bool isPunchedIn;
  final VoidCallback onPressed;

  const _PunchButton({
    required this.isPunchedIn,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isPunchedIn 
              ? Theme.of(context).colorScheme.errorContainer
              : Theme.of(context).colorScheme.primaryContainer,
          boxShadow: [
            BoxShadow(
              color: (isPunchedIn 
                  ? Theme.of(context).colorScheme.error 
                  : Theme.of(context).colorScheme.primary).withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isPunchedIn ? Icons.front_hand : Icons.touch_app,
              size: 64,
              color: isPunchedIn 
                  ? Theme.of(context).colorScheme.onErrorContainer
                  : Theme.of(context).colorScheme.onPrimaryContainer,
            ),
            const SizedBox(height: 16),
            Text(
              isPunchedIn ? 'PUNCH OUT' : 'PUNCH IN',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isPunchedIn 
                    ? Theme.of(context).colorScheme.onErrorContainer
                    : Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
