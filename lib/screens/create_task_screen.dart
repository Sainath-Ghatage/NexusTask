import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../providers/user_provider.dart';

class CreateTaskScreen extends StatefulWidget {
  const CreateTaskScreen({super.key});

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _assigneeEmailController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String _priority = 'Medium';

  static const _priorities = ['Low', 'Medium', 'High'];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _assigneeEmailController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF135BEC),
              onPrimary: Colors.white,
              onSurface: Colors.black,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF135BEC),
              onPrimary: Colors.white,
              onSurface: Colors.black,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (time != null) setState(() => _selectedTime = time);
  }

  DateTime? get _deadline {
    if (_selectedDate == null) return null;
    final time = _selectedTime ?? const TimeOfDay(hour: 23, minute: 59);
    return DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      time.hour,
      time.minute,
    );
  }

  String get _deadlineDisplay {
    if (_selectedDate == null) return 'No deadline set';
    final d = _selectedDate!;
    final dateStr = '${d.day}/${d.month}/${d.year}';
    if (_selectedTime != null) {
      final h = _selectedTime!.hour.toString().padLeft(2, '0');
      final m = _selectedTime!.minute.toString().padLeft(2, '0');
      return '$dateStr at $h:$m';
    }
    return dateStr;
  }

  void _saveTask() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task title is required.'),
          backgroundColor: Color(0xFF135BEC),
        ),
      );
      return;
    }
    if (_deadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please pick a deadline date.'),
          backgroundColor: Color(0xFF135BEC),
        ),
      );
      return;
    }

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final String creatorID = userProvider.currentUserProfile?.uid ?? '';
    final String creatorUsername =
        userProvider.currentUserProfile?.username ?? '';
    if (creatorID.isEmpty) return;

    try {
      await Provider.of<TaskProvider>(context, listen: false).createTask(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        deadline: _deadline!,
        creatorID: creatorID,
        creatorUsername: creatorUsername,
        assigneeEmail: _assigneeEmailController.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: const Color(0xFFBA1A1A),
        ),
      );
    }
  }

  InputDecoration _inputDecoration(String label,
      {IconData? icon, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle:
          GoogleFonts.inter(color: const Color(0xFF737687), fontSize: 13),
      labelStyle: GoogleFonts.inter(
        color: const Color(0xFF434655),
        fontWeight: FontWeight.w500,
        fontSize: 14,
      ),
      filled: true,
      fillColor: const Color(0xFFE8E8E8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      prefixIcon:
          icon != null ? Icon(icon, color: const Color(0xFF434655), size: 20) : null,
      enabledBorder: OutlineInputBorder(
        borderSide:
            BorderSide(color: const Color(0xFFC3C5D8).withValues(alpha: 0.15), width: 1),
        borderRadius: BorderRadius.circular(6),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFF135BEC), width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  Color _priorityColor(String p) {
    switch (p) {
      case 'High':
        return const Color(0xFF902E00);
      case 'Low':
        return const Color(0xFF135BEC);
      default:
        return const Color(0xFF434655);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<TaskProvider>(context).isLoading;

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
          'New Task',
          style: GoogleFonts.manrope(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE8E8E8), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),

            // REQUIRED label
            _SectionLabel(label: 'TASK TITLE', required: true),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: _inputDecoration(
                'Task Title',
                icon: Icons.title,
                hint: 'e.g. Quarterly Audit Report',
              ),
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 20),

            // OPTIONAL description
            _SectionLabel(label: 'DESCRIPTION', required: false),
            const SizedBox(height: 8),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: _inputDecoration(
                'Description (optional)',
                icon: Icons.notes,
                hint: 'Add more details...',
              ),
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 20),

            // Priority
            _SectionLabel(label: 'PRIORITY', required: false),
            const SizedBox(height: 8),
            Row(
              children: _priorities.map((p) {
                final isSelected = _priority == p;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _priority = p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: EdgeInsets.only(
                          right: p != _priorities.last ? 8 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? _priorityColor(p)
                            : const Color(0xFFE8E8E8),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Text(
                          p,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF434655),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Assignee
            _SectionLabel(label: 'ASSIGNEE', required: false),
            const SizedBox(height: 8),
            TextField(
              controller: _assigneeEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: _inputDecoration(
                'Assignee Email (optional)',
                icon: Icons.person_add_outlined,
                hint: 'teammate@nexus.inc',
              ),
            ),

            const SizedBox(height: 20),

            // Deadline — Date + Time
            _SectionLabel(label: 'DEADLINE', required: true),
            const SizedBox(height: 8),
            Row(
              children: [
                // Date picker
                Expanded(
                  flex: 3,
                  child: GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8E8E8),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color:
                              const Color(0xFFC3C5D8).withValues(alpha: 0.15),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined,
                              color: Color(0xFF434655), size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _selectedDate == null
                                  ? 'Pick Date'
                                  : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: _selectedDate == null
                                    ? FontWeight.w400
                                    : FontWeight.w600,
                                color: _selectedDate == null
                                    ? const Color(0xFF737687)
                                    : Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Time picker
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: _pickTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8E8E8),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color:
                              const Color(0xFFC3C5D8).withValues(alpha: 0.15),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time,
                              color: Color(0xFF434655), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            _selectedTime == null
                                ? 'Time'
                                : '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: _selectedTime == null
                                  ? FontWeight.w400
                                  : FontWeight.w600,
                              color: _selectedTime == null
                                  ? const Color(0xFF737687)
                                  : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Show selected deadline summary
            if (_selectedDate != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.alarm, size: 13, color: Color(0xFF135BEC)),
                  const SizedBox(width: 6),
                  Text(
                    'Deadline: $_deadlineDisplay',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF135BEC),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 32),

            // Save button
            isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF135BEC)))
                : _GradientButton(
                    label: 'Save Task',
                    onPressed: _saveTask,
                  ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ─── Section Label ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  final bool required;

  const _SectionLabel({required this.label, required this.required});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF434655),
            letterSpacing: 1.5,
          ),
        ),
        if (required) ...[
          const SizedBox(width: 4),
          const Text('*',
              style: TextStyle(
                  color: Color(0xFF135BEC),
                  fontSize: 12,
                  fontWeight: FontWeight.w700)),
        ],
      ],
    );
  }
}

// ─── Gradient Button ───────────────────────────────────────────────────────────

class _GradientButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;

  const _GradientButton({required this.label, required this.onPressed});

  @override
  State<_GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<_GradientButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 56,
        transform: _hovered
            ? Matrix4.translationValues(0.0, -3.0, 0.0)
            : Matrix4.identity(),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _hovered
                ? [const Color(0xFF0045BD), const Color(0xFF0038A0)]
                : [const Color(0xFF135BEC), const Color(0xFF0045BD)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF135BEC)
                  .withValues(alpha: _hovered ? 0.3 : 0.15),
              blurRadius: _hovered ? 24 : 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(6),
            child: Center(
              child: Text(
                widget.label,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
