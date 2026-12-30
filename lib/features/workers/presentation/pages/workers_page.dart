import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/widgets/right_side_sheet.dart';
import '../../data/workers_repository.dart';

class WorkersPage extends StatefulWidget {
  const WorkersPage({super.key});
  @override
  State<WorkersPage> createState() => _WorkersPageState();
}

class _WorkersPageState extends State<WorkersPage> {
  final WorkersRepository _repo = sl<WorkersRepository>();
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _attendanceDate = DateTime.now();
  late Future<List<WorkerRecord>> _workers;
  late Future<Map<String, AttendanceRecord>> _attendance;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    _workers = _repo.listWorkers();
    _attendance = _repo.attendanceForMonth(_month);
  }

  Future<void> _editWorker([WorkerRecord? worker]) async {
    final result = await showRightSideSheet<bool>(
      context: context,
      title: worker == null ? 'Add worker' : 'Edit worker',
      width: 480,
      builder: (_) => _WorkerDialog(repository: _repo, worker: worker),
    );
    if (result == true && mounted) setState(_refresh);
  }

  Future<void> _markAttendance(WorkerRecord worker, String status) async {
    await _repo.recordAttendance(
      workerId: worker.id,
      date: _attendanceDate,
      status: status,
    );
    if (mounted) setState(_refresh);
  }

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat('#,##0.00');
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Workers & attendance',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              FilledButton.icon(
                onPressed: () => _editWorker(),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Add worker'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Absence deduction is monthly salary ÷ calendar days in the month, per absent day.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() {
                  _month = DateTime(_month.year, _month.month - 1);
                  _refresh();
                }),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                DateFormat.yMMMM().format(_month),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                onPressed: () => setState(() {
                  _month = DateTime(_month.year, _month.month + 1);
                  _refresh();
                }),
                icon: const Icon(Icons.chevron_right),
              ),
              const SizedBox(width: 20),
              OutlinedButton.icon(
                onPressed: () async {
                  final selected = await showDatePicker(
                    context: context,
                    initialDate: _attendanceDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (selected != null)
                    setState(() {
                      _attendanceDate = selected;
                      _month = DateTime(selected.year, selected.month);
                      _refresh();
                    });
                },
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  'Attendance: ${DateFormat.yMMMd().format(_attendanceDate)}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<WorkerRecord>>(
              future: _workers,
              builder: (context, workersSnapshot) {
                if (workersSnapshot.connectionState != ConnectionState.done)
                  return const Center(child: CircularProgressIndicator());
                if (workersSnapshot.hasError)
                  return Center(
                    child: Text(
                      'Could not load workers: ${workersSnapshot.error}',
                    ),
                  );
                final workers = workersSnapshot.data ?? [];
                if (workers.isEmpty)
                  return const Center(
                    child: Text('No workers yet. Add a worker to get started.'),
                  );
                return FutureBuilder<Map<String, AttendanceRecord>>(
                  future: _attendance,
                  builder: (context, attendanceSnapshot) {
                    if (!attendanceSnapshot.hasData)
                      return const Center(child: CircularProgressIndicator());
                    final attendance = attendanceSnapshot.data!;
                    return ListView.separated(
                      itemCount: workers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final worker = workers[index];
                        final absences = attendance.entries
                            .where(
                              (e) =>
                                  e.key.startsWith('${worker.id}:') &&
                                  e.value.status == 'absent',
                            )
                            .length;
                        final dailyRate =
                            worker.monthlySalary /
                            DateUtils.getDaysInMonth(_month.year, _month.month);
                        final deduction = dailyRate * absences;
                        final record =
                            attendance['${worker.id}:${DateFormat('yyyy-MM-dd').format(_attendanceDate)}'];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 26,
                                  backgroundImage:
                                      worker.photoPath != null &&
                                          File(worker.photoPath!).existsSync()
                                      ? FileImage(File(worker.photoPath!))
                                      : null,
                                  child:
                                      worker.photoPath == null ||
                                          !File(worker.photoPath!).existsSync()
                                      ? const Icon(Icons.person_outline)
                                      : null,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        worker.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      Text(worker.jobTitle),
                                      if (worker.phone != null)
                                        Text(worker.phone!),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    'Salary ${money.format(worker.monthlySalary)}\nAbsent $absences day(s) · Deduction ${money.format(deduction)}\nEstimated pay ${money.format((worker.monthlySalary - deduction).clamp(0, worker.monthlySalary))}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ),
                                Wrap(
                                  spacing: 5,
                                  children: [
                                    OutlinedButton(
                                      onPressed: record?.status == 'present'
                                          ? null
                                          : () => _markAttendance(
                                              worker,
                                              'present',
                                            ),
                                      child: const Text('Present'),
                                    ),
                                    OutlinedButton(
                                      onPressed: record?.status == 'absent'
                                          ? null
                                          : () => _markAttendance(
                                              worker,
                                              'absent',
                                            ),
                                      child: const Text('Absent'),
                                    ),
                                  ],
                                ),
                                IconButton(
                                  tooltip: 'Edit worker',
                                  onPressed: () => _editWorker(worker),
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkerDialog extends StatefulWidget {
  const _WorkerDialog({required this.repository, this.worker});
  final WorkersRepository repository;
  final WorkerRecord? worker;
  @override
  State<_WorkerDialog> createState() => _WorkerDialogState();
}

class _WorkerDialogState extends State<_WorkerDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _job;
  late final TextEditingController _salary;
  late final TextEditingController _phone;
  String? _photo;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final w = widget.worker;
    _name = TextEditingController(text: w?.name ?? '');
    _job = TextEditingController(text: w?.jobTitle ?? '');
    _salary = TextEditingController(text: w?.monthlySalary.toString() ?? '');
    _phone = TextEditingController(text: w?.phone ?? '');
    _photo = w?.photoPath;
  }

  @override
  void dispose() {
    _name.dispose();
    _job.dispose();
    _salary.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Worker name'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter a name' : null,
                ),
                TextFormField(
                  controller: _job,
                  decoration: const InputDecoration(
                    labelText: 'Job title / work name',
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Enter a job title'
                      : null,
                ),
                TextFormField(
                  controller: _salary,
                  decoration: const InputDecoration(
                    labelText: 'Monthly salary',
                    prefixText: 'ETB ',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (v) {
                    final n = double.tryParse(v ?? '');
                    return n == null || n < 0 ? 'Enter a valid salary' : null;
                  },
                ),
                TextFormField(
                  controller: _phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone (optional)',
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundImage:
                          _photo != null && File(_photo!).existsSync()
                          ? FileImage(File(_photo!))
                          : null,
                      child: _photo == null || !File(_photo!).existsSync()
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    TextButton.icon(
                      onPressed: () async {
                        final file = await openFile(
                          acceptedTypeGroups: [
                            const XTypeGroup(
                              label: 'Images',
                              extensions: ['png', 'jpg', 'jpeg', 'webp'],
                            ),
                          ],
                        );
                        if (file == null) return;
                        try {
                          final saved = await widget.repository.savePhoto(
                            file.path,
                          );
                          if (mounted) setState(() => _photo = saved);
                        } catch (e) {
                          if (mounted)
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Could not save photo: $e'),
                              ),
                            );
                        }
                      },
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: Text(
                        _photo == null
                            ? 'Add photo (optional)'
                            : 'Change photo',
                      ),
                    ),
                    if (_photo != null)
                      IconButton(
                        tooltip: 'Remove photo',
                        onPressed: () => setState(() => _photo = null),
                        icon: const Icon(Icons.close),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: _saving ? null : () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: _saving
                  ? null
                  : () async {
                      if (!_formKey.currentState!.validate()) return;
                      setState(() => _saving = true);
                      try {
                        await widget.repository.saveWorker(
                          id: widget.worker?.id,
                          name: _name.text,
                          jobTitle: _job.text,
                          monthlySalary: double.parse(_salary.text),
                          phone: _phone.text,
                          photoPath: _photo,
                        );
                        if (context.mounted) Navigator.pop(context, true);
                      } catch (e) {
                        if (mounted) {
                          setState(() => _saving = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Could not save worker: $e'),
                            ),
                          );
                        }
                      }
                    },
              child: Text(_saving ? 'Saving…' : 'Save worker'),
            ),
          ],
        ),
      ),
    ],
  );
}
