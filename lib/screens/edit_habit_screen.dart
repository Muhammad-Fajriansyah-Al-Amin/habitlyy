import 'package:flutter/material.dart';
import '../models/habit.dart';

class EditHabitScreen extends StatefulWidget {
  final Habit habit;

  const EditHabitScreen({
    super.key,
    required this.habit,
  });

  @override
  State<EditHabitScreen> createState() => _EditHabitScreenState();
}

class _EditHabitScreenState extends State<EditHabitScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _targetController;
  late final TextEditingController _descriptionController;

  late String _selectedCategory;
  late IconData _selectedIcon;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.habit.title);
    _targetController = TextEditingController(text: widget.habit.target);
    _descriptionController =
        TextEditingController(text: widget.habit.description);

    _selectedCategory = HabitDataHelper.categories.contains(widget.habit.category)
        ? widget.habit.category
        : HabitDataHelper.categories.first;
    _selectedIcon = widget.habit.icon;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final Habit updatedHabit = Habit(
      id: widget.habit.id,
      title: _titleController.text.trim(),
      category: _selectedCategory,
      target: _targetController.text.trim(),
      description: _descriptionController.text.trim(),
      icon: _selectedIcon,
      weeklyStatus: List<bool>.from(widget.habit.weeklyStatus),
    );

    Navigator.pop(context, updatedHabit);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Habit'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Habit Name
                _buildFieldLabel('Habit Name *'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Read 15 pages of a book',
                    prefixIcon: Icon(
                      Icons.edit_note_rounded,
                      color: Color(0xFF2D7A5E),
                    ),
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Habit name is required and cannot be blank';
                    }
                    if (value.trim().length < 3) {
                      return 'Habit name must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // 2. Select Icon
                _buildFieldLabel('Select Icon'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: HabitDataHelper.availableIcons.map((IconData icon) {
                    final bool isSelected = _selectedIcon == icon;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedIcon = icon;
                        });
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF2D7A5E)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF2D7A5E)
                                : const Color(0xFFE6ECE9),
                            width: isSelected ? 2 : 1.2,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF2D7A5E)
                                        .withValues(alpha: 0.25),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Icon(
                          icon,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF64748B),
                          size: 24,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // 3. Category Dropdown
                _buildFieldLabel('Category *'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(
                      Icons.category_rounded,
                      color: Color(0xFF2D7A5E),
                    ),
                  ),
                  items: HabitDataHelper.categories.map((String category) {
                    final Color color =
                        HabitDataHelper.getCategoryColor(category);
                    return DropdownMenuItem<String>(
                      value: category,
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            category,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedCategory = newValue;
                      });
                    }
                  },
                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a habit category';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // 4. Daily Target
                _buildFieldLabel('Daily Target *'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _targetController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'e.g. 30 Mins / day or 8 Glasses',
                    prefixIcon: Icon(
                      Icons.flag_rounded,
                      color: Color(0xFF2D7A5E),
                    ),
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Daily target is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // 5. Description (Optional)
                _buildFieldLabel('Description (Optional)'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Add motivation or notes for this habit...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 28),

                // 6. Save Changes Button
                FilledButton.icon(
                  onPressed: _saveChanges,
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Save Changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Color(0xFF111827),
      ),
    );
  }
}