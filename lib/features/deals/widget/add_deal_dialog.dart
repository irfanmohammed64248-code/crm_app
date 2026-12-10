
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../model/deal_model.dart';
import '../provider/deal_provider.dart';
import '../provider/deal_form_provider.dart';

import 'deal_form_fields.dart';
import 'deal_contact_dropdown.dart';
import 'deal_stage_dropdown.dart';
import 'deal_date_picker.dart';

class AddDealDialog extends ConsumerStatefulWidget {
  final DealModel? deal;

  const AddDealDialog({
    super.key,
    this.deal,
  });

  @override
  ConsumerState<AddDealDialog> createState() => _AddDealDialogState();
}

class _AddDealDialogState extends ConsumerState<AddDealDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _valueController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();

    final existingDeal = widget.deal;

    _titleController = TextEditingController(
      text: existingDeal?.title ?? '',
    );

    _valueController = TextEditingController(
      text: existingDeal?.value.toString() ?? '',
    );

    _descriptionController = TextEditingController(
      text: existingDeal?.description ?? '',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref.read(dealFormProvider.notifier).setInitialValues(
        contactId: existingDeal?.contactId,
        stage: existingDeal?.stage ?? 'New',
        expectedCloseDate: existingDeal?.expectedCloseDate,
      );
    });
  }


Future<void> _saveDeal() async {
  if (!_formKey.currentState!.validate()) return;

  final formState = ref.read(dealFormProvider);

  if (formState.contactId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please select a contact')),
    );
    return;
  }

  if (formState.expectedCloseDate == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please select expected closing date'),
      ),
    );
    return;
  }

  final messenger = ScaffoldMessenger.of(context);

  ref.read(dealFormProvider.notifier).updateSaving(true);

  try {
    final now = DateTime.now();

    final deal = DealModel(
      id: widget.deal?.id ?? '',
      title: _titleController.text.trim(),
      contactId: formState.contactId!,
      value: double.parse(_valueController.text.trim()),
      stage: formState.stage,
      expectedCloseDate: formState.expectedCloseDate!,
      description: _descriptionController.text.trim(),
      createdAt: widget.deal?.createdAt ?? now,
    );

    final actions = ref.read(dealActionsProvider);

    if (widget.deal == null) {
      await actions.addDeal(deal);
    } else {
      await actions.updateDeal(deal);
    }

    if (!mounted) return;

    ref.read(dealFormProvider.notifier).reset();
    Navigator.pop(context);

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          widget.deal == null
              ? 'Deal added successfully'
              : 'Deal updated successfully',
        ),
      ),
    );
  } catch (e) {
    if (!mounted) return;

    messenger.showSnackBar(
      SnackBar(content: Text('Failed to save deal: $e')),
    );
  } finally {
    if (mounted) {
      ref.read(dealFormProvider.notifier).updateSaving(false);
    }
  }
}


  void _cancel() {
    ref.read(dealFormProvider.notifier).reset();
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _valueController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(dealFormProvider);

    return AlertDialog(
      title: Text(
        widget.deal == null ? 'Add Deal' : 'Edit Deal',
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DealFormTextField(
                  controller: _titleController,
                  label: 'Deal Title',
                  icon: Icons.handshake_outlined,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter deal title';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                DealContactDropdown(
                  selectedContactId: formState.contactId,
                  onChanged: (value) {
                    ref
                        .read(dealFormProvider.notifier)
                        .updateContact(value);
                  },
                ),

                const SizedBox(height: 16),

                DealFormTextField(
                  controller: _valueController,
                  label: 'Deal Value (₹)',
                  icon: Icons.currency_rupee,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter deal value';
                    }

                    final amount = double.tryParse(value.trim());

                    if (amount == null || amount <= 0) {
                      return 'Enter a valid amount';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                DealStageDropdown(
                  selectedStage: formState.stage,
                  onChanged: (value) {
                    if (value != null) {
                      ref
                          .read(dealFormProvider.notifier)
                          .updateStage(value);
                    }
                  },
                ),

                const SizedBox(height: 16),

                DealDatePicker(
                  selectedDate: formState.expectedCloseDate,
                  onDateSelected: (date) {
                    ref
                        .read(dealFormProvider.notifier)
                        .updateExpectedCloseDate(date);
                  },
                ),

                const SizedBox(height: 16),

                DealFormTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  icon: Icons.notes_outlined,
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: formState.isSaving ? null : _cancel,
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: formState.isSaving ? null : _saveDeal,
          child: formState.isSaving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : Text(widget.deal == null ? 'Save' : 'Update'),
        ),
      ],
    );
  }
}
