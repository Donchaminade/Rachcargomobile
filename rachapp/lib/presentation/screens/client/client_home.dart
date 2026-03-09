import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import '../../../blocs/auth/auth_bloc.dart';
import '../../../blocs/tracking/tracking_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../auth/login_screen.dart';
import '../../widgets/custom_widgets.dart';

class ClientHome extends StatefulWidget {
  const ClientHome({Key? key}) : super(key: key);

  @override
  State<ClientHome> createState() => _ClientHomeState();
}

class _ClientHomeState extends State<ClientHome> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load local history on init
    context.read<TrackingBloc>().add(LoadTrackingHistory());
  }

  void _search() {
    if (_searchController.text.isNotEmpty) {
      context.read<TrackingBloc>().add(TrackPackageRequested(_searchController.text.trim()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Tracking', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              context.read<AuthBloc>().add(LogoutRequested());
              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => LoginScreen()), (route) => false);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Header Search Box
            Container(
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 40, top: 20),
              decoration: const BoxDecoration(
                color: AppColors.primaryDark,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Suivez votre colis',
                    style: GoogleFonts.outfit(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Entrez votre numéro de suivi, email ou téléphone pour connaitre l\'état de votre expédition.',
                    style: GoogleFonts.inter(fontSize: 14, color: Colors.white70),
                  ),
                  const SizedBox(height: 25),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            decoration: InputDecoration(
                              hintText: 'Ex: COL26000001, email...',
                              hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.normal),
                              prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                            ),
                            onSubmitted: (_) => _search(),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [AppColors.secondary, AppColors.accent]),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                            onPressed: _search,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Tracking Results Body
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: BlocConsumer<TrackingBloc, TrackingState>(
                listener: (context, state) {
                  if (state is TrackingError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is TrackingLoading) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 50.0),
                      child: CircularProgressIndicator(color: AppColors.primary),
                    );
                  } else if (state is TrackingLoaded) {
                    if (state.colisList.isEmpty) {
                      return _buildEmptyState('Aucun colis trouvé.');
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.colisList.length,
                      itemBuilder: (context, index) {
                        final res = state.colisList[index];
                        return _buildTrackingCard(res);
                      },
                    );
                  } else if (state is TrackingHistoryLoaded && state.history.isNotEmpty) {
                    return _buildHistoryView(state.history);
                  } else {
                    return _buildEmptyState('Veuillez entrer un numéro de suivi.');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 50),
        Icon(Icons.inbox_rounded, size: 80, color: Colors.grey.shade300),
        const SizedBox(height: 20),
        Text(msg, style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
      ],
    );
  }

  Widget _buildHistoryView(List<String> history) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recherches récentes',
          style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 15),
        ...history.map((numero) => Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
          child: ListTile(
            leading: const Icon(Icons.history, color: AppColors.secondary),
            title: Text(numero, style: const TextStyle(fontWeight: FontWeight.bold)),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              _searchController.text = numero;
              _search();
            },
          ),
        )).toList()
      ],
    );
  }

  Widget _buildTrackingCard(colis) {
    Color statusColor = AppColors.primary;
    if (colis.isDelivered) statusColor = AppColors.success;
    if (colis.isDelayed) statusColor = AppColors.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           // Card Header
           Container(
             padding: const EdgeInsets.all(20),
             decoration: BoxDecoration(
               color: statusColor.withOpacity(0.1),
               borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
             ),
             child: Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text(colis.numeroSuivi, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: statusColor)),
                     const SizedBox(height: 5),
                     Text('Statut Actuel: ${colis.statutActuel}', style: TextStyle(color: statusColor, fontWeight: FontWeight.w600)),
                   ],
                 ),
                 Icon(
                   colis.isDelivered ? Icons.check_circle : (colis.isDelayed ? Icons.warning : Icons.local_shipping),
                   color: statusColor,
                   size: 32,
                 )
               ],
             ),
           ),
           
           // Card Body (Steps Timeline)
           Padding(
             padding: const EdgeInsets.all(20),
             child: ListView.builder(
               shrinkWrap: true,
               physics: const NeverScrollableScrollPhysics(),
               itemCount: colis.etapes.length,
               itemBuilder: (context, idx) {
                 final isFirst = idx == 0;
                 final etape = colis.etapes[idx];
                 return Row(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Column(
                       children: [
                         Container(
                           width: 16,
                           height: 16,
                           decoration: BoxDecoration(
                             color: isFirst ? statusColor : Colors.grey.shade300,
                             shape: BoxShape.circle,
                           ),
                         ),
                         if (idx != colis.etapes.length - 1)
                           Container(
                             width: 2,
                             height: 40,
                             color: Colors.grey.shade200,
                           )
                       ],
                     ),
                     const SizedBox(width: 15),
                     Expanded(
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Text(
                             etape.descriptionStatut,
                             style: TextStyle(
                               fontWeight: isFirst ? FontWeight.bold : FontWeight.normal,
                               color: isFirst ? AppColors.textPrimary : AppColors.textSecondary,
                             ),
                           ),
                           const SizedBox(height: 4),
                           Text(
                             '${etape.dateHeure} ${etape.paysEtape != null ? " - ${etape.paysEtape}" : ""}',
                             style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                           ),
                           const SizedBox(height: 15),
                         ],
                       ),
                     )
                   ],
                 );
               },
             ),
           )
        ],
      ),
    );
  }
}
