
import 'package:material_ui/material_ui.dart';

import '../model/deal_model.dart';

class DealCard extends StatelessWidget {
  final DealModel deal;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const DealCard({
    super.key,
    required this.deal,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  Color _getStageColor() {
    switch (deal.stage) {
      case 'New':
        return Colors.blue;
      case 'Qualification':
        return Colors.orange;
      case 'Proposal':
        return Colors.purple;
      case 'Negotiation':
        return Colors.deepOrange;
      case 'Won':
        return Colors.green;
      case 'Lost':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final stageColor = _getStageColor();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          child: const Icon(Icons.handshake_outlined),
        ),
        title: Text(
          deal.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('₹${deal.value.toStringAsFixed(2)}'),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: stageColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                deal.stage,
                style: TextStyle(
                  color: stageColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              onEdit();
            } else if (value == 'delete') {
              onDelete();
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Text('Edit'),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }
}

