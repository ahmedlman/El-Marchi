import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

/// Lets the signed-in user change name, phone and password.
/// Pops with the updated user map when saved.
class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> user;

  const EditProfilePage({super.key, required this.user});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();

  bool isSaving = false;
  bool obscure = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(
      text: widget.user['full_name']?.toString() ?? '',
    );
    phoneController = TextEditingController(
      text: widget.user['phone']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final l10n = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();

    final oldName = widget.user['full_name']?.toString() ?? '';
    final oldPhone = widget.user['phone']?.toString() ?? '';
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();

    if (name.length < 2) {
      setState(() => errorMessage = l10n.minTwoChars(l10n.fullName));
      return;
    }

    final changes = <String, dynamic>{};
    if (name != oldName) changes['full_name'] = name;
    if (phone != oldPhone) changes['phone'] = phone;

    if (newPasswordController.text.isNotEmpty) {
      if (newPasswordController.text.length < 8) {
        setState(() => errorMessage = l10n.passwordTooShort);
        return;
      }
      changes['current_password'] = currentPasswordController.text;
      changes['new_password'] = newPasswordController.text;
    }

    if (changes.isEmpty) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      isSaving = true;
      errorMessage = null;
    });

    try {
      final updated = await AuthService.updateMe(changes);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileUpdated)),
      );
      Navigator.pop(context, updated);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.editMyProfile)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: l10n.fullName,
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.phone,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 25),
            Text(
              l10n.changePassword,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.leavePasswordBlank,
              style: TextStyle(color: AppColors.mute, fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: currentPasswordController,
              obscureText: obscure,
              decoration: InputDecoration(
                labelText: l10n.currentPassword,
                prefixIcon: const Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: newPasswordController,
              obscureText: obscure,
              decoration: InputDecoration(
                labelText: l10n.newPassword,
                prefixIcon: const Icon(Icons.lock_reset),
                suffixIcon: IconButton(
                  icon: Icon(
                    obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () => setState(() => obscure = !obscure),
                ),
              ),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: 15),
              Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: isSaving ? null : save,
              child: isSaving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
