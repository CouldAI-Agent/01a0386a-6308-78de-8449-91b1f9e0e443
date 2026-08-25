import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/time_entry.dart';

class TimeTrackerState extends ChangeNotifier {
  List<TimeEntry> _entries = [];
  bool _isLoading = true;

  List<TimeEntry> get entries => _entries;
  bool get isLoading => _isLoading;

  bool get isCurrentlyPunchedIn {
    if (_entries.isEmpty) return false;
    return _entries.last.isOngoing;
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('time_entries');
    
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      _entries = decoded.map((e) => TimeEntry.fromJson(e)).toList();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_entries.map((e) => e.toJson()).toList());
    await prefs.setString('time_entries', encoded);
  }

  void punchIn() {
    if (isCurrentlyPunchedIn) return;
    _entries.add(TimeEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      punchIn: DateTime.now(),
    ));
    saveData();
    notifyListeners();
  }

  void punchOut() {
    if (!isCurrentlyPunchedIn) return;
    
    final lastEntry = _entries.removeLast();
    _entries.add(
      TimeEntry(
        id: lastEntry.id,
        punchIn: lastEntry.punchIn,
        punchOut: DateTime.now(),
      ),
    );
    saveData();
    notifyListeners();
  }

  void updateEntry(String id, DateTime newPunchIn, DateTime? newPunchOut) {
    final index = _entries.indexWhere((e) => e.id == id);
    if (index != -1) {
      _entries[index] = TimeEntry(
        id: id,
        punchIn: newPunchIn,
        punchOut: newPunchOut,
      );
      saveData();
      notifyListeners();
    }
  }
  
  void clearData() {
    _entries.clear();
    saveData();
    notifyListeners();
  }

  List<TimeEntry> getEntriesForDate(DateTime date) {
    return _entries.where((e) {
      return e.punchIn.year == date.year &&
             e.punchIn.month == date.month &&
             e.punchIn.day == date.day;
    }).toList();
  }
  
  Duration getTotalDurationForDate(DateTime date) {
    final dayEntries = getEntriesForDate(date);
    Duration total = Duration.zero;
    for (var entry in dayEntries) {
      total += entry.duration;
    }
    return total;
  }

  Duration getWeeklyDuration(DateTime weekStart) {
    Duration total = Duration.zero;
    for (int i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      total += getTotalDurationForDate(date);
    }
    return total;
  }
}
