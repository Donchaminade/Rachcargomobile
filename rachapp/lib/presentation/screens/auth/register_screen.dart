import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../blocs/auth/auth_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../widgets/custom_widgets.dart';
import '../client/client_home.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _telController = TextEditingController();

  String? _selectedCountry;
  
  // Hardcoded fast list of countries. Can be loaded from API if needed.
  // We put priority countries at top, and others alphabetically
  final List<String> _countries = [
    'France',
    'Togo',
    'Bénin',
    'Sénégal',
    'Côte d\'Ivoire',
    '---',
    'Allemagne',
    'Belgique',
    'Burkina Faso',
    'Cameroun',
    'Canada',
    'Espagne',
    'États-Unis',
    'Gabon',
    'Ghana',
    'Guinée',
    'Italie',
    'Mali',
    'Maroc',
    'Niger',
    'Royaume-Uni',
    'Suisse',
  ];

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _telController.dispose();
    super.dispose();
  }

  void _submitRegister() {
    if (_nomController.text.isEmpty || 
        _emailController.text.isEmpty || 
        _passwordController.text.isEmpty || 
        _selectedCountry == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs obligatoires (*)'), backgroundColor: AppColors.error),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Les mots de passe ne correspondent pas.'), backgroundColor: AppColors.error),
      );
      return;
    }

    if (_passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le mot de passe doit comporter au moins 6 caractères.'), backgroundColor: AppColors.warning),
      );
      return;
    }

    context.read<AuthBloc>().add(
      RegisterRequested(
        _nomController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
        _telController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Créer un compte', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
            );
          } else if (state is AuthAuthenticated) {
            // After registration, auto-login was successful: redirect to ClientHome
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Bienvenue ! Votre compte a été créé.'), backgroundColor: AppColors.success),
            );
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const ClientHome()),
              (route) => false,
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          return Container(
            height: MediaQuery.of(context).size.height,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryDark, AppColors.primary],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(30.0),
              child: Container(
                 padding: const EdgeInsets.all(25),
                 decoration: BoxDecoration(
                   color: Colors.white.withOpacity(0.95),
                   borderRadius: BorderRadius.circular(24),
                   boxShadow: [
                     BoxShadow(
                       color: Colors.black.withOpacity(0.2),
                       blurRadius: 30,
                       offset: const Offset(0, 15),
                     ),
                   ],
                 ),
                 child: Column(
                   children: [
                     Icon(Icons.person_add_rounded, size: 60, color: AppColors.primary),
                     const SizedBox(height: 20),
                     
                     CustomTextField(
                       controller: _nomController,
                       label: 'Nom Complet *',
                       prefixIcon: Icons.person_outline,
                     ),
                     const SizedBox(height: 15),
                     
                     // Country Selector
                     Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: _selectedCountry,
                            hint: Text('Pays de résidence *', style: TextStyle(color: AppColors.textSecondary.withOpacity(0.8))),
                            icon: const Icon(Icons.public, color: AppColors.secondary),
                            items: _countries.map((String c) {
                              return DropdownMenuItem<String>(
                                value: c == '---' ? null : c,
                                enabled: c != '---',
                                child: c == '---' 
                                  ? const Divider(color: Colors.grey)
                                  : Text(c, style: TextStyle(
                                      fontWeight: ['France', 'Togo', 'Bénin', 'Sénégal', 'Côte d\'Ivoire'].contains(c) 
                                        ? FontWeight.bold : FontWeight.w500,
                                      color: ['France', 'Togo', 'Bénin', 'Sénégal', 'Côte d\'Ivoire'].contains(c)
                                        ? AppColors.primary : AppColors.textPrimary
                                  )),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if(val != null) setState(() => _selectedCountry = val);
                            },
                          ),
                        ),
                     ),                     
                     const SizedBox(height: 15),

                     CustomTextField(
                       controller: _telController,
                       label: 'Téléphone',
                       prefixIcon: Icons.phone_outlined,
                       keyboardType: TextInputType.phone,
                     ),
                     const SizedBox(height: 15),
                     CustomTextField(
                       controller: _emailController,
                       label: 'Adresse Email *',
                       prefixIcon: Icons.email_outlined,
                       keyboardType: TextInputType.emailAddress,
                     ),
                     const SizedBox(height: 15),
                     CustomTextField(
                       controller: _passwordController,
                       label: 'Mot de passe *',
                       prefixIcon: Icons.lock_outline,
                       isPassword: true,
                     ),
                     const SizedBox(height: 15),
                     CustomTextField(
                       controller: _confirmPasswordController,
                       label: 'Confirmer Mot de passe *',
                       prefixIcon: Icons.lock_reset,
                       isPassword: true,
                     ),
                     
                     const SizedBox(height: 30),
                     PrimaryButton(
                       text: 'S\'INSCRIRE',
                       onPressed: _submitRegister,
                       isLoading: isLoading,
                     ),
                   ],
                 ),
              ),
            ),
          );
        },
      ),
    );
  }
}
