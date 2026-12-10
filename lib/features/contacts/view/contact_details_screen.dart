
import 'package:material_ui/material_ui.dart';

import '../model/contact_model.dart';

class ContactDetailsScreen extends StatelessWidget {
  final ContactModel contact;

  const ContactDetailsScreen({
    super.key,
    required this.contact,
  });

  Widget _buildDetail({
    required IconData icon,
    required String label,
    required String value,
  }) {
    if (value.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    child: Text(
                      contact.name.isNotEmpty
                          ? contact.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    contact.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (contact.jobTitle.isNotEmpty)
                    Text(
                      contact.jobTitle,
                      style: const TextStyle(color: Colors.grey),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'Contact Information',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            _buildDetail(
              icon: Icons.phone_outlined,
              label: 'Phone',
              value: contact.phone,
            ),
            _buildDetail(
              icon: Icons.email_outlined,
              label: 'Email',
              value: contact.email,
            ),
            _buildDetail(
              icon: Icons.business_outlined,
              label: 'Company',
              value: contact.company,
            ),
            _buildDetail(
              icon: Icons.work_outline,
              label: 'Job Title',
              value: contact.jobTitle,
            ),
            _buildDetail(
              icon: Icons.location_on_outlined,
              label: 'Address',
              value: contact.address,
            ),
            _buildDetail(
              icon: Icons.notes_outlined,
              label: 'Notes',
              value: contact.notes,
            ),
          ],
        ),
      ),
    );
  }
}
