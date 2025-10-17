import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';

class TimeEntryProvider with ChangeNotifier {
  List<Project> _projects = [];
  List<Task> _tasks = [];
  List<TimeEntry> _entries = [];

  List<Project> get projects => _projects;
  List<Task> get tasks => _tasks;
  List<TimeEntry> get entries => _entries;

  TimeEntryProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load projects
      final projectsJson = prefs.getString('projects');
      if (projectsJson != null) {
        final projectsList = json.decode(projectsJson) as List;
        _projects = projectsList.map((json) => Project.fromJson(json)).toList();
      }

      // Load tasks
      final tasksJson = prefs.getString('tasks');
      if (tasksJson != null) {
        final tasksList = json.decode(tasksJson) as List;
        _tasks = tasksList.map((json) => Task.fromJson(json)).toList();
      }

      // Load time entries
      final entriesJson = prefs.getString('timeEntries');
      if (entriesJson != null) {
        final entriesList = json.decode(entriesJson) as List;
        _entries = entriesList.map((json) => TimeEntry.fromJson(json)).toList();
      }

      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading data: $e');
      }
    }
  }

  Future<void> _saveProjects() async {
    final prefs = await SharedPreferences.getInstance();
    final projectsJson = json.encode(_projects.map((p) => p.toJson()).toList());
    await prefs.setString('projects', projectsJson);
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = json.encode(_tasks.map((t) => t.toJson()).toList());
    await prefs.setString('tasks', tasksJson);
  }

  Future<void> _saveEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final entriesJson = json.encode(_entries.map((e) => e.toJson()).toList());
    await prefs.setString('timeEntries', entriesJson);
  }

  Future<void> addProject(Project project) async {
    _projects.add(project);
    await _saveProjects();
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    _tasks.add(task);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> addTimeEntry(TimeEntry entry) async {
    _entries.add(entry);
    await _saveEntries();
    notifyListeners();
  }

  Future<void> deleteTimeEntry(String id) async {
    _entries.removeWhere((entry) => entry.id == id);
    await _saveEntries();
    notifyListeners();
  }

  Future<void> deleteProject(String id) async {
    _projects.removeWhere((project) => project.id == id);
    // Also remove time entries for this project
    _entries.removeWhere((entry) => entry.projectId == id);
    await _saveProjects();
    await _saveEntries();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((task) => task.id == id);
    await _saveTasks();
    notifyListeners();
  }

  // Group entries by project
  Map<String, List<TimeEntry>> get entriesGroupedByProject {
    final grouped = <String, List<TimeEntry>>{};

    for (final entry in _entries) {
      final project = _projects.firstWhere(
            (p) => p.id == entry.projectId,
        orElse: () => Project(id: 'unknown', name: 'Unknown Project'),
      );

      if (!grouped.containsKey(project.name)) {
        grouped[project.name] = [];
      }
      grouped[project.name]!.add(entry);
    }

    return grouped;
  }
}