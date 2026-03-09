import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../blocs/admin/admin_bloc.dart';
import '../../../blocs/auth/auth_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../auth/login_screen.dart';
import 'colis_list_screen.dart';
import 'create_colis_screen.dart';
import 'bulk_update_screen.dart';
import 'create_user_screen.dart';
import 'gestionnaire_list_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    context.read<AdminBloc>().add(LoadDashboardStats());
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Déconnexion', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthBloc>().add(LogoutRequested());
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => LoginScreen()), (route) => false,
              );
            },
            child: const Text('Déconnexion', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final String userNom = authState is AuthAuthenticated ? authState.user.nom : '';
    final String userRole = authState is AuthAuthenticated ? authState.user.role : 'gestionnaire';
    final bool isAdmin = userRole == 'admin';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<AdminBloc, AdminState>(
        listener: (context, state) {
          if (state is AdminError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: AppColors.error));
          } else if (state is AdminActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: AppColors.success));
          }
        },
        builder: (context, state) {
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async => context.read<AdminBloc>().add(LoadDashboardStats()),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  // ── Header Premium ──
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF050E2B), Color(0xFF0D1B4B), Color(0xFF1a3a8f)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        stops: [0.0, 0.5, 1.0],
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 56, 24, 30),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Branding + Boutons
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(children: [
                                    SvgPicture.asset('assets/images/logo.svg', width: 36, height: 36),
                                    const SizedBox(width: 10),
                                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text('RACHCARGO', style: GoogleFonts.outfit(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                                      Text("L'Excellence Logistique", style: GoogleFonts.inter(color: const Color(0xFF26d0ce), fontSize: 9, letterSpacing: 0.5)),
                                    ]),
                                  ]),
                                  Row(children: [
                                    _headerIconBtn(Icons.refresh_rounded, () => context.read<AdminBloc>().add(LoadDashboardStats())),
                                    const SizedBox(width: 6),
                                    _headerIconBtn(Icons.logout_rounded, _logout),
                                  ]),
                                ],
                              ),
                              const SizedBox(height: 28),

                              // Salut + Avatar
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text('Bonjour 👋', style: GoogleFonts.inter(color: Colors.white.withOpacity(0.6), fontSize: 14)),
                                    const SizedBox(height: 2),
                                    Text(userNom, style: GoogleFonts.outfit(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, height: 1.1), overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: isAdmin
                                              ? [Colors.red.withOpacity(0.3), Colors.redAccent.withOpacity(0.15)]
                                              : [const Color(0xFF26d0ce).withOpacity(0.3), const Color(0xFF26d0ce).withOpacity(0.1)],
                                        ),
                                        borderRadius: BorderRadius.circular(30),
                                        border: Border.all(color: isAdmin ? Colors.redAccent.withOpacity(0.5) : const Color(0xFF26d0ce).withOpacity(0.5), width: 1),
                                      ),
                                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                                        Icon(isAdmin ? Icons.shield_rounded : Icons.manage_accounts_rounded, color: isAdmin ? Colors.redAccent.shade100 : const Color(0xFF26d0ce), size: 14),
                                        const SizedBox(width: 6),
                                        Text(isAdmin ? 'Administrateur' : 'Gestionnaire', style: TextStyle(color: isAdmin ? Colors.redAccent.shade100 : const Color(0xFF26d0ce), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                                      ]),
                                    ),
                                  ])),
                                  Container(
                                    width: 56, height: 56,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: const Color(0xFF26d0ce).withOpacity(0.6), width: 2),
                                      gradient: const LinearGradient(colors: [Color(0xFF1a3a8f), Color(0xFF26d0ce)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                                    ),
                                    child: Center(child: Text(userNom.isNotEmpty ? userNom[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),

                              // ── Stats ──
                              if (state is AdminDashboardLoaded) ...[
                                Row(children: [
                                  _miniStat('Total', '${state.stats['total'] ?? 0}', Icons.inventory_2_outlined, Colors.white.withOpacity(0.15)),
                                  const SizedBox(width: 12),
                                  _miniStat('En transit', '${state.stats['active'] ?? 0}', Icons.local_shipping_outlined, AppColors.secondary.withOpacity(0.15)),
                                  const SizedBox(width: 12),
                                  _miniStat('Livrés', '${state.stats['delivered_today'] ?? 0}', Icons.check_circle_outline, AppColors.success.withOpacity(0.2)),
                                  const SizedBox(width: 12),
                                  _miniStat('Alertes', '${state.stats['delayed'] ?? 0}', Icons.warning_amber_rounded, AppColors.error.withOpacity(0.2)),
                                ]),
                              ] else
                                const LinearProgressIndicator(color: AppColors.secondary),
                            ], // fin Column children
                          ), // fin Padding child Column
                        ), // fin Padding
                      ], // fin Stack children
                    ), // fin Stack
                  ), // fin Container Header

                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Que voulez-vous faire ?', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                        const SizedBox(height: 16),

                        // ── VOIR LES COLIS ── (Most important action - big button)
                        _bigActionCard(
                          context,
                          icon: Icons.inventory_2_rounded,
                          title: 'Voir les Colis',
                          subtitle: 'Consulter, rechercher et modifier les colis',
                          color: AppColors.primary,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ColisListScreen())).then((_) => context.read<AdminBloc>().add(LoadDashboardStats())),
                        ),
                        const SizedBox(height: 12),

                        // ── ENREGISTRER UN COLIS ──
                        _bigActionCard(
                          context,
                          icon: Icons.add_box_rounded,
                          title: 'Enregistrer un Nouveau Colis',
                          subtitle: 'Créer une nouvelle expédition',
                          color: AppColors.secondary,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateColisScreen())).then((_) => context.read<AdminBloc>().add(LoadDashboardStats())),
                        ),
                        const SizedBox(height: 12),

                        // ── MISE À JOUR GROUPÉE ──
                        if (state is AdminDashboardLoaded)
                          _bigActionCard(
                            context,
                            icon: Icons.dynamic_feed_rounded,
                            title: 'Mise à Jour Groupée',
                            subtitle: 'Déplacer plusieurs colis d\'un coup',
                            color: const Color(0xFF7B4FBE),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BulkUpdateScreen(paysList: state.pays))),
                          ),
                        if (state is AdminDashboardLoaded) const SizedBox(height: 12),

                        // ── ADMIN SEULEMENT ──
                        if (isAdmin) ...[
                          Text('Administration', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                          const SizedBox(height: 12),
                          _bigActionCard(
                            context,
                            icon: Icons.group_add_rounded,
                            title: 'Ajouter un Gestionnaire',
                            subtitle: 'Créer un compte gestionnaire ou admin',
                            color: const Color(0xFF2E7D32),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateUserScreen())).then((_) => context.read<AdminBloc>().add(LoadDashboardStats())),
                          ),
                          const SizedBox(height: 12),
                          _bigActionCard(
                            context,
                            icon: Icons.group_rounded,
                            title: 'Voir l\'Équipe',
                            subtitle: 'Liste des admins et gestionnaires',
                            color: const Color(0xFF1565C0),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GestionnaireListScreen())),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _headerIconBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }

  Widget _miniStat(String label, String value, IconData icon, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(14)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10), textAlign: TextAlign.center, overflow: TextOverflow.ellipsis),
        ]),
      ),
    );
  }

  Widget _bigActionCard(BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 5))],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [color.withOpacity(0.9), color], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 18),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ])),
          Icon(Icons.arrow_forward_ios, color: color, size: 16),
        ]),
      ),
    );
  }
}
