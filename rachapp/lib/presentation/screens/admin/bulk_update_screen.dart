import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../blocs/admin/admin_bloc.dart';
import '../../../core/theme/app_colors.dart';

class BulkUpdateScreen extends StatefulWidget {
  final List<Map<String, dynamic>> paysList;
  const BulkUpdateScreen({Key? key, required this.paysList}) : super(key: key);

  @override
  State<BulkUpdateScreen> createState() => _BulkUpdateScreenState();
}

class _BulkUpdateScreenState extends State<BulkUpdateScreen> {
  // Étape 1 : Où sont les colis en ce moment ?
  int? _paysRelaisActuelId;
  // Étape 2 : Vers quel pays final vont ces colis ?
  int? _paysDestinationId;
  // Étape 3 : Quel est le nouveau statut ?
  String _selectedStatut = 'En transit';
  // Étape 4 : Nouveau pays / position
  int? _nouveauPaysEtapeId;

  final List<Map<String, dynamic>> _statuts = [
    {'label': 'Arrivé en escale', 'icon': Icons.flight_land_rounded, 'color': AppColors.primary},
    {'label': 'En douane', 'icon': Icons.policy_rounded, 'color': const Color(0xFF7B4FBE)},
    {'label': 'Douane dédouanée', 'icon': Icons.verified_rounded, 'color': AppColors.success},
    {'label': 'En transit', 'icon': Icons.local_shipping_rounded, 'color': AppColors.secondary},
    {'label': 'Arrivé à destination', 'icon': Icons.place_rounded, 'color': const Color(0xFFFF8C00)},
    {'label': 'Livré', 'icon': Icons.check_circle_rounded, 'color': AppColors.success},
    {'label': 'Retard', 'icon': Icons.warning_rounded, 'color': AppColors.error},
  ];

  void _submit() {
    if (_paysRelaisActuelId == null || _paysDestinationId == null || _nouveauPaysEtapeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Veuillez compléter toutes les étapes'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final fromNom = widget.paysList.firstWhere((p) => p['id'] == _paysRelaisActuelId)['nom_pays'];
    final toNom = widget.paysList.firstWhere((p) => p['id'] == _paysDestinationId)['nom_pays'];
    final etapeNom = widget.paysList.firstWhere((p) => p['id'] == _nouveauPaysEtapeId)['nom_pays'];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(children: [
          const Icon(Icons.dynamic_feed_rounded, color: AppColors.primary),
          const SizedBox(width: 10),
          Text('Confirmation', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Vous allez mettre à jour tous les colis :'),
            const SizedBox(height: 16),
            _confirmRow('📍 Actuellement à', fromNom),
            _confirmRow('🎯 Destinés vers', toNom),
            _confirmRow('🔄 Nouveau statut', _selectedStatut),
            _confirmRow('📌 Nouvelle position', etapeNom),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.error.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
              child: const Row(children: [
                Icon(Icons.info_outline, color: AppColors.error, size: 18),
                SizedBox(width: 8),
                Expanded(child: Text('Cette action ne peut pas être annulée.', style: TextStyle(color: AppColors.error, fontSize: 13))),
              ]),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AdminBloc>().add(BulkUpdateRequested(
                paysDestinationId: _paysDestinationId!,
                paysRelaisActuelId: _paysRelaisActuelId!,
                nouveauStatut: _selectedStatut,
                nouveauPaysEtapeId: _nouveauPaysEtapeId!,
              ));
            },
            child: const Text('OUI, LANCER', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _confirmRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        const SizedBox(width: 6),
        Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 13), overflow: TextOverflow.ellipsis)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Mise à Jour Groupée', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: BlocListener<AdminBloc, AdminState>(
        listener: (context, state) {
          if (state is AdminActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('✅ ${state.message}'), backgroundColor: AppColors.success, duration: const Duration(seconds: 4)));
            Navigator.pop(context);
          } else if (state is AdminError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ ${state.message}'), backgroundColor: AppColors.error));
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Intro card ──
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                ),
                child: Row(children: [
                  const Icon(Icons.bolt_rounded, color: AppColors.primary, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Cet outil permet de mettre à jour plusieurs colis d\'un seul coup quand ils bougent ensemble (ex: un lot qui arrive à Paris).',
                      style: GoogleFonts.inter(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w500),
                    ),
                  ),
                ]),
              ),

              const SizedBox(height: 28),

