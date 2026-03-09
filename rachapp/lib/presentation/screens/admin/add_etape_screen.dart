import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../blocs/admin/admin_bloc.dart';
import '../../../core/theme/app_colors.dart';

class AddEtapeScreen extends StatefulWidget {
  final int colisId;
  final List<Map<String, dynamic>> pays;
  const AddEtapeScreen({Key? key, required this.colisId, required this.pays}) : super(key: key);

  @override
  State<AddEtapeScreen> createState() => _AddEtapeScreenState();
}

class _AddEtapeScreenState extends State<AddEtapeScreen> {
  int? _selectedPaysId;
  String _selectedDesc = 'En transit';

  final List<String> _descriptions = [
    'Colis enregistré',
    'En transit',
    'Arrivé en escale',
    'En douane',
    'Douane dédouanée',
    'Arrivé au pays de destination',
    'En cours de livraison',
    'Livré',
    'Retard',
    'Bloqué en douane',
  ];

  void _submit() {
    if (_selectedPaysId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Veuillez sélectionner la position actuelle du colis'), backgroundColor: AppColors.error),
      );
      return;
    }
    context.read<AdminBloc>().add(AddEtapeRequested(
      colisId: widget.colisId,
      paysEtapeId: _selectedPaysId!,
      description: _selectedDesc,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('📍 Ajouter une Position', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: BlocConsumer<AdminBloc, AdminState>(
        listener: (context, state) {
          if (state is AdminActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('✅ ${state.message}'), backgroundColor: AppColors.success),
            );
            Navigator.pop(context);
          } else if (state is AdminError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('❌ ${state.message}'), backgroundColor: AppColors.error),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AdminLoading;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Instruction visuelle ──
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.info_outline, color: AppColors.secondary, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Cette action enregistrera la nouvelle position du colis dans son historique de trajet.',
                        style: GoogleFonts.inter(color: AppColors.secondary, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ]),
                ),

                const SizedBox(height: 30),

                // ── Étape de statut ──
                Text('1. Que s\'est-il passé ?', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _descriptions.map((desc) {
                    final isSelected = _selectedDesc == desc;
                    Color chipColor = desc.contains('Livré') ? AppColors.success
                        : (desc.contains('Retard') || desc.contains('Bloqué') ? AppColors.error : AppColors.primary);
                    return GestureDetector(
                      onTap: () => setState(() => _selectedDesc = desc),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? chipColor : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isSelected ? chipColor : Colors.grey.shade200),
                          boxShadow: isSelected ? [BoxShadow(color: chipColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))] : [],
                        ),
                        child: Text(
                          desc,
                          style: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 30),

                // ── Pays ──
                Text('2. Où se trouve le colis maintenant ?', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: _selectedPaysId,
                  isExpanded: true,
                  hint: Row(children: [
                    const Icon(Icons.place_outlined, color: AppColors.textSecondary, size: 18),
                    const SizedBox(width: 8),
                    Text('Sélectionner le pays', style: TextStyle(color: Colors.grey.shade500)),
                  ]),
                  items: widget.pays.map((p) {
                    return DropdownMenuItem<int>(
                      value: p['id'] as int,
                      child: Text(p['nom_pays'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500)),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedPaysId = val),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),

                const SizedBox(height: 40),

                // ── Submit ──
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton.icon(
                    icon: isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.check_circle_rounded, color: Colors.white, size: 24),
                    label: Text(isLoading ? 'Enregistrement...' : 'ENREGISTRER LA POSITION',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      elevation: 4,
                      shadowColor: AppColors.primary.withOpacity(0.4),
                    ),
                    onPressed: isLoading ? null : _submit,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
