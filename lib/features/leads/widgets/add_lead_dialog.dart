
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../model/lead_model.dart';
import '../provider/lead_provider.dart';
import '../provider/lead_form_provider.dart';
import 'lead_form_dropdown.dart';
import 'lead_form_fields.dart';

class AddLeadDialog extends ConsumerStatefulWidget {
  final LeadModel? lead;

  const AddLeadDialog({
    super.key,
    this.lead,
  });

  @override
  ConsumerState<AddLeadDialog> createState() => _AddLeadDialogState();
}

class _AddLeadDialogState extends ConsumerState<AddLeadDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _companyController = TextEditingController();
  final _notesController = TextEditingController();

  final List<String> _statuses = [
    'New',
    'Contacted',
    'Qualified',
    'Converted',
    'Lost',
  ];

  final List<String> _sources = [
    'Website',
    'Social Media',
    'Referral',
    'Walk-in',
    'Phone Call',
    'Advertisement',
    'Other',
  ];

  final List<String> _customerTypes = [
    'New Customer',
    'Existing Customer',
    'Returning Customer',
  ];

  @override
  void initState() {
    super.initState();

    final existingLead = widget.lead;

    if (existingLead != null) {
      _nameController.text = existingLead.name;
      _phoneController.text = existingLead.phone;
      _emailController.text = existingLead.email;
      _companyController.text = existingLead.company;
      _notesController.text = existingLead.notes;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref.read(leadFormProvider.notifier).setInitialValues(
            status: existingLead?.status ?? 'New',
            source: existingLead?.source ?? 'Website',
            customerType:
                existingLead?.customerType ?? 'New Customer',
          );
    });
  }

  Future<void> _saveLead() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final existingLead = widget.lead;
    final formState = ref.read(leadFormProvider);

    final lead = LeadModel(
      id: existingLead?.id ?? '',
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      company: _companyController.text.trim(),
      source: formState.source,
      status: formState.status,
      customerType: formState.customerType,
      notes: _notesController.text.trim(),
      createdAt: existingLead?.createdAt ?? DateTime.now(),
    );

    try {
      final actions = ref.read(leadActionsProvider);

      if (existingLead == null) {
        await actions.addLead(lead);
      } else {
        await actions.updateLead(lead);
      }

      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);

      Navigator.pop(context);

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            existingLead == null
                ? 'Lead added successfully!'
                : 'Lead updated successfully!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Operation failed: $e'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _companyController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.lead != null;
    final formState = ref.watch(leadFormProvider);

    return AlertDialog(
      title: Text(
        isEditing ? 'Edit Lead' : 'Add New Lead',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SizedBox(
        width: 450,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Personal Information',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 12),

                LeadFormFields(
                  nameController: _nameController,
                  phoneController: _phoneController,
                  emailController: _emailController,
                  companyController: _companyController,
                ),

                const SizedBox(height: 24),

                const Text(
                  'Lead Information',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 12),

                LeadFormDropdown(
                  label: 'Lead Status',
                  value: formState.status,
                  items: _statuses,
                  icon: Icons.flag_outlined,
                  onChanged: (value) {
                    ref
                        .read(leadFormProvider.notifier)
                        .updateStatus(value);
                  },
                ),

                const SizedBox(height: 12),

                LeadFormDropdown(
                  label: 'Lead Source',
                  value: formState.source,
                  items: _sources,
                  icon: Icons.source_outlined,
                  onChanged: (value) {
                    ref
                        .read(leadFormProvider.notifier)
                        .updateSource(value);
                  },
                ),

                const SizedBox(height: 12),

                LeadFormDropdown(
                  label: 'Customer Type',
                  value: formState.customerType,
                  items: _customerTypes,
                  icon: Icons.groups_outlined,
                  onChanged: (value) {
                    ref
                        .read(leadFormProvider.notifier)
                        .updateCustomerType(value);
                  },
                ),

                const SizedBox(height: 24),

                const Text(
                  'Additional Information',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 12),

                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton.icon(
          onPressed: _saveLead,
          icon: Icon(
            isEditing ? Icons.save_outlined : Icons.add,
          ),
          label: Text(
            isEditing ? 'Update Lead' : 'Save Lead',
          ),
        ),
      ],
    );
  }
}
