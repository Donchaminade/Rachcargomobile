import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../blocs/admin/admin_bloc.dart';
import '../../../core/theme/app_colors.dart';
import 'colis_detail_screen.dart';

class ColisListScreen extends StatefulWidget {
  const ColisListScreen({Key? key}) : super(key: key);

  @override
  State<ColisListScreen> createState() => _ColisListScreenState();
}

class _ColisListScreenState extends State<ColisListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<AdminBloc>().add(const LoadColisList());
  }

  void _search() {
    context.read<AdminBloc>().add(LoadColisList(search: _searchController.text.trim()));
  }

  Color _statusColor(String statut) {
    if (statut.contains('Livré')) return AppColors.success;
    if (statut.contains('Retard') || statut.contains('Alerte') || statut.contains('Bloqué')) return AppColors.error;
    return AppColors.secondary;
  }

  IconData _statusIcon(String statut) {
    if (statut.contains('Livré')) return Icons.check_circle_rounded;
    if (statut.contains('Retard') || statut.contains('Bloqué')) return Icons.warning_rounded;
    if (statut.contains('Enregistr')) return Icons.inbox_rounded;
    return Icons.local_shipping_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('📦 Tous les Colis', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            color: AppColors.primaryDark,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Chercher par nom, numéro, téléphone...',
                        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                        prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onSubmitted: (_) => _search(),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.clear, color: Colors.grey.shade400, size: 20),
                    onPressed: () {
                      _searchController.clear();
                      context.read<AdminBloc>().add(const LoadColisList());
                    },
                  ),
                ],
              ),
            ),
          ),

          // List
          Expanded(
            child: BlocBuilder<AdminBloc, AdminState>(
              builder: (context, state) {
                if (state is AdminLoading) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                }

                if (state is AdminColisListLoaded) {
                  final list = state.colisList;
                  if (list.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Text('Aucun colis trouvé', style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async => context.read<AdminBloc>().add(const LoadColisList()),
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final colis = list[index];
                        final statut = colis['statut_actuel'] ?? 'Inconnu';
                        final color = _statusColor(statut);
                        return GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ColisDetailScreen(colisId: colis['id'])),
                          ).then((_) => context.read<AdminBloc>().add(const LoadColisList())),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: color.withOpacity(0.2)),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3))],
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                // Status icon
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
                                  child: Icon(_statusIcon(statut), color: color, size: 26),
                                ),
                                const SizedBox(width: 14),
                                // Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        colis['numero_suivi'] ?? '',
                                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
                                      ),
                                      const SizedBox(height: 3),
                                      Row(children: [
                                        const Icon(Icons.person_outline, size: 13, color: AppColors.textSecondary),
                                        const SizedBox(width: 4),
                                        Expanded(child: Text(colis['destinataire_nom'] ?? '', style: TextStyle(color: AppColors.textSecondary, fontSize: 13), overflow: TextOverflow.ellipsis)),
                                      ]),
                                      const SizedBox(height: 3),
                                      Row(children: [
                                        const Icon(Icons.place_outlined, size: 13, color: AppColors.textSecondary),
                                        const SizedBox(width: 4),
                                        Text('→ ${colis['destination_pays'] ?? 'N/A'}', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                      ]),
                                    ],
                                  ),
                                ),
                                // Status chip
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                                      child: Text(statut, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
                                    ),
                                    const SizedBox(height: 6),
                                    const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }

                if (state is AdminError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off_rounded, size: 60, color: AppColors.error),
                        const SizedBox(height: 16),
                        Text('Impossible de charger les colis', style: GoogleFonts.outfit(fontSize: 16, color: AppColors.textPrimary)),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => context.read<AdminBloc>().add(const LoadColisList()),
                          child: const Text('Réessayer'),
                        )
                      ],
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
