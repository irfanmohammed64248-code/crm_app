
import 'package:material_ui/material_ui.dart';

class TaskPriorityDropdown extends StatelessWidget {
  final String selectedPriority;
  final ValueChanged<String> onChanged;

  const TaskPriorityDropdown({
    super.key,
    required this.selectedPriority,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: selectedPriority,
        decoration: const InputDecoration(
          labelText: 'Priority',
          prefixIcon: Icon(Icons.flag_outlined),
          border: OutlineInputBorder(),
        ),
        items: ['Low', 'Medium', 'High'].map((priority) {
          return DropdownMenuItem(
            value: priority,
            child: Text(priority),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            onChanged(value);
          }
        },
      ),
    );
  }
}
