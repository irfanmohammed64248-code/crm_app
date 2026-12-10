
import 'package:material_ui/material_ui.dart';

class DealStageDropdown extends StatelessWidget {
  final String selectedStage;
  final ValueChanged<String?> onChanged;

  const DealStageDropdown({
    super.key,
    required this.selectedStage,
    required this.onChanged,
  });

  static const List<String> stages = [
    'New',
    'Qualification',
    'Proposal',
    'Negotiation',
    'Won',
    'Lost',
  ];

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: selectedStage,
      decoration: const InputDecoration(
        labelText: 'Deal Stage',
        prefixIcon: Icon(Icons.flag_outlined),
        border: OutlineInputBorder(),
      ),
      items: stages.map((stage) {
        return DropdownMenuItem<String>(
          value: stage,
          child: Text(stage),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}
