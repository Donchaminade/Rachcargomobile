import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../blocs/admin/admin_bloc.dart';
import '../../../core/theme/app_colors.dart';
import 'add_etape_screen.dart';

class ColisDetailScreen extends StatefulWidget {
  final int colisId;
  const ColisDetailScreen({Key? key, required this.colisId}) : super(key: key);

  @override
  State<ColisDetailScreen> createState() => _ColisDetailScreenState();
}

class _ColisDetailScreenState extends State<ColisDetailScreen> {
  List<Map<String, dynamic>> _pays = [];

  @override
  void initState() {
    super.initState();
    context.read<AdminBloc>().add(LoadColisDetail(widget.colisId));
  }

  Color _statusColor(String statut) {
    if (statut.contains('Livré')) return AppColors.success;
    if (statut.contains('Retard') || statut.contains('Bloqué')) return AppColors.error;
    return AppColors.secondary;
  }

  void _changeStatut(Map<String, dynamic> colis) {
    final List<String> statuts = [
      'Enregistré',
      'En transit',
      'En douane',
      'Arrivé au pays de destination',
      'En cours de livraison',
      'Livré',
      'Retard',
      'Bloqué en douane',
    ];

    String? selectedStatut = colis['statut_actuel'];
    int? selectedPaysId;
    final noteController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 20, top: 24, left: 24, right: 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                Text('📝 Modifier le statut', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),

                Text('Nouveau statut :', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: statuts.map((s) {
                    final isSelected = selectedStatut == s;
                    Color chipColor = s.contains('Livré') ? AppColors.success : (s.contains('Retard') || s.contains('Bloqué') ? AppColors.error : AppColors.primary);
                    return GestureDetector(
                      onTap: () => setModalState(() => selectedStatut = s),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? chipColor : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isSelected ? chipColor : Colors.transparent),
                        ),
                        child: Text(s, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),
                Text('Position actuelle :', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: selectedPaysId,
                  hint: const Text('Selecting the country'),
                  items: _pays.map((p) => DropdownMenuItem<int>(value: p['id'] as int, child: Text(p['nom_pays'] ?? ''))).toList(),
                  onChanged: (val) => setModalState(() => selectedPaysId = val),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),

                const SizedBox(height: 16),
                TextField(
                  controller: noteController,
                  decoration: InputDecoration(
                    labelText: 'Note (facultatif)',
                    hintText: 'Ex: Colis retenu à la douane de Paris',
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                    label: const Text('VALIDER', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      if (selectedStatut == null || selectedPaysId == null) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choisissez un statut et un pays'), backgroundColor: AppColors.error));
                        return;
                      }
                      Navigator.pop(context);
                      context.read<AdminBloc>().add(UpdateColisStatutRequested(
                        colisId: widget.colisId,
                        nouveauStatut: selectedStatut!,
                        paysEtapeId: selectedPaysId!,
                        note: noteController.text.isEmpty ? null : noteController.text,
                      ));
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Détail du Colis', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: BlocConsumer<AdminBloc, AdminState>(
        listener: (context, state) {
          if (state is AdminActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: AppColors.success));
            context.read<AdminBloc>().add(LoadColisDetail(widget.colisId));
          } else if (state is AdminError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: AppColors.error));
          }
        },
        builder: (context, state) {
          if (state is AdminLoading) return const Center(child: CircularProgressIndicator(color: AppColors.primary));

          if (state is AdminColisDetailLoaded) {
            final colis = state.colis;
            _pays = state.pays;
            final statut = colis['statut_actuel'] ?? '';
            final color = _statusColor(statut);
            final etapes = List<Map<String, dynamic>>.from(colis['etapes'] ?? []);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [color, color.withOpacity(0.7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(colis['numero_suivi'] ?? '', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 8),
                        Row(children: [
                          const Icon(Icons.circle, size: 10, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(statut, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                        ]),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  // Info card
                  _infoCard('👤 Destinataire', [
                    _infoRow(Icons.person, colis['destinataire_nom'] ?? 'N/A'),
                    if (colis['destinataire_telephone'] != null) _infoRow(Icons.phone, colis['destinataire_telephone']),
                    if (colis['destinataire_email'] != null) _infoRow(Icons.email_outlined, colis['destinataire_email']),
                    _infoRow(Icons.place, '→ ${colis['destination_pays'] ?? 'N/A'}'),
                  ]),

                  const SizedBox(height: 12),
                  _infoCard('💰 Coûts', [
                    _infoRow(Icons.calculate_outlined, 'Coût prévu : ${colis['cout_prevu'] != null ? "${colis['cout_prevu']} €" : "Non défini"}'),
                    _infoRow(Icons.payments_outlined, 'Coût réel : ${colis['cout_reel'] != null ? "${colis['cout_reel']} €" : "Non défini"}'),
                    _infoRow(Icons.warning_amber_rounded, colis['est_fragile'] == 1 || colis['est_fragile'] == '1' ? 'Fragile ⚠️' : 'Non fragile'),
                  ]),

                  const SizedBox(height: 20),
                  // Action buttons
                  Row(children: [
                    Expanded(
                      child: _actionBtn('Changer le statut', Icons.edit_rounded, AppColors.primary, () => _changeStatut(colis)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _actionBtn('Ajouter position', Icons.add_location_rounded, AppColors.secondary, () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => AddEtapeScreen(colisId: widget.colisId, pays: _pays),
                        )).then((_) => context.read<AdminBloc>().add(LoadColisDetail(widget.colisId)));
                      }),
                    ),
                  ]),

                  const SizedBox(height: 24),
                  Text('🗺️ Historique du trajet', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const SizedBox(height: 12),

                  if (etapes.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: const Center(child: Text('Aucune étape enregistrée', style: TextStyle(color: AppColors.textSecondary))),
                    )
                  else
                    ...etapes.asMap().entries.map((entry) {
                      final i = entry.key;
                      final etape = entry.value;
                      final isFirst = i == 0;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(children: [
                            Container(
                              width: 18, height: 18,
                              decoration: BoxDecoration(
                                color: isFirst ? AppColors.primary : Colors.grey.shade300,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                            ),
                            if (i < etapes.length - 1)
                              Container(width: 2, height: 50, color: Colors.grey.shade200),
                          ]),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isFirst ? AppColors.primary.withOpacity(0.05) : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: isFirst ? AppColors.primary.withOpacity(0.2) : Colors.grey.shade100),
                              ),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(etape['description_statut'] ?? '', style: TextStyle(fontWeight: isFirst ? FontWeight.bold : FontWeight.normal, color: AppColors.textPrimary, fontSize: 14)),
                                const SizedBox(height: 4),
                                Row(children: [
                                  if (etape['pays_etape'] != null) ...[
                                    const Icon(Icons.place_outlined, size: 12, color: AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                    Text(etape['pays_etape'], style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                    const SizedBox(width: 10),
                                  ],
                                  const Icon(Icons.access_time, size: 12, color: AppColors.textSecondary),
                                  const SizedBox(width: 4),
                                  Text(etape['date_heure'] ?? '', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                ]),
                                if (etape['manager_nom'] != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text('par ${etape['manager_nom']}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontStyle: FontStyle.italic)),
                                  ),
                              ]),
                            ),
                          ),
                        ],
                      );
                    }).toList(),

                  const SizedBox(height: 30),
                ],
              ),
            );
          }

          if (state is AdminError) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.error_outline, size: 60, color: AppColors.error),
              const SizedBox(height: 16),
              Text(state.message, textAlign: TextAlign.center, style: GoogleFonts.outfit(color: AppColors.textPrimary)),
              TextButton(onPressed: () => context.read<AdminBloc>().add(LoadColisDetail(widget.colisId)), child: const Text('Réessayer')),
            ]));
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _infoCard(String title, List<Widget> rows) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        const SizedBox(height: 10),
        ...rows,
      ]),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14))),
      ]),
    );
  }

  Widget _actionBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13), textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}
