import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/time_entry_provider.dart';
import '../models/project.dart';
import '../models/task.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Time Tracking'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All Entries'),
            Tab(text: 'Grouped by Projects'),
          ],
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text(
                'Menu',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.folder),
              title: const Text('Projects'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/projects');
              },
            ),
            ListTile(
              leading: const Icon(Icons.checklist),
              title: const Text('Tasks'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/tasks');
              },
            ),
            ListTile(
              leading: const Icon(Icons.storage),
              title: const Text('Storage Debug'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/storage-debug');
              },
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAllEntriesTab(),
          _buildGroupedEntriesTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/add-entry'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildAllEntriesTab() {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, child) {
        if (provider.entries.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.timer, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No time entries yet!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text('Tap the + button to add your first entry.'),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: provider.entries.length,
          itemBuilder: (context, index) {
            final entry = provider.entries[index];
            final project = provider.projects.firstWhere(
                  (p) => p.id == entry.projectId,
              orElse: () => Project(id: '', name: 'Unknown'),
            );
            final task = provider.tasks.firstWhere(
                  (t) => t.id == entry.taskId,
              orElse: () => Task(id: '', name: 'Unknown'),
            );

            return Card(
              margin: const EdgeInsets.all(8),
              child: ListTile(
                title: Text('${project.name} - ${task.name}'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Time: ${entry.totalTime} hours'),
                    Text('Date: ${_formatDate(entry.date)}'),
                    if (entry.notes.isNotEmpty) Text('Note: ${entry.notes}'),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => provider.deleteTimeEntry(entry.id),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildGroupedEntriesTab() {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, child) {
        final groupedEntries = provider.entriesGroupedByProject;

        if (groupedEntries.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.timer, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No time entries yet!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text('Tap the + button to add your first entry.'),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: groupedEntries.length,
          itemBuilder: (context, index) {
            final projectName = groupedEntries.keys.elementAt(index);
            final entries = groupedEntries[projectName]!;

            return Card(
              margin: const EdgeInsets.all(8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      projectName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...entries.map((entry) {
                      final task = provider.tasks.firstWhere(
                            (t) => t.id == entry.taskId,
                        orElse: () => Task(id: '', name: 'Unknown'),
                      );
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('${task.name}: ${entry.totalTime} hours'),
                        subtitle: Text('Date: ${_formatDate(entry.date)}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => provider.deleteTimeEntry(entry.id),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}