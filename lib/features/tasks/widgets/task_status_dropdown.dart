
import 'package:material_ui/material_ui.dart';

class TaskStatusDropdown extends StatelessWidget {
  final String selectedStatus;
  final ValueChanged<String> onChanged;

  const TaskStatusDropdown({
    super.key,
    required this.selectedStatus,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: selectedStatus,
        decoration: const InputDecoration(
          labelText: 'Task Status',
          prefixIcon: Icon(Icons.task_alt_outlined),
          border: OutlineInputBorder(),
        ),
        items: [
          'Pending',
          'In Progress',
          'Completed',
        ].map((status) {
          return DropdownMenuItem(
            value: status,
            child: Text(status),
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
