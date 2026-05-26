import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/habit_model.dart';
import '../../providers/habit_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/category_chip.dart';

class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key});
  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  
  HabitCategory _category = HabitCategory.health;
  FrequencyType _freqType = FrequencyType.daily;
  final List<int> _selectedDays = [];
  int _timesPerWeek = 3;
  TimeOfDay? _reminderTime;
  
  String _selectedEmoji = AppConstants.habitEmojis.first;
  DateTime _startDate = DateTime.now();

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
      appBar: AppBar(title: const Text('New Habit')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Habit Title',
                  hintText: 'e.g., Read for 30 minutes',
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'e.g., Pages 20-40, morning before coffee',
                ),
              ),
              const SizedBox(height: 24),

              // Emoji Selection
              Text('Select Icon', style: theme.textTheme.titleLarge),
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

              // Start Date Picker
              Text('Start Date', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.date_range_rounded),
                title: Text(Helpers.formatDateFull(_startDate)),
                subtitle: const Text('Habit scheduling begins on this date'),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _startDate,
                    firstDate: DateTime.now().subtract(const Duration(days: 30)),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    setState(() => _startDate = picked);
                  }
                },
              ),
              const SizedBox(height: 24),

              // Category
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

              // Frequency
              Text('Frequency', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              ...FrequencyType.values.map((f) => ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Radio<FrequencyType>(
                  value: f,
                  groupValue: _freqType,
                  onChanged: (v) => setState(() => _freqType = v!),
                ),
                title: Text(f.displayName),
                onTap: () => setState(() => _freqType = f),
              )),

              // Specific days picker
              if (_freqType == FrequencyType.specificDays) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: List.generate(7, (i) {
                    final day = i + 1;
                    final selected = _selectedDays.contains(day);
                    return FilterChip(
                      label: Text(AppConstants.daysOfWeek[i]),
                      selected: selected,
                      onSelected: (v) => setState(() => v ? _selectedDays.add(day) : _selectedDays.remove(day)),
                    );
                  }),
                ),
              ],

              // Times per week
              if (_freqType == FrequencyType.timesPerWeek) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('Times per week: ', style: theme.textTheme.bodyMedium),
                    const SizedBox(width: 8),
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
              ],
              const SizedBox(height: 24),

              // Reminder
              Text('Reminder (Optional)', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.alarm_rounded, color: _reminderTime != null ? AppColors.primary : null),
                title: Text(_reminderTime != null
                    ? '${_reminderTime!.hour.toString().padLeft(2, '0')}:${_reminderTime!.minute.toString().padLeft(2, '0')}'
                    : 'Set reminder time'),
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
              const SizedBox(height: 32),

              // Premium gate
              if (!hp.canAddHabit())
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.premiumGradientStart, AppColors.premiumGradientEnd]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lock_rounded, color: Colors.white),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Free limit reached',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Upgrade to Premium for unlimited habits',
                              style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/premium'),
                        child: const Text(
                          'Upgrade',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              if (hp.canAddHabit())
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _save,
                    child: const Text('Create Habit'),
                  ),
                ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final freq = HabitFrequency(
      type: _freqType,
      specificDays: _freqType == FrequencyType.specificDays ? _selectedDays : null,
      timesPerWeek: _freqType == FrequencyType.timesPerWeek ? _timesPerWeek : null,
    );
    final success = await context.read<HabitProvider>().addHabit(
          title: _titleController.text.trim(),
          description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
          iconEmoji: _selectedEmoji,
          category: _category,
          frequency: freq,
          reminderTime: _reminderTime,
          startDate: _startDate,
        );
    if (success && mounted) Navigator.pop(context);
  }
}
