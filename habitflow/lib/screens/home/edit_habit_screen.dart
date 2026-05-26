import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/habit_model.dart';
import '../../providers/habit_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/category_chip.dart';

class EditHabitScreen extends StatefulWidget {
  final HabitModel habit;
  const EditHabitScreen({super.key, required this.habit});
  @override
  State<EditHabitScreen> createState() => _EditHabitScreenState();
}

class _EditHabitScreenState extends State<EditHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late HabitCategory _category;
  late FrequencyType _freqType;
  late List<int> _selectedDays;
  late int _timesPerWeek;
  TimeOfDay? _reminderTime;
  late String _selectedEmoji;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.habit.title);
    _descController = TextEditingController(text: widget.habit.description ?? '');
    _category = widget.habit.category;
    _freqType = widget.habit.frequency.type;
    _selectedDays = List.from(widget.habit.frequency.specificDays ?? []);
    _timesPerWeek = widget.habit.frequency.timesPerWeek ?? 3;
    _reminderTime = widget.habit.reminderTime;
    _selectedEmoji = widget.habit.iconEmoji ?? widget.habit.category.defaultEmoji;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hp = context.watch<HabitProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Habit'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            onPressed: () => _confirmDelete(hp),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(child: _StatBox(label: 'Current Streak', value: '${hp.getCurrentStreak(widget.habit.id)}', icon: Icons.local_fire_department_rounded, color: AppColors.streakFireHot)),
                const SizedBox(width: 10),
                Expanded(child: _StatBox(label: 'Best Streak', value: '${hp.getLongestStreak(widget.habit.id)}', icon: Icons.emoji_events_rounded, color: AppColors.premiumGold)),
                const SizedBox(width: 10),
                Expanded(child: _StatBox(label: 'Comp. Rate', value: '${hp.getCompletionRate(widget.habit.id).round()}%', icon: Icons.pie_chart_rounded, color: AppColors.success)),
              ]),
              const SizedBox(height: 24),
              
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Habit Title'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Description (Optional)'),
              ),
              const SizedBox(height: 24),

              // Custom Emoji Picker
              Text('Habit Icon', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: AppConstants.habitEmojis.length,
                  itemBuilder: (context, index) {
                    final emoji = AppConstants.habitEmojis[index];
                    final isSelected = emoji == _selectedEmoji;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedEmoji = emoji),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? theme.colorScheme.primary.withValues(alpha: 0.15)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? theme.colorScheme.primary : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(emoji, style: const TextStyle(fontSize: 24)),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              Text('Category', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: HabitCategory.values.map((c) => CategoryChip(
                  category: c,
                  selected: _category == c,
                  onTap: () => setState(() => _category = c),
                )).toList(),
              ),
              const SizedBox(height: 24),

              Text('Frequency', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              ...FrequencyType.values.map((f) => ListTile(
                contentPadding: EdgeInsets.zero, dense: true,
                leading: Radio<FrequencyType>(
                  value: f,
                  groupValue: _freqType,
                  onChanged: (v) => setState(() => _freqType = v!),
                ),
                title: Text(f.displayName),
                onTap: () => setState(() => _freqType = f),
              )),
              if (_freqType == FrequencyType.specificDays)
                Wrap(
                  spacing: 8,
                  children: List.generate(7, (i) {
                    final d = i + 1;
                    return FilterChip(
                      label: Text(AppConstants.daysOfWeek[i]),
                      selected: _selectedDays.contains(d),
                      onSelected: (v) => setState(() => v ? _selectedDays.add(d) : _selectedDays.remove(d)),
                    );
                  }),
                ),
              if (_freqType == FrequencyType.timesPerWeek)
                Row(
                  children: [
                    const Text('Times/week: '),
                    IconButton(
                      onPressed: _timesPerWeek > 1 ? () => setState(() => _timesPerWeek--) : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('$_timesPerWeek', style: theme.textTheme.headlineSmall),
                    IconButton(
                      onPressed: _timesPerWeek < 7 ? () => setState(() => _timesPerWeek++) : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              const SizedBox(height: 24),

              Text('Reminder', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.alarm_rounded, color: _reminderTime != null ? AppColors.primary : null),
                title: Text(_reminderTime != null
                    ? '${_reminderTime!.hour.toString().padLeft(2, '0')}:${_reminderTime!.minute.toString().padLeft(2, '0')}'
                    : 'No reminder'),
                trailing: _reminderTime != null
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _reminderTime = null),
                      )
                    : null,
                onTap: () async {
                  final t = await showTimePicker(
                    context: context,
                    initialTime: _reminderTime ?? const TimeOfDay(hour: 9, minute: 0),
                  );
                  if (t != null) setState(() => _reminderTime = t);
                },
              ),
              const SizedBox(height: 24),

              // Metadata Display (Precise time and timezone information)
              const Divider(),
              const SizedBox(height: 12),
              Text(
                'Creation Info & History',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Created: ${Helpers.formatDateTimeWithTimezone(widget.habit.createdAt)}',
                style: theme.textTheme.bodySmall,
              ),
              if (widget.habit.startDate != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Scheduled Start: ${Helpers.formatDateFull(widget.habit.startDate!)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: const Text('Save Changes'),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(HabitProvider hp) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Habit?'),
        content: Text('Are you sure you want to delete "${widget.habit.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await hp.deleteHabit(widget.habit.id);
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final updated = widget.habit.copyWith(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      iconEmoji: _selectedEmoji,
      category: _category,
      frequency: HabitFrequency(
        type: _freqType,
        specificDays: _freqType == FrequencyType.specificDays ? _selectedDays : null,
        timesPerWeek: _freqType == FrequencyType.timesPerWeek ? _timesPerWeek : null,
      ),
      reminderTime: _reminderTime,
      clearReminder: _reminderTime == null,
      clearDescription: _descController.text.trim().isEmpty,
    );
    await context.read<HabitProvider>().updateHabit(updated);
    if (mounted) Navigator.pop(context);
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatBox({required this.label, required this.value, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        Text(label, style: Theme.of(context).textTheme.labelSmall, textAlign: TextAlign.center),
      ]),
    );
  }
}
