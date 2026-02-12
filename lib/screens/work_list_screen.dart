import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/work.dart';
import '../providers/work_provider.dart';
import '../widgets/work_form_dialog.dart';

class WorkListScreen extends StatelessWidget {
  const WorkListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorkProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab - Works'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => context.read<WorkProvider>().fetchWorks(
                  search: context.read<WorkProvider>().searchText,
                ),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await showDialog<Work>(
            context: context,
            builder: (_) => const WorkFormDialog(),
          );
          if (created != null) {
            await context.read<WorkProvider>().addWork(created);
          }
        },
        label: const Text('Add'),
        icon: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          _SearchBar(
            value: p.searchText,
            onChanged: (v) => context.read<WorkProvider>().setSearchText(v),
            onSearch: () => context.read<WorkProvider>().search(),
            onClear: () {
              context.read<WorkProvider>().setSearchText('');
              context.read<WorkProvider>().fetchWorks();
            },
          ),
          if (p.loading) const LinearProgressIndicator(minHeight: 3),
          if (p.error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.error_outline),
                  const SizedBox(width: 8),
                  Expanded(child: Text(p.error!)),
                ],
              ),
            ),
          Expanded(
            child: _BodyList(works: p.works),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback onSearch;
  final VoidCallback onClear;

  const _SearchBar({
    required this.value,
    required this.onChanged,
    required this.onSearch,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: TextEditingController(text: value)
                ..selection = TextSelection.collapsed(offset: value.length),
              onChanged: onChanged,
              onSubmitted: (_) => onSearch(),
              decoration: const InputDecoration(
                labelText: 'Search (q=...)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onSearch,
            child: const Text('Search'),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: onClear,
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _BodyList extends StatelessWidget {
  final List<Work> works;
  const _BodyList({required this.works});

  @override
  Widget build(BuildContext context) {
    if (works.isEmpty) {
      return const Center(
        child: Text('No data'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: works.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final w = works[index];
        return Card(
          child: ListTile(
            title: Text('Level: ${w.level} • ${w.worktype}'),
            subtitle: Text('Status: ${w.status.label}'),
            trailing: Wrap(
              spacing: 8,
              children: [
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    final updated = await showDialog<Work>(
                      context: context,
                      builder: (_) => WorkFormDialog(initial: w),
                    );
                    if (updated != null) {
                      await context.read<WorkProvider>().editWork(updated);
                    }
                  },
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Delete'),
                        content: Text('Delete work id=${w.id}?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );

                    if (ok == true && w.id != null) {
                      await context.read<WorkProvider>().removeWork(w.id!);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
