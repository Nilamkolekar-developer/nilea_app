import 'package:flutter/material.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/themes/app_textstyles.dart';
import 'package:jewellery_app/utils/app_enums.dart';

/// Roles the admin can give, and what each may do.
const teamRoles = {
  UserRole.manager: 'Orders, products, photos, coupons and reviews',
  UserRole.delivery: 'Only the orders you give to them',
};

/// Adds a person to the team. Returns true if it was saved.
class AddPersonDialog extends StatefulWidget {
  const AddPersonDialog({super.key});

  @override
  State<AddPersonDialog> createState() => _AddPersonDialogState();
}

class _AddPersonDialogState extends State<AddPersonDialog> {
  final _email = TextEditingController();
  UserRole _role = UserRole.delivery;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_saving) return;
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'Write the email of the person');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ApiService.setRole(email, _role.name);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add a person'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'First they create a normal account in the shop. Then write '
                'their email here.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _email,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                onSubmitted: (_) => _add(),
                decoration: InputDecoration(
                  labelText: 'Their email',
                  errorText: _error,
                  errorMaxLines: 3,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              for (final choice in teamRoles.entries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  onTap: () => setState(() => _role = choice.key),
                  selected: _role == choice.key,
                  leading: Icon(
                    _role == choice.key
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  title: Text(choice.key.label),
                  subtitle: Text(choice.value),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _add,
          child: Text(_saving ? 'PLEASE WAIT...' : 'ADD PERSON'),
        ),
      ],
    );
  }
}

/// Returns the new name.
class EditNameDialog extends StatefulWidget {
  const EditNameDialog({super.key, required this.name});

  final String name;

  @override
  State<EditNameDialog> createState() => _EditNameState();
}

class _EditNameState extends State<EditNameDialog> {
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit name'),
      content: SizedBox(
        width: 380,
        child: TextField(
          controller: _name,
          autofocus: true,
          maxLength: 60,
          onSubmitted: (_) => _save(),
          decoration: const InputDecoration(
            labelText: 'Name',
            border: OutlineInputBorder(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('SAVE')),
      ],
    );
  }
}