import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageDebugScreen extends StatelessWidget {
  const StorageDebugScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Local Storage Debug')),
      body: FutureBuilder<SharedPreferences>(
        future: SharedPreferences.getInstance(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final prefs = snapshot.data!;
          final projectsJson = prefs.getString('projects') ?? '[]';
          final tasksJson = prefs.getString('tasks') ?? '[]';
          final entriesJson = prefs.getString('timeEntries') ?? '[]';

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStorageItem('projects', projectsJson),
                const SizedBox(height: 16),
                _buildStorageItem('tasks', tasksJson),
                const SizedBox(height: 16),
                _buildStorageItem('timeEntries', entriesJson),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    prefs.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Storage cleared')),
                    );
                    // Force rebuild
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const StorageDebugScreen()),
                    );
                  },
                  child: const Text('Clear Storage'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStorageItem(String key, String jsonData) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Key: $key',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Value: $jsonData',
              style: const TextStyle(fontFamily: 'Monospace'),
            ),
          ],
        ),
      ),
    );
  }
}