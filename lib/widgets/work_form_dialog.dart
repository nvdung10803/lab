import 'package:flutter/material.dart';

import '../models/work.dart';

class WorkFormDialog extends StatefulWidget {
  final Work? initial;
  const WorkFormDialog({super.key, this.initial});

  @override
  State<WorkFormDialog> createState() => _WorkFormDialogState();
}

class _WorkFormDialogState extends State<WorkFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _levelCtl;
  late final TextEditingController _worktypeCtl;
  WorkStatus _status = WorkStatus.todo;

  @override
  void initState() {
    super.initState();
    _levelCtl = TextEditingController(
      text: widget.initial?.level.toString() ?? '',
    );
    _worktypeCtl = TextEditingController(
      text: widget.initial?.worktype ?? '',
    );
    _status = widget.initial?.status ?? WorkStatus.todo;
  }

  @override
  void dispose() {
    _levelCtl.dispose();
    _worktypeCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;

    return AlertDialog(
      title: Text(isEdit ? 'Edit work' : 'Add work'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _levelCtl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Level (int)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return 'Level is required';
                  final n = int.tryParse(t);
                  if (n == null) return 'Level must be integer';
                  if (n < 0) return 'Level must be >= 0';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _worktypeCtl,
                decoration: const InputDecoration(
                  labelText: 'Worktype',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if ((v ?? '').trim().isEmpty) return 'Worktype is required';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<WorkStatus>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: WorkStatus.values
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.label),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setState(() => _status = v);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;

            final level = int.parse(_levelCtl.text.trim());
            final worktype = _worktypeCtl.text.trim();

            final work = Work(
              id: widget.initial?.id, // giữ id khi edit
              level: level,
              worktype: worktype,
              status: _status,
            );

            Navigator.pop(context, work);
          },
          child: Text(isEdit ? 'Save' : 'Create'),
        ),
      ],
    );
  }
}
