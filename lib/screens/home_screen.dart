// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/task_provider.dart';
import '../theme.dart';
import '../widgets/task_card.dart';
import 'task_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().loadTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 70,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My Tasks',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            Consumer<TaskProvider>(
              builder: (_, p, __) => Text(
                '${p.pendingCount} task tersisa',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Consumer<TaskProvider>(
            builder: (_, p, __) => IconButton(
              icon: Icon(
                p.showDone
                    ? Icons.visibility
                    : Icons.visibility_off,
                color: AppTheme.textMuted,
              ),
              tooltip:
                  p.showDone ? 'Sembunyikan selesai' : 'Tampilkan selesai',
              onPressed: p.toggleShowDone,
            ),
          ),
          Consumer<TaskProvider>(
            builder: (_, p, __) => p.doneTasks.isNotEmpty
                ? PopupMenuButton(
                    icon: const Icon(Icons.more_vert),
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'clear',
                        child: Row(
                          children: [
                            Icon(Icons.delete_sweep,
                                color: AppTheme.danger, size: 20),
                            SizedBox(width: 8),
                            Text('Hapus semua selesai'),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (v) {
                      if (v == 'clear') _confirmClearDone(p);
                    },
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          final pendingTasks = provider.pendingTasks;
          final doneTasks = provider.showDone ? provider.doneTasks : [];

          if (provider.tasks.isEmpty) {
            return _EmptyState();
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              // Summary cards
              _SummaryRow(provider: provider),
              const SizedBox(height: 20),

              // Pending tasks
              if (pendingTasks.isNotEmpty) ...[
                _sectionLabel('Belum selesai', pendingTasks.length),
                const SizedBox(height: 10),
                ...pendingTasks.map((task) => TaskCard(
                      task: task,
                      onToggle: () => provider.toggleDone(task),
                      onEdit: () => _openForm(context, task: task),
                      onDelete: () => _confirmDelete(context, provider, task),
                    )),
              ],

              // Done tasks
              if (doneTasks.isNotEmpty) ...[
                const SizedBox(height: 20),
                _sectionLabel('Selesai', doneTasks.length, done: true),
                const SizedBox(height: 10),
                ...doneTasks.map((task) => TaskCard(
                      task: task,
                      onToggle: () => provider.toggleDone(task),
                      onEdit: () => _openForm(context, task: task),
                      onDelete: () =>
                          _confirmDelete(context, provider, task),
                    )),
              ],

              if (pendingTasks.isEmpty && !provider.showDone)
                _AllDoneState(),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Task Baru',
            style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _sectionLabel(String label, int count, {bool done = false}) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: done ? AppTheme.textMuted : AppTheme.textDark,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: done ? AppTheme.textMuted.withOpacity(0.15) : AppTheme.primaryLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: done ? AppTheme.textMuted : AppTheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  void _openForm(BuildContext context, {task}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<TaskProvider>(),
          child: TaskFormScreen(task: task),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(context, provider, task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Task?'),
        content: Text('Yakin ingin menghapus "${task.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child:
                const Text('Hapus', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
    if (confirm == true) provider.deleteTask(task);
  }

  Future<void> _confirmClearDone(TaskProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Semua Selesai?'),
        content: const Text('Semua task yang sudah selesai akan dihapus.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child:
                const Text('Hapus', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
    if (confirm == true) provider.deleteDoneTasks();
  }
}

class _SummaryRow extends StatelessWidget {
  final TaskProvider provider;
  const _SummaryRow({required this.provider});

  @override
  Widget build(BuildContext context) {
    final total = provider.tasks.length;
    final done = provider.doneTasks.length;
    final progress = total == 0 ? 0.0 : done / total;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF9C63FF)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Progress Hari Ini',
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
              Text(
                '$done/$total',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            progress >= 1.0
                ? '🎉 Semua task selesai!'
                : '${(progress * 100).toInt()}% selesai',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_outline,
                size: 52, color: AppTheme.primary),
          ),
          const SizedBox(height: 20),
          const Text(
            'Belum ada task',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tekan tombol + untuk menambah task baru',
            style: TextStyle(color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}

class _AllDoneState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.celebration, size: 48, color: AppTheme.success),
            const SizedBox(height: 12),
            const Text('Semua task selesai! 🎉',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.success)),
          ],
        ),
      ),
    );
  }
}
