import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../providers/user_provider.dart';
import 'create_task_screen.dart';
import 'profile_screen.dart';
import 'task_history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _onNavTap(int index) {
    if (index == 2) {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const CreateTaskScreen()));
      return;
    }
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final String uid = userProvider.currentUserProfile?.uid ?? '';
    final String email = userProvider.currentUserProfile?.email ?? '';
    final String username =
        userProvider.currentUserProfile?.username ?? 'Architect';
    final String currentTabTitle =
        _selectedIndex == 0 ? 'My Space' : 'Team Tasks';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              currentTabTitle,
              style: GoogleFonts.manrope(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                  letterSpacing: -0.3),
            ),
            Text(
              '${_greeting()}, $username.',
              style: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF135BEC),
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          // History button
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TaskHistoryScreen(
                  uid: uid,
                  email: email,
                  mode: _selectedIndex == 0 ? 'my_space' : 'team_tasks',
                ),
              ),
            ),
            icon: const Icon(Icons.history, color: Color(0xFF434655)),
            tooltip: 'View History',
          ),
          // Avatar → Profile
          GestureDetector(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ProfileScreen())),
            child: Container(
              margin: const EdgeInsets.only(right: 14),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: const Color(0xFF135BEC),
                  borderRadius: BorderRadius.circular(6)),
              child: Center(
                child: Text(
                  username.isNotEmpty ? username[0].toUpperCase() : 'A',
                  style: GoogleFonts.manrope(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16),
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE8E8E8), height: 1),
        ),
      ),
      body: uid.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF135BEC)))
          : _selectedIndex == 0
              ? _TaskStreamWidget(
                  streamType: 'my_space', uid: uid, email: email)
              : _TaskStreamWidget(
                  streamType: 'team_tasks', uid: uid, email: email),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE8E8E8), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onNavTap,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF135BEC),
          unselectedItemColor: const Color(0xFF434655),
          selectedLabelStyle:
              GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600),
          unselectedLabelStyle: GoogleFonts.inter(fontSize: 11),
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'My Space'),
            BottomNavigationBarItem(
                icon: Icon(Icons.group_outlined),
                activeIcon: Icon(Icons.group),
                label: 'Team Tasks'),
            BottomNavigationBarItem(
                icon: Icon(Icons.add_circle_outline),
                activeIcon: Icon(Icons.add_circle),
                label: 'New Task'),
          ],
        ),
      ),
    );
  }
}

// ─── Task Stream Widget ────────────────────────────────────────────────────────

class _TaskStreamWidget extends StatelessWidget {
  final String streamType;
  final String uid;
  final String email;

  const _TaskStreamWidget(
      {required this.streamType, required this.uid, required this.email});

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final stream = streamType == 'my_space'
        ? taskProvider.getMySpaceTasks(uid)
        : taskProvider.getTeamTasks(email);

    return StreamBuilder<List<TaskModel>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Color(0xFF135BEC)));
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline,
                      color: Color(0xFFBA1A1A), size: 40),
                  const SizedBox(height: 12),
                  Text('Error loading tasks',
                      style: GoogleFonts.manrope(
                          fontWeight: FontWeight.w700, color: Colors.black)),
                  const SizedBox(height: 4),
                  Text('${snapshot.error}',
                      style: GoogleFonts.inter(
                          fontSize: 11, color: const Color(0xFF434655)),
                      textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  streamType == 'my_space'
                      ? Icons.check_box_outline_blank
                      : Icons.group_outlined,
                  size: 56,
                  color: const Color(0xFFE4E4E4),
                ),
                const SizedBox(height: 16),
                Text(
                  streamType == 'my_space'
                      ? 'No tasks yet.\nTap + to create one.'
                      : 'No team tasks assigned to you.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(
                      fontSize: 15,
                      color: const Color(0xFF434655),
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          itemCount: snapshot.data!.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final task = snapshot.data![index];
            return streamType == 'my_space'
                ? _MySpaceCard(task: task)
                : _TeamTaskCard(task: task);
          },
        );
      },
    );
  }
}

// ─── Shared helpers ────────────────────────────────────────────────────────────

const _kStatuses = [
  {'value': 'todo', 'label': 'To Do'},
  {'value': 'in_progress', 'label': 'In Progress'},
  {'value': 'testing', 'label': 'Testing'},
  {'value': 'completed', 'label': 'Completed'},
];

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

String _formatDeadline(DateTime dt) {
  final diff = dt.difference(DateTime.now());
  if (diff.inDays == 0 && !diff.isNegative) return 'TODAY';
  if (diff.inDays == 1) return 'TOMORROW';
  if (diff.isNegative) return 'OVERDUE';
  return '${dt.day}/${dt.month}/${dt.year}';
}

// ─── Delete confirmation ───────────────────────────────────────────────────────

