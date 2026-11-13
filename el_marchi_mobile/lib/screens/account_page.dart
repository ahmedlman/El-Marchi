import 'package:flutter/material.dart';

import 'home_page.dart';
import '../services/auth_service.dart';
import 'wholesaler_dashboard_page.dart';

import 'admin_dashboard_page.dart';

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

  bool isLogin = true;
  bool obscurePassword = true;
  bool isLoading = false;
  bool isCheckingSession = true;

  Map<String, dynamic>? currentUser;
  String? errorMessage;

  static const green = Color(0xFFE89F1F);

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
      } else {
        await AuthService.register(
          fullName: fullNameController.text.trim(),
          email: emailController.text.trim(),
          phone: phoneController.text.trim().isEmpty
              ? null
              : phoneController.text.trim(),
          password: passwordController.text,
        );

        if (!mounted) return;

        setState(() {
          isLogin = true;
          passwordController.clear();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Compte créé avec succès. Connectez-vous maintenant.',
            ),
          ),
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
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboardPage()),
          (route) => false,
        );
        break;

      case 'wholesaler':
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const WholesalerDashboardPage()),
          (route) => false,
        );
        break;

      case 'client':
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
          (route) => false,
        );
        break;

      default:
        setState(() {
          errorMessage = 'Type de compte inconnu';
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

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Déconnexion réussie')));
  }

  String roleLabel(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'Administrateur';
      case 'wholesaler':
        return 'Grossiste';
      case 'client':
        return 'Client';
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),

          const Icon(Icons.account_circle, size: 85, color: green),

          const SizedBox(height: 12),

          const Text(
            'Bienvenue sur El Marchi',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 25),

          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: true,
                label: Text('Connexion'),
                icon: Icon(Icons.login),
              ),
              ButtonSegment(
                value: false,
                label: Text('Inscription'),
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
              label: 'Nom complet',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 15),

            buildField(
              controller: phoneController,
              label: 'Téléphone',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 15),
          ],

          buildField(
            controller: emailController,
            label: 'Email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),

          const SizedBox(height: 15),

          TextField(
            controller: passwordController,
            obscureText: obscurePassword,
            decoration: InputDecoration(
              labelText: 'Mot de passe',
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
              foregroundColor: Color(0xFF1B1608),
              padding: const EdgeInsets.all(16),
            ),
            child: isLoading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: Color(0xFF1B1608),
                      strokeWidth: 2,
                    ),
                  )
                : Text(isLogin ? 'Se connecter' : 'Créer mon compte'),
          ),

          const SizedBox(height: 20),

          const Text(
            'Admin et grossistes : connectez-vous avec vos comptes existants.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 10),

          const Text(
            'Vous pouvez également commander sans créer de compte.',
            textAlign: TextAlign.center,
            style: TextStyle(color: green, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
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
            backgroundColor: Color(0xFF2B4235),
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

          buildInfoTile(Icons.email_outlined, 'Email', email),
          buildInfoTile(
            Icons.phone_outlined,
            'Téléphone',
            phone.isEmpty ? 'Non renseigné' : phone,
          ),
          buildInfoTile(Icons.badge_outlined, 'Rôle', roleLabel(role)),

          const SizedBox(height: 30),

          if (role.toLowerCase() == 'admin')
            ListTile(
              leading: const Icon(Icons.dashboard, color: green),
              title: const Text('Administration'),
              subtitle: const Text('Dashboard administrateur'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminDashboardPage()),
                );
              },
            ),

          if (role.toLowerCase() == 'wholesaler')
            ListTile(
              leading: const Icon(Icons.store, color: green),
              title: const Text('Espace Grossiste'),
              subtitle: const Text('Gestion des produits et commandes'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WholesalerDashboardPage(),
                  ),
                );
              },
            ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: logout,
              icon: const Icon(Icons.logout),
              label: const Text('Se déconnecter'),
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
