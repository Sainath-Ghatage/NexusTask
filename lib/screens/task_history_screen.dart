import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';

class TaskHistoryScreen extends StatelessWidget {
  final String uid;
  final String email;
  final String mode; // 'my_space' or 'team_tasks'

  const TaskHistoryScreen(
      {super.key,
      required this.uid,
      required this.email,
      required this.mode});

  Color _statusColor(String s) {
    switch (s) {
      case 'completed':
        return const Color(0xFF135BEC);
      case 'in_progress':
        return const Color(0xFF902E00);
      case 'testing':
        return const Color(0xFF485C9A);
      default:
        return const Color(0xFF434655);
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays >= 1) return '${diff.inDays}d ago';
    if (diff.inHours >= 1) return '${diff.inHours}h ago';
    return '${diff.inMinutes}m ago';
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final stream = mode == 'my_space'
        ? taskProvider.getMySpaceHistory(uid)
        : taskProvider.getTeamHistory(email);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Task History',
          style: GoogleFonts.manrope(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.black),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE8E8E8), height: 1),
        ),
      ),
      body: StreamBuilder<List<TaskModel>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child:
                    CircularProgressIndicator(color: Color(0xFF135BEC)));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.history, size: 56, color: Color(0xFFE4E4E4)),
                  const SizedBox(height: 16),
                  Text(
                    'No history yet.\nCompleted tasks appear here\nafter 24 hours.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(
                        fontSize: 14,
                        color: const Color(0xFF434655),
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            );
          }

          final tasks = snapshot.data!;
          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            itemCount: tasks.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final task = tasks[i];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1B1B1B).withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Completed icon
                    const Icon(Icons.check_circle,
                        color: Color(0xFF135BEC), size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF434655),
                              decoration: TextDecoration.lineThrough,
                              decorationColor: const Color(0xFF434655),
                            ),
                          ),
                          if (task.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(task.description,
                                style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: const Color(0xFF737687)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ],
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              // Completed badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: _statusColor('completed')
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text('COMPLETED',
                                    style: GoogleFonts.inter(
                                        fontSize: 8,
                                        fontWeight: FontWeight.w700,
                                        color: _statusColor('completed'),
                                        letterSpacing: 1.0)),
                              ),
                              const SizedBox(width: 8),
                              // Time
                              if (task.completedAt != null)
                                Text(
                                  _timeAgo(task.completedAt!.toDate()),
                                  style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: const Color(0xFF737687)),
                                ),
                              // From (team tasks)
                              if (mode == 'team_tasks' &&
                                  task.creatorUsername.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Text(
                                  '· from ${task.creatorUsername}',
                                  style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: const Color(0xFF737687)),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Delete from history
                    GestureDetector(
                      onTap: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            title: Text('Delete?',
                                style: GoogleFonts.manrope(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black)),
                            content: Text(
                                'This task will be permanently removed.',
                                style: GoogleFonts.inter(
                                    color: const Color(0xFF434655))),
                            actions: [
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(ctx, false),
                                  child: Text('Cancel',
                                      style: GoogleFonts.inter(
                                          color:
                                              const Color(0xFF434655)))),
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(ctx, true),
                                  child: Text('Delete',
                                      style: GoogleFonts.inter(
                                          color:
                                              const Color(0xFFBA1A1A),
                                          fontWeight: FontWeight.w700))),
                            ],
                          ),
                        );
                        if (confirm == true && task.id != null) {
                          await taskProvider.deleteTask(task.id!);
                        }
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.delete_outline,
                            size: 18, color: Color(0xFFBA1A1A)),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
