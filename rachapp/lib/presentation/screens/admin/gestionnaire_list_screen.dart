import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../blocs/admin/admin_bloc.dart';
import '../../../core/theme/app_colors.dart';
import 'create_user_screen.dart';
import 'user_detail_screen.dart';

class GestionnaireListScreen extends StatefulWidget {
  const GestionnaireListScreen({Key? key}) : super(key: key);

  @override
  State<GestionnaireListScreen> createState() => _GestionnaireListScreenState();
}

class _GestionnaireListScreenState extends State<GestionnaireListScreen> {
  List<Map<String, dynamic>> _users = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() { _loading = true; _error = null; });
    try {
      final repo = context.read<AdminBloc>().adminRepository;
      final users = await repo.getUtilisateurs();
      setState(() { _users = users; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString().replaceAll('Exception: ', ''); _loading = false; });
    }
  }

  Color _roleColor(String role) {
    switch (role) {
      case 'admin': return AppColors.error;
      case 'gestionnaire': return const Color(0xFF7B4FBE);
      default: return AppColors.primary;
    }
  }

  IconData _roleIcon(String role) {
    switch (role) {
      case 'admin': return Icons.shield_rounded;
      case 'gestionnaire': return Icons.manage_accounts_rounded;
      default: return Icons.person_rounded;
    }
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'admin': return 'Administrateur';
      case 'gestionnaire': return 'Gestionnaire';
      default: return 'Client';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('👥 Équipe', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded, color: Colors.white), onPressed: _loadUsers),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateUserScreen()))
            .then((_) => _loadUsers()),
        icon: const Icon(Icons.person_add_rounded, color: Colors.white),
        label: const Text('Ajouter', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.wifi_off_rounded, size: 60, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(_error!, textAlign: TextAlign.center, style: GoogleFonts.outfit(color: AppColors.textPrimary)),
                  TextButton(onPressed: _loadUsers, child: const Text('Réessayer')),
                ]))
              : RefreshIndicator(
                  onRefresh: _loadUsers,
                  child: _users.isEmpty
                      ? const Center(child: Text('Aucun utilisateur trouvé', style: TextStyle(color: AppColors.textSecondary)))
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _users.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                           itemBuilder: (context, index) {
                            final user = _users[index];
                            final role = user['role'] ?? 'client';
                            final color = _roleColor(role);
                            return InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => UserDetailScreen(user: user)),
                              ).then((refreshed) { if (refreshed == true) _loadUsers(); }),
                              child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: color.withOpacity(0.15)),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3))],
                              ),
                              child: Row(children: [
                                // Avatar
                                Container(
                                  width: 50, height: 50,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: [color.withOpacity(0.8), color], begin: Alignment.topLeft, end: Alignment.bottomRight),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      (user['nom'] ?? '?')[0].toUpperCase(),
                                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                // Infos
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(user['nom'] ?? '', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary)),
                                  const SizedBox(height: 3),
                                  Row(children: [
                                    const Icon(Icons.email_outlined, size: 13, color: AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                    Expanded(child: Text(user['email'] ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12), overflow: TextOverflow.ellipsis)),
                                  ]),
                                  if (user['telephone'] != null && user['telephone'].toString().isNotEmpty)
                                    Row(children: [
                                      const Icon(Icons.phone_outlined, size: 13, color: AppColors.textSecondary),
                                      const SizedBox(width: 4),
                                      Text(user['telephone'], style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                    ]),
                                ])),
                                // Role badge + flèche
                                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                                      Icon(_roleIcon(role), size: 12, color: color),
                                      const SizedBox(width: 4),
                                      Text(_roleLabel(role), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
                                    ]),
                                  ),
                                  if (user['date_creation'] != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        user['date_creation'].toString().substring(0, 10),
                                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Icon(Icons.arrow_forward_ios_rounded, size: 12, color: color),
                                ]),
                              ]),
                            ));
                          },
                        ),
                ),
    );
  }
}