Future<void> _confirmDelete(
    BuildContext context, TaskModel task, TaskProvider tp) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      title: Text('Delete task?',
          style: GoogleFonts.manrope(
              fontWeight: FontWeight.w800, color: Colors.black)),
      content: Text('"${task.title}" will be permanently deleted.',
          style: GoogleFonts.inter(color: const Color(0xFF434655))),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text('Cancel',
              style: GoogleFonts.inter(
                  color: const Color(0xFF434655), fontWeight: FontWeight.w600)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text('Delete',
              style: GoogleFonts.inter(
                  color: const Color(0xFFBA1A1A),
                  fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
  if (confirm == true && task.id != null) {
    await tp.deleteTask(task.id!);
  }
}

// ─── My Space Task Card ────────────────────────────────────────────────────────

class _MySpaceCard extends StatelessWidget {
  final TaskModel task;
  const _MySpaceCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final isCompleted = task.status == 'completed';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B1B1B).withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row + status + delete
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isCompleted
                            ? const Color(0xFF434655)
                            : Colors.black,
                        decoration:
                            isCompleted ? TextDecoration.lineThrough : null,
                        decorationColor: const Color(0xFF434655),
                      ),
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(task.description,
                          style: GoogleFonts.inter(
                              fontSize: 13,
                              color: const Color(0xFF434655),
                              height: 1.4),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Status chip
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _statusColor(task.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  task.status.toUpperCase().replaceAll('_', ' '),
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: _statusColor(task.status),
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // Delete button
              GestureDetector(
                onTap: () => _confirmDelete(context, task, taskProvider),
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(Icons.delete_outline,
                      size: 18, color: Color(0xFFBA1A1A)),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Deadline row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 11, color: Colors.black),
                const SizedBox(width: 4),
                Text(
                  _formatDeadline(task.deadline.toDate()),
                  style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.black),
                ),
              ]),
              if (task.assigneeEmail.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8E8E8),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    task.assigneeEmail.split('@')[0].toUpperCase(),
                    style: GoogleFonts.inter(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                        letterSpacing: 1.0),
                  ),
                ),
            ],
          ),

          // Status chips — always shown (even after completed)
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _kStatuses.map((s) {
                final isSelected = task.status == s['value'];
                return GestureDetector(
                  onTap: () =>
                      taskProvider.updateTaskStatus(task.id!, s['value']!),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? _statusColor(s['value']!)
                          : const Color(0xFFE8E8E8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      s['label']!,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF434655),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Team Task Card ────────────────────────────────────────────────────────────

class _TeamTaskCard extends StatelessWidget {
  final TaskModel task;
  const _TeamTaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final isPending = task.isPendingAcceptance;
    final isRejected = task.isRejected;
    final isAccepted = task.acceptanceStatus == 'accepted';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: isPending
            ? Border.all(
                color: const Color(0xFF135BEC).withValues(alpha: 0.3))
            : isRejected
                ? Border.all(
                    color: const Color(0xFFBA1A1A).withValues(alpha: 0.3))
                : null,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B1B1B).withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + badge + delete
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isRejected
                            ? const Color(0xFF434655)
                            : Colors.black,
                        decoration: isRejected
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: const Color(0xFF434655),
                      ),
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(task.description,
                          style: GoogleFonts.inter(
                              fontSize: 13,
                              color: const Color(0xFF434655),
                              height: 1.4),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Acceptance / status badge
              if (isPending)
                _Badge(label: 'PENDING', color: const Color(0xFF135BEC))
              else if (isRejected)
                _Badge(label: 'REJECTED', color: const Color(0xFFBA1A1A))
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color:
                        _statusColor(task.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    task.status.toUpperCase().replaceAll('_', ' '),
                    style: GoogleFonts.inter(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: _statusColor(task.status),
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              // Delete button
              GestureDetector(
                onTap: () => _confirmDelete(context, task, taskProvider),
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(Icons.delete_outline,
                      size: 18, color: Color(0xFFBA1A1A)),
                ),
              ),
            ],
          ),

          // Creator username + deadline
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.person_outline,
                  size: 12, color: Color(0xFF434655)),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'From: ${task.creatorUsername.isNotEmpty ? task.creatorUsername : task.creatorID}',
                  style: GoogleFonts.inter(
                      fontSize: 11, color: const Color(0xFF434655)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.calendar_today_outlined,
                  size: 11, color: Colors.black),
              const SizedBox(width: 4),
              Text(
                _formatDeadline(task.deadline.toDate()),
                style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.black),
              ),
            ],
          ),

          // Accept / Reject buttons (pending only)
          if (isPending) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    label: '✓  Accept',
                    color: const Color(0xFF135BEC),
                    onTap: () => taskProvider.acceptTask(task.id!),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionButton(
                    label: '✕  Reject',
                    color: const Color(0xFFBA1A1A),
                    onTap: () => taskProvider.rejectTask(task.id!),
                    outlined: true,
                  ),
                ),
              ],
            ),
          ],

          // Status chips — shown for accepted tasks (always, even after completed)
          if (isAccepted) ...[
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _kStatuses.map((s) {
                  final isSelected = task.status == s['value'];
                  return GestureDetector(
                    onTap: () => taskProvider.updateTaskStatus(
                        task.id!, s['value']!),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? _statusColor(s['value']!)
                            : const Color(0xFFE8E8E8),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        s['label']!,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF434655),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Reusable Widgets ─────────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 1.2),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool outlined;

  const _ActionButton(
      {required this.label,
      required this.color,
      required this.onTap,
      this.outlined = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : color,
          border: Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: outlined ? color : Colors.white),
          ),
        ),
      ),
    );
  }
}
