import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'home_page.dart';
import '../services/auth_service.dart';
import 'edit_profile_page.dart';
import 'role_navigation.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final adminCodeController = TextEditingController();

  // Role chosen on the register form: CLIENT | WHOLESALER | ADMIN
  String selectedRole = 'CLIENT';

  bool isLogin = true;
  bool obscurePassword = true;
  bool isLoading = false;
  bool isCheckingSession = true;

  Map<String, dynamic>? currentUser;
  String? errorMessage;

  static const green = Color(0xFFF5B82E);
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    checkSession();
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    adminCodeController.dispose();
    super.dispose();
  }

  Future<void> checkSession() async {
    try {
      final loggedIn = await AuthService.isLoggedIn();

      if (loggedIn) {
        final user = await AuthService.getMe();

        if (!mounted) return;

        setState(() {
          currentUser = user;
        });
      }
    } catch (_) {
      await AuthService.logout();
    }

    if (!mounted) return;

    setState(() {
      isCheckingSession = false;
    });
  }

  Future<void> submitAuth() async {
    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      if (isLogin) {
        await AuthService.login(
          email: emailController.text.trim(),
          password: passwordController.text,
        );

        final user = await AuthService.getMe();

        if (!mounted) return;

        setState(() {
          currentUser = user;
        });

        final role = user['role']?.toString().toLowerCase();
        if (role == 'wholesaler' || role == 'grossiste') {
          navigateByRole(role!);
        }
      } else {
        await AuthService.register(
          fullName: fullNameController.text.trim(),
          email: emailController.text.trim(),
          phone: phoneController.text.trim().isEmpty
              ? null
              : phoneController.text.trim(),
          password: passwordController.text,
          role: selectedRole,
          adminCode: adminCodeController.text.trim(),
        );

        if (!mounted) return;

        setState(() {
          isLogin = true;
          passwordController.clear();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.accountCreated)),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void navigateByRole(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
      case 'wholesaler':
      case 'grossiste':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MainShell(role: role)),
        );
        break;

      case 'client':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
        break;

      default:
        setState(() {
          errorMessage = l10n.unknownAccountType;
        });
    }
  }

  Future<void> logout() async {
    await AuthService.logout();

    if (!mounted) return;

    setState(() {
      currentUser = null;
      passwordController.clear();
      isLogin = true;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.logoutSuccess)));
  }

  String roleLabel(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return l10n.admin;
      case 'wholesaler':
      case 'grossiste':
        return l10n.wholesaler;
      case 'client':
        return l10n.client;
      default:
        return role;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isCheckingSession) {
      return const Center(child: CircularProgressIndicator(color: green));
    }

    if (currentUser != null) {
      return buildProfile();
    }

    return buildAuthForm();
  }

  Widget buildAuthForm() {
    final strings = l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),

          const Icon(Icons.account_circle, size: 85, color: green),

          const SizedBox(height: 12),

          Text(
            strings.welcomeToApp,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 25),

          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: true,
                label: Text(strings.signIn),
                icon: Icon(Icons.login),
              ),
              ButtonSegment(
                value: false,
                label: Text(strings.signUp),
                icon: Icon(Icons.person_add),
              ),
            ],
            selected: {isLogin},
            onSelectionChanged: (value) {
              setState(() {
                isLogin = value.first;
                errorMessage = null;
              });
            },
          ),

          const SizedBox(height: 25),

          if (!isLogin) ...[
            buildField(
              controller: fullNameController,
              label: strings.fullName,
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 15),

            buildField(
              controller: phoneController,
              label: strings.phone,
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 15),
          ],

          buildField(
            controller: emailController,
            label: strings.email,
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),

          const SizedBox(height: 15),

          TextField(
            controller: passwordController,
            obscureText: obscurePassword,
            decoration: InputDecoration(
              labelText: strings.password,
              prefixIcon: const Icon(Icons.lock_outline),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(
                  obscurePassword ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    obscurePassword = !obscurePassword;
                  });
                },
              ),
            ),
          ),

          if (!isLogin) ...[
            const SizedBox(height: 20),
            Text(
              strings.signUpAs,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 10),
            buildRoleCard(
              'CLIENT',
              strings.client,
              strings.buyFreshProducts,
              Icons.shopping_basket_outlined,
            ),
            buildRoleCard(
              'WHOLESALER',
              strings.wholesaler,
              strings.sellProducts,
              Icons.local_shipping_outlined,
            ),
            buildRoleCard(
              'ADMIN',
              strings.admin,
              strings.managePlatform,
              Icons.admin_panel_settings_outlined,
            ),
            if (selectedRole == 'ADMIN') ...[
              const SizedBox(height: 5),
              TextField(
                controller: adminCodeController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: strings.inviteAdminCode,
                  prefixIcon: Icon(Icons.vpn_key_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ],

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
            onPressed: isLoading ? null : submitAuth,
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: Color(0xFF1F1D18),
              padding: const EdgeInsets.all(16),
            ),
            child: isLoading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: Color(0xFF1F1D18),
                      strokeWidth: 2,
                    ),
                  )
                : Text(isLogin ? strings.signInNow : strings.createAccount),
          ),

          const SizedBox(height: 20),

          Text(
            strings.guestCheckout,
            textAlign: TextAlign.center,
            style: TextStyle(color: green, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget buildRoleCard(
    String value,
    String title,
    String subtitle,
    IconData icon,
  ) {
    final selected = selectedRole == value;

    return GestureDetector(
      onTap: () => setState(() => selectedRole = value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? green.withValues(alpha: 0.18)
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? green : Theme.of(context).colorScheme.outline,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: green),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? green : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> openEditProfile() async {
    final updated = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfilePage(user: currentUser!),
      ),
    );

    if (updated != null && mounted) {
      setState(() => currentUser = updated);
    }
  }

  Future<void> confirmDeleteAccount() async {
    final strings = l10n;
    final passwordCtrl = TextEditingController();
    String? dialogError;
    bool deleting = false;

    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (_, setDialogState) => AlertDialog(
          title: Text(strings.deleteAccountPrompt),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.deleteAccountWarning,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: passwordCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: strings.passwordToConfirm,
                  border: OutlineInputBorder(),
                ),
              ),
              if (dialogError != null) ...[
                const SizedBox(height: 10),
                Text(
                  dialogError!,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: deleting
                  ? null
                  : () => Navigator.pop(dialogContext, false),
              child: Text(strings.cancel),
            ),
            TextButton(
              onPressed: deleting
                  ? null
                  : () async {
                      setDialogState(() {
                        deleting = true;
                        dialogError = null;
                      });

                      try {
                        await AuthService.deleteMe(
                          password: passwordCtrl.text,
                        );
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, true);
                        }
                      } catch (e) {
                        setDialogState(() {
                          deleting = false;
                          dialogError = e.toString().replaceFirst(
                            'Exception: ',
                            '',
                          );
                        });
                      }
                    },
              child: Text(
                strings.delete,
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );

    passwordCtrl.dispose();

    if (deleted == true && mounted) {
      setState(() {
        currentUser = null;
        isLogin = true;
        passwordController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.accountDeleted)),
      );
    }
  }

  Widget buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget buildProfile() {
    final strings = l10n;
    final user = currentUser!;

    final name = user['full_name']?.toString() ?? '';
    final email = user['email']?.toString() ?? '';
    final phone = user['phone']?.toString() ?? '';
    final role = user['role']?.toString() ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 25),

          const CircleAvatar(
            radius: 48,
            backgroundColor: Color(0xFFF6F1E7),
            child: Icon(Icons.person, size: 55, color: green),
          ),

          const SizedBox(height: 15),

          Text(
            name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Chip(
            avatar: const Icon(Icons.verified_user, color: green),
            label: Text(roleLabel(role)),
          ),

          const SizedBox(height: 25),

          buildInfoTile(Icons.email_outlined, strings.email, email),
          buildInfoTile(
            Icons.phone_outlined,
            strings.phone,
            phone.isEmpty ? strings.notProvided : phone,
          ),
          buildInfoTile(Icons.badge_outlined, strings.role, roleLabel(role)),

          const SizedBox(height: 30),

          if (role.toLowerCase() == 'admin')
            ListTile(
              leading: const Icon(Icons.dashboard, color: green),
              title: Text(strings.admin),
              subtitle: Text(strings.adminDashboard),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => navigateByRole(role),
            ),

          if (role.toLowerCase() == 'wholesaler' ||
              role.toLowerCase() == 'grossiste')
            ListTile(
              leading: const Icon(Icons.store, color: green),
              title: Text(strings.wholesalerSpace),
              subtitle: Text(strings.manageProductsOrders),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => navigateByRole(role),
            ),

          const SizedBox(height: 10),

          ListTile(
            leading: const Icon(Icons.edit_outlined, color: green),
            title: Text(strings.editMyProfile),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: openEditProfile,
          ),

          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: Text(
              strings.deleteMyAccount,
              style: TextStyle(color: Colors.red),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: confirmDeleteAccount,
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: logout,
              icon: const Icon(Icons.logout),
              label: Text(strings.signOut),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                padding: const EdgeInsets.all(15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildInfoTile(IconData icon, String title, String value) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: green),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }
}
