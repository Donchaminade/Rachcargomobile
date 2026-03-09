import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../blocs/admin/admin_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../widgets/custom_widgets.dart';

class CreateUserScreen extends StatefulWidget {
  const CreateUserScreen({Key? key}) : super(key: key);

  @override
  State<CreateUserScreen> createState() => _CreateUserScreenState();
}

class _CreateUserScreenState extends State<CreateUserScreen> {
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _telController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'gestionnaire';

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _telController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_nomController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Veuillez remplir tous les champs obligatoires'), backgroundColor: AppColors.error));
      return;
    }
    context.read<AdminBloc>().add(CreateUserRequested(
      nom: _nomController.text.trim(),
      email: _emailController.text.trim(),
      motDePasse: _passwordController.text,
      role: _selectedRole,
      telephone: _telController.text.isNotEmpty ? _telController.text.trim() : null,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Nouvel Utilisateur', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: BlocConsumer<AdminBloc, AdminState>(
        listener: (context, state) {
          if (state is AdminActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: AppColors.success));
            Navigator.pop(context);
          } else if (state is AdminError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: AppColors.error));
          }
        },
        builder: (context, state) {
          final isLoading = state is AdminLoading;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Role selector
                Text('Rôle à attribuer', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _roleChip('gestionnaire', Icons.manage_accounts_rounded, AppColors.secondary),
                    const SizedBox(width: 12),
                    _roleChip('admin', Icons.admin_panel_settings_rounded, AppColors.error),
                    const SizedBox(width: 12),
                    _roleChip('client', Icons.person_rounded, AppColors.primary),
                  ],
                ),

                const SizedBox(height: 30),
                Text('Informations', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                CustomTextField(controller: _nomController, label: 'Nom Complet *', prefixIcon: Icons.person_outline),
                const SizedBox(height: 12),
                CustomTextField(controller: _emailController, label: 'Email *', prefixIcon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 12),
                CustomTextField(controller: _telController, label: 'Téléphone', prefixIcon: Icons.phone_outlined, keyboardType: TextInputType.phone),
                const SizedBox(height: 12),
                CustomTextField(controller: _passwordController, label: 'Mot de passe *', prefixIcon: Icons.lock_outline, isPassword: true),

                const SizedBox(height: 40),
                PrimaryButton(text: 'CRÉER L\'UTILISATEUR', onPressed: _submit, isLoading: isLoading),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _roleChip(String role, IconData icon, Color color) {
    final isSelected = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRole = role),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.15) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isSelected ? color : Colors.grey.shade200, width: isSelected ? 2 : 1),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? color : Colors.grey, size: 28),
              const SizedBox(height: 6),
              Text(role[0].toUpperCase() + role.substring(1), style: TextStyle(color: isSelected ? color : Colors.grey, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
