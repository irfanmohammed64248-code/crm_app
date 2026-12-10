
import 'package:crm_app/features/leads/widgets/lead_status_badge.dart';
import 'package:material_ui/material_ui.dart';

import '../model/lead_model.dart';

class LeadCard extends StatelessWidget {
  final LeadModel lead;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const LeadCard({
    super.key,
    required this.lead,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          leading: CircleAvatar(
            child: Text(
              lead.name.isNotEmpty
                  ? lead.name[0].toUpperCase()
                  : '?',
            ),
          ),
          title: Text(
            lead.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(lead.phone),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
             LeadStatusBadge(status: lead.status),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(
                  Icons.edit_outlined,
                  color: Colors.blue,
                ),
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
