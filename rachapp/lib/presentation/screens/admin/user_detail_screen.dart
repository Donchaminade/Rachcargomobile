import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../blocs/auth/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/repositories/admin_repository.dart';

class UserDetailScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const UserDetailScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late Map<String, dynamic> _user;
  bool _loading = false;

  // Controllers modification
  late TextEditingController _nomCtrl;
  late TextEditingController _telCtrl;
  late TextEditingController _mdpCtrl;
  late String _selectedRole;

  final _repo = AdminRepository();

  @override
  void initState() {
    super.initState();
    _user = Map<String, dynamic>.from(widget.user);
    _nomCtrl = TextEditingController(text: _user['nom'] ?? '');
    _telCtrl = TextEditingController(text: _user['telephone'] ?? '');
    _mdpCtrl = TextEditingController();
    _selectedRole = _user['role'] ?? 'gestionnaire';
  }

  @override
  void dispose() {
    _nomCtrl.dispose(); _telCtrl.dispose(); _mdpCtrl.dispose();
    super.dispose();
  }

  Color get _roleColor {
    switch (_user['role']) {
      case 'admin': return AppColors.error;
      case 'gestionnaire': return const Color(0xFF7B4FBE);
      default: return AppColors.primary;
    }
  }

  String get _roleLabel {
    switch (_user['role']) {
      case 'admin': return 'Administrateur';
      case 'gestionnaire': return 'Gestionnaire';
      default: return 'Client';
    }
  }

  Future<void> _save() async {
    final data = <String, dynamic>{};
    if (_nomCtrl.text.trim().isNotEmpty && _nomCtrl.text.trim() != _user['nom']) data['nom'] = _nomCtrl.text.trim();
    if (_telCtrl.text.trim().isNotEmpty && _telCtrl.text.trim() != _user['telephone']) data['telephone'] = _telCtrl.text.trim();
    if (_mdpCtrl.text.trim().isNotEmpty) data['mot_de_passe'] = _mdpCtrl.text.trim();
    if (_selectedRole != _user['role']) data['role'] = _selectedRole;
    if (data.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucune modification détectée.'), backgroundColor: AppColors.warning));
      return;
    }
    setState(() => _loading = true);
    try {
      await _repo.updateUtilisateur(_user['id'], data);
      setState(() { _user = {..._user, ...data}; _loading = false; });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Profil mis à jour avec succès.'), backgroundColor: AppColors.success));
      Navigator.pop(context, true); // refresh list
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ ${e.toString().replaceAll("Exception: ", "")}'), backgroundColor: AppColors.error));
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [const Icon(Icons.warning_rounded, color: AppColors.error), const SizedBox(width: 10), Text('Supprimer ?', style: GoogleFonts.outfit(fontWeight: FontWeight.bold))]),
        content: Text('Êtes-vous sûr de vouloir supprimer le compte de ${_user['nom']} ?\nCette action est irréversible.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('SUPPRIMER', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    setState(() => _loading = true);
    try {
      await _repo.deleteUtilisateur(_user['id']);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Compte supprimé.'), backgroundColor: AppColors.success));
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ ${e.toString().replaceAll("Exception: ", "")}'), backgroundColor: AppColors.error));
    }
  }

  void _showEditSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(ctx2).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              const Spacer(),
            ]),
            const SizedBox(height: 12),
            Text('✏️ Modifier le profil', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // Nom
            _editField(_nomCtrl, 'Nom complet', Icons.person_outline),
            const SizedBox(height: 12),
            // Téléphone
            _editField(_telCtrl, 'Téléphone', Icons.phone_outlined),
            const SizedBox(height: 12),
            // Nouveau mot de passe
            _editField(_mdpCtrl, 'Nouveau mot de passe (optionnel)', Icons.lock_outline, obscure: true),
            const SizedBox(height: 12),

            // Rôle
            Text('Rôle', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Row(children: ['admin', 'gestionnaire', 'client'].map((r) {
              final isSelected = _selectedRole == r;
              final c = r == 'admin' ? AppColors.error : (r == 'gestionnaire' ? const Color(0xFF7B4FBE) : AppColors.primary);
              return Expanded(child: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  onTap: () => setModalState(() => _selectedRole = r),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? c : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isSelected ? c : Colors.grey.shade300),
                    ),
                    child: Center(child: Text(r[0].toUpperCase() + r.substring(1), style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 12))),
                  ),
                ),
              ));
            }).toList()),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                icon: _loading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.check_circle_rounded, color: Colors.white),
                label: Text(_loading ? 'Enregistrement...' : 'ENREGISTRER', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _loading ? null : () { Navigator.pop(ctx); _save(); },
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _editField(TextEditingController ctrl, String label, IconData icon, {bool obscure = false}) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        filled: true, fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final currentUserId = authState is AuthAuthenticated ? authState.user.id : -1;
    final isSelf = _user['id'] == currentUserId;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Header coloré ──
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: _roleColor,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [_roleColor.withOpacity(0.9), AppColors.primaryDark], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const SizedBox(height: 60),
                  // Avatar
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                    child: Center(child: Text((_user['nom'] ?? '?')[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold))),
                  ),
                  const SizedBox(height: 12),
                  Text(_user['nom'] ?? '', style: GoogleFonts.outfit(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                    child: Text(_roleLabel, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ]),
              ),
            ),
          ),

          // ── Contenu ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (isSelf)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.warning.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.warning.withOpacity(0.3))),
                    child: const Row(children: [Icon(Icons.info_outline, color: AppColors.warning, size: 18), SizedBox(width: 8), Expanded(child: Text('C\'est votre propre compte.', style: TextStyle(color: AppColors.warning, fontSize: 13)))]),
                  ),
                if (isSelf) const SizedBox(height: 16),

                // Infos
                _infoCard([
                  _infoRow(Icons.email_outlined, 'Email', _user['email'] ?? 'N/A', AppColors.primary),
                  if ((_user['telephone'] ?? '').isNotEmpty) _infoRow(Icons.phone_outlined, 'Téléphone', _user['telephone'], AppColors.secondary),
                  _infoRow(Icons.calendar_today_outlined, 'Inscrit le', (_user['date_creation'] ?? '').toString().substring(0, 10.clamp(0, (_user['date_creation'] ?? '').toString().length)), const Color(0xFF7B4FBE)),
                  _infoRow(Icons.inventory_2_outlined, 'Colis liés', '${_user['nb_colis'] ?? 0}', AppColors.secondary),
                ]),

                const SizedBox(height: 24),

                if (!isSelf) ...[
                  // Bouton Modifier
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.edit_rounded, color: Colors.white),
                      label: const Text('MODIFIER CE COMPTE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 3,
                      ),
                      onPressed: _showEditSheet,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Bouton Supprimer
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton.icon(
                      icon: _loading
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.delete_rounded, color: AppColors.error),
                      label: const Text('SUPPRIMER CE COMPTE', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold, fontSize: 15)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.error),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: _loading ? null : _delete,
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.grey.shade200), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(children: children),
    );
  }

  Widget _infoRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 20)),
        const SizedBox(width: 14),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 14)),
        ]),
      ]),
    );
  }
}