              // ══════ ÉTAPE 1 : Où sont les colis ? ══════
              _stepHeader('1', 'Où sont les colis EN CE MOMENT ?', AppColors.primary),
              const SizedBox(height: 10),
              Text('Choisissez le pays où se trouvent actuellement ces colis.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 12),
              _paysDrop(
                icon: Icons.my_location_rounded,
                hint: 'Pays actuel des colis',
                value: _paysRelaisActuelId,
                onChanged: (val) => setState(() => _paysRelaisActuelId = val),
              ),

              const SizedBox(height: 28),

              // ══════ ÉTAPE 2 : Destination finale ══════
              _stepHeader('2', 'Vers quel pays ces colis sont-ils envoyés ?', AppColors.secondary),
              const SizedBox(height: 10),
              Text('Le pays auquel le client attend son colis (destination finale).', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 12),
              _paysDrop(
                icon: Icons.flag_rounded,
                hint: 'Pays de destination finale',
                value: _paysDestinationId,
                onChanged: (val) => setState(() => _paysDestinationId = val),
              ),

              const SizedBox(height: 28),

              // ══════ ÉTAPE 3 : Nouveau statut ══════
              _stepHeader('3', 'Que s\'est-il passé ?', const Color(0xFF7B4FBE)),
              const SizedBox(height: 10),
              Text('Quel est le nouvel état de ces colis ?', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _statuts.map((s) {
                  final isSelected = _selectedStatut == s['label'];
                  final color = s['color'] as Color;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedStatut = s['label'] as String),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? color : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isSelected ? color : Colors.grey.shade200),
                        boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.35), blurRadius: 10, offset: const Offset(0, 3))] : [],
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(s['icon'] as IconData, color: isSelected ? Colors.white : color, size: 20),
                        const SizedBox(width: 8),
                        Text(s['label'] as String, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                      ]),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 28),

              // ══════ ÉTAPE 4 : Nouvelle position ══════
              _stepHeader('4', 'Dans quel pays arrivent-ils maintenant ?', const Color(0xFFFF8C00)),
              const SizedBox(height: 10),
              Text('Ce pays sera enregistré comme nouvelle étape dans le suivi.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 12),
              _paysDrop(
                icon: Icons.place_rounded,
                hint: 'Nouveau pays d\'étape',
                value: _nouveauPaysEtapeId,
                onChanged: (val) => setState(() => _nouveauPaysEtapeId = val),
              ),

              const SizedBox(height: 36),

              // ══════ Résumé visuel ══════
              if (_paysRelaisActuelId != null && _paysDestinationId != null && _nouveauPaysEtapeId != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('📋 Récapitulatif', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                    const SizedBox(height: 12),
                    _resumeRow('📍 Colis actuellement à', widget.paysList.firstWhere((p) => p['id'] == _paysRelaisActuelId)['nom_pays']),
                    _resumeRow('🎯 Destinés vers', widget.paysList.firstWhere((p) => p['id'] == _paysDestinationId)['nom_pays']),
                    _resumeRow('🔄 Nouveau statut', _selectedStatut),
                    _resumeRow('📌 Enregistrement position', widget.paysList.firstWhere((p) => p['id'] == _nouveauPaysEtapeId)['nom_pays']),
                  ]),
                ),
                const SizedBox(height: 20),
              ],

              // ══════ Bouton ══════
              BlocBuilder<AdminBloc, AdminState>(
                builder: (context, state) {
                  final isLoading = state is AdminLoading;
                  return SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton.icon(
                      icon: isLoading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.play_circle_filled_rounded, color: Colors.white, size: 26),
                      label: Text(isLoading ? 'En cours...' : 'LANCER LA MISE À JOUR',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        elevation: 5,
                        shadowColor: AppColors.primary.withOpacity(0.4),
                      ),
                      onPressed: isLoading ? null : _submit,
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepHeader(String num, String title, Color color) {
    return Row(children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Center(child: Text(num, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
      ),
      const SizedBox(width: 12),
      Expanded(child: Text(title, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary))),
    ]);
  }

  Widget _paysDrop({required IconData icon, required String hint, required int? value, required Function(int?) onChanged}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          isExpanded: true,
          value: value,
          hint: Row(children: [
            Icon(icon, color: AppColors.textSecondary, size: 20),
            const SizedBox(width: 10),
            Text(hint, style: TextStyle(color: Colors.grey.shade500)),
          ]),
          items: widget.paysList.map((p) => DropdownMenuItem<int>(
            value: p['id'] as int,
            child: Row(children: [
              const Icon(Icons.place_outlined, size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(p['nom_pays'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500)),
            ]),
          )).toList(),
          onChanged: onChanged,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
        ),
      ),
    );
  }

  Widget _resumeRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        const SizedBox(width: 8),
        Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 13), overflow: TextOverflow.ellipsis)),
      ]),
    );
  }
}
