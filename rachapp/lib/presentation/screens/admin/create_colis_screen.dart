import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../blocs/admin/admin_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/pdf_service.dart';

class CreateColisScreen extends StatefulWidget {
  const CreateColisScreen({Key? key}) : super(key: key);

  @override
  State<CreateColisScreen> createState() => _CreateColisScreenState();
}

class _CreateColisScreenState extends State<CreateColisScreen> {
  final PageController _pageCtrl = PageController();
  int _currentStep = 0;

  // ── Étape 1 : Expéditeur ──
  final _expNomCtrl = TextEditingController();
  final _expTelCtrl = TextEditingController();
  final _expEmailCtrl = TextEditingController();
  int? _paysDepartId;
  String _paysDepartNom = '';

  // ── Étape 2 : Destinataire ──
  final _destNomCtrl = TextEditingController();
  final _destTelCtrl = TextEditingController();
  final _destEmailCtrl = TextEditingController();
  int? _paysDestId;
  String _paysDestNom = '';

  // ── Étape 3 : Colis ──
  String _typeContenu = 'Vêtements';
  final _poidsCtrl = TextEditingController();
  final _longueurCtrl = TextEditingController();
  final _largeurCtrl = TextEditingController();
  final _hauteurCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _estFragile = false;

  // ── Étape 4 : Prix ──
  final _coutCtrl = TextEditingController();

  // Résultat
  String? _numeroSuivi;

  List<Map<String, dynamic>> _pays = [];

  final List<Map<String, dynamic>> _typesContenu = [
    {'label': 'Vêtements', 'icon': '👕'},
    {'label': 'Électronique', 'icon': '📱'},
    {'label': 'Documents', 'icon': '📄'},
    {'label': 'Alimentaire', 'icon': '🍎'},
    {'label': 'Cosmétique', 'icon': '💄'},
    {'label': 'Médicament', 'icon': '💊'},
    {'label': 'Autre', 'icon': '📦'},
  ];

  @override
  void initState() {
    super.initState();
    // Load pays from BLoC state
    final state = context.read<AdminBloc>().state;
    if (state is AdminDashboardLoaded) _pays = state.pays;
    if (state is AdminColisListLoaded) _pays = state.pays;
  }

  @override
  void dispose() {
    _expNomCtrl.dispose(); _expTelCtrl.dispose(); _expEmailCtrl.dispose();
    _destNomCtrl.dispose(); _destTelCtrl.dispose(); _destEmailCtrl.dispose();
    _poidsCtrl.dispose(); _longueurCtrl.dispose(); _largeurCtrl.dispose();
    _hauteurCtrl.dispose(); _descCtrl.dispose(); _coutCtrl.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 0 && (_expNomCtrl.text.isEmpty || _expTelCtrl.text.isEmpty || _paysDepartId == null)) {
      _showError('Nom, téléphone et pays de départ de l\'expéditeur sont requis.');
      return;
    }
    if (_currentStep == 1 && (_destNomCtrl.text.isEmpty || _destTelCtrl.text.isEmpty || _paysDestId == null)) {
      _showError('Nom, téléphone et pays de destination sont requis.');
      return;
    }
    if (_currentStep == 2 && _poidsCtrl.text.isEmpty) {
      _showError('Le poids du colis est requis.');
      return;
    }
    if (_currentStep < 3) {
      setState(() => _currentStep++);
      _pageCtrl.animateToPage(_currentStep, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
    } else {
      _submit();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageCtrl.animateToPage(_currentStep, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('⚠️ $msg'), backgroundColor: AppColors.error));
  }

  void _submit() {
    final colisData = {
      'expediteur_nom': _expNomCtrl.text.trim(),
      'expediteur_telephone': _expTelCtrl.text.trim(),
      'expediteur_email': _expEmailCtrl.text.trim().isEmpty ? null : _expEmailCtrl.text.trim(),
      'pays_depart_id': _paysDepartId,
      'destinataire_nom': _destNomCtrl.text.trim(),
      'destinataire_telephone': _destTelCtrl.text.trim(),
      'destinataire_email': _destEmailCtrl.text.trim().isEmpty ? null : _destEmailCtrl.text.trim(),
      'pays_destination_id': _paysDestId,
      'type_contenu': _typeContenu,
      'poids_kg': double.tryParse(_poidsCtrl.text) ?? 0,
      'longueur_cm': _longueurCtrl.text.isNotEmpty ? int.tryParse(_longueurCtrl.text) : null,
      'largeur_cm': _largeurCtrl.text.isNotEmpty ? int.tryParse(_largeurCtrl.text) : null,
      'hauteur_cm': _hauteurCtrl.text.isNotEmpty ? int.tryParse(_hauteurCtrl.text) : null,
      'description': _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      'est_fragile': _estFragile,
      'cout_prevu': _coutCtrl.text.isNotEmpty ? double.tryParse(_coutCtrl.text) : null,
    };
    context.read<AdminBloc>().add(CreateColisRequested(colisData));
  }

  void _showSuccessDialog(String numeroSuivi) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 60),
          ),
          const SizedBox(height: 16),
          Text('Colis Enregistré !', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Numéro de suivi :', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
            child: Text(numeroSuivi, style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.primary, letterSpacing: 2)),
          ),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.close, size: 18),
                label: const Text('Fermer'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: () { Navigator.pop(ctx); Navigator.pop(context); },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.picture_as_pdf, color: Colors.white, size: 18),
                label: const Text('Reçu PDF', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () async {
                  Navigator.pop(ctx);
                  await PdfService.generateAndShareReceipt(
                    numeroSuivi: numeroSuivi,
                    colisData: {
                      'expediteur_nom': _expNomCtrl.text,
                      'expediteur_telephone': _expTelCtrl.text,
                      'expediteur_email': _expEmailCtrl.text,
                      'destinataire_nom': _destNomCtrl.text,
                      'destinataire_telephone': _destTelCtrl.text,
                      'destinataire_email': _destEmailCtrl.text,
                      'type_contenu': _typeContenu,
                      'poids_kg': _poidsCtrl.text,
                      'longueur_cm': _longueurCtrl.text,
                      'largeur_cm': _largeurCtrl.text,
                      'hauteur_cm': _hauteurCtrl.text,
                      'description': _descCtrl.text,
                      'est_fragile': _estFragile,
                      'cout_prevu': _coutCtrl.text,
                    },
                    paysDepart: _paysDepartNom,
                    paysDestination: _paysDestNom,
                  );
                  if (mounted) Navigator.pop(context);
                },
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = ['Expéditeur', 'Destinataire', 'Le Colis', 'Récap & Prix'];
    final stepIcons = [Icons.send_rounded, Icons.person_pin_rounded, Icons.inventory_2_rounded, Icons.receipt_long_rounded];
    final stepColors = [AppColors.primary, AppColors.secondary, const Color(0xFF7B4FBE), const Color(0xFF2E7D32)];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Nouveau Colis', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: BlocConsumer<AdminBloc, AdminState>(
        listener: (context, state) {
          if (state is AdminDashboardLoaded || state is AdminColisListLoaded) {
            final pays = state is AdminDashboardLoaded ? state.pays : (state as AdminColisListLoaded).pays;
            setState(() => _pays = pays);
          }
          if (state is AdminActionSuccess) {
            final tracking = state.extraData ?? '';
            _showSuccessDialog(tracking);
          } else if (state is AdminError) {
            _showError(state.message);
          }
        },
        builder: (context, state) {
          final isLoading = state is AdminLoading;

          return Column(
            children: [
              // ── Step indicator ──
              Container(
                color: AppColors.primaryDark,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Row(
                  children: List.generate(steps.length, (i) {
                    final isActive = i == _currentStep;
                    final isDone = i < _currentStep;
                    final color = stepColors[i];
                    return Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: isDone ? () { setState(() => _currentStep = i); _pageCtrl.jumpToPage(i); } : null,
                              child: Column(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 40, height: 40,
                                    decoration: BoxDecoration(
                                      color: isDone ? color : (isActive ? Colors.white : Colors.white.withOpacity(0.2)),
                                      shape: BoxShape.circle,
                                      boxShadow: isActive ? [BoxShadow(color: Colors.white.withOpacity(0.3), blurRadius: 8)] : [],
                                    ),
                                    child: Center(
                                      child: isDone
                                          ? Icon(Icons.check_rounded, color: Colors.white, size: 20)
                                          : Icon(stepIcons[i], size: 20, color: isActive ? color : Colors.white.withOpacity(0.5)),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(steps[i], style: TextStyle(color: isActive ? Colors.white : Colors.white54, fontSize: 10, fontWeight: isActive ? FontWeight.bold : FontWeight.normal), textAlign: TextAlign.center),
                                ],
                              ),
                            ),
                          ),
                          if (i < steps.length - 1)
                            Container(height: 2, width: 16, color: i < _currentStep ? stepColors[i] : Colors.white.withOpacity(0.2)),
                        ],
                      ),
                    );
                  }),
                ),
              ),

              // ── Pages ──
              Expanded(
                child: PageView(
                  controller: _pageCtrl,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildExpediteur(),
                    _buildDestinataire(),
                    _buildColis(),
                    _buildRecap(),
                  ],
                ),
              ),

              // ── Navigation buttons ──
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                color: Colors.white,
                child: Row(
                  children: [
                    if (_currentStep > 0)
                      Expanded(
                        flex: 1,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: const Text('Retour'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: _prevStep,
                        ),
                      ),
                    if (_currentStep > 0) const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        icon: isLoading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : Icon(_currentStep == 3 ? Icons.check_circle_rounded : Icons.arrow_forward_rounded, color: Colors.white),
                        label: Text(
                          isLoading ? 'Enregistrement...' : (_currentStep == 3 ? 'ENREGISTRER LE COLIS' : 'Suivant'),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: stepColors[_currentStep],
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 4,
                        ),
                        onPressed: isLoading ? null : _nextStep,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ═══════════════════════════ ÉTAPE 1 ═══════════════════════════
  Widget _buildExpediteur() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _stepTitle('📤 Qui envoie le colis ?', 'L\'expéditeur est la personne qui dépose le colis.', AppColors.primary),
        const SizedBox(height: 20),
        _field(_expNomCtrl, 'Nom complet *', Icons.person_outline, TextInputType.name),
        const SizedBox(height: 14),
        _field(_expTelCtrl, 'Téléphone *', Icons.phone_outlined, TextInputType.phone),
        const SizedBox(height: 14),
        _field(_expEmailCtrl, 'Email (optionnel)', Icons.email_outlined, TextInputType.emailAddress),
        const SizedBox(height: 14),
        _paysDropdown('Pays de départ *', _paysDepartId, (val, nom) => setState(() { _paysDepartId = val; _paysDepartNom = nom; }), AppColors.primary),
      ]),
    );
  }

  // ═══════════════════════════ ÉTAPE 2 ═══════════════════════════
  Widget _buildDestinataire() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _stepTitle('📥 Qui reçoit le colis ?', 'La personne qui attend le colis à destination.', AppColors.secondary),
        const SizedBox(height: 20),
        _field(_destNomCtrl, 'Nom complet *', Icons.person_pin_rounded, TextInputType.name),
        const SizedBox(height: 14),
        _field(_destTelCtrl, 'Téléphone *', Icons.phone_outlined, TextInputType.phone),
        const SizedBox(height: 14),
        _field(_destEmailCtrl, 'Email (optionnel)', Icons.email_outlined, TextInputType.emailAddress),
        const SizedBox(height: 14),
        _paysDropdown('Pays de destination *', _paysDestId, (val, nom) => setState(() { _paysDestId = val; _paysDestNom = nom; }), AppColors.secondary),
      ]),
    );
  }

  // ═══════════════════════════ ÉTAPE 3 ═══════════════════════════
  Widget _buildColis() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _stepTitle('📦 Que contient le colis ?', 'Ces informations aident à la manutention.', const Color(0xFF7B4FBE)),
        const SizedBox(height: 20),

        Text('Type de contenu', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 15)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: _typesContenu.map((t) {
            final isSelected = _typeContenu == t['label'];
            return GestureDetector(
              onTap: () => setState(() => _typeContenu = t['label'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF7B4FBE) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isSelected ? const Color(0xFF7B4FBE) : Colors.grey.shade200),
                  boxShadow: isSelected ? [const BoxShadow(color: Color(0x4D7B4FBE), blurRadius: 8, offset: Offset(0, 3))] : [],
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(t['icon'] as String, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 6),
                  Text(t['label'] as String, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600)),
                ]),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 20),
        _field(_poidsCtrl, 'Poids (kg) *', Icons.monitor_weight_outlined, TextInputType.number),
        const SizedBox(height: 14),

        Text('Dimensions (cm) — optionnel', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 15)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _field(_longueurCtrl, 'Longueur', Icons.straighten, TextInputType.number)),
          const SizedBox(width: 8),
          Expanded(child: _field(_largeurCtrl, 'Largeur', Icons.straighten, TextInputType.number)),
          const SizedBox(width: 8),
          Expanded(child: _field(_hauteurCtrl, 'Hauteur', Icons.height, TextInputType.number)),
        ]),
        const SizedBox(height: 14),

        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade200)),
          child: SwitchListTile(
            title: const Text('Colis Fragile', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Manipulation délicate requise', style: TextStyle(fontSize: 12)),
            secondary: const Text('⚠️', style: TextStyle(fontSize: 24)),
            activeColor: AppColors.error,
            value: _estFragile,
            onChanged: (val) => setState(() => _estFragile = val),
          ),
        ),
        const SizedBox(height: 14),

        TextField(
          controller: _descCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Notes / Description (optionnel)',
            hintText: 'Ex: cadeau, urgent, valeur déclarée...',
            filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
          ),
        ),
      ]),
    );
  }

  // ═══════════════════════════ ÉTAPE 4 ═══════════════════════════
  Widget _buildRecap() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _stepTitle('✅ Vérification & Prix', 'Vérifiez les informations avant d\'enregistrer.', const Color(0xFF2E7D32)),
        const SizedBox(height: 20),

        _recapCard('📤 Expéditeur', [
          _recapRow('Nom', _expNomCtrl.text),
          _recapRow('Téléphone', _expTelCtrl.text),
          _recapRow('Pays de départ', _paysDepartNom),
        ], AppColors.primary),
        const SizedBox(height: 12),
        _recapCard('📥 Destinataire', [
          _recapRow('Nom', _destNomCtrl.text),
          _recapRow('Téléphone', _destTelCtrl.text),
          _recapRow('Pays de destination', _paysDestNom),
        ], AppColors.secondary),
        const SizedBox(height: 12),
        _recapCard('📦 Colis', [
          _recapRow('Type', _typeContenu),
          _recapRow('Poids', '${_poidsCtrl.text} kg'),
          _recapRow('Fragile', _estFragile ? 'OUI ⚠️' : 'Non'),
          if (_descCtrl.text.isNotEmpty) _recapRow('Notes', _descCtrl.text),
        ], const Color(0xFF7B4FBE)),
        const SizedBox(height: 20),

        Text('Coût prévu', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 15)),
        const SizedBox(height: 10),
        _field(_coutCtrl, 'Montant en Euro (€)', Icons.euro_rounded, TextInputType.number),
        const SizedBox(height: 8),
        Text('Vous pourrez ajuster le coût réel plus tard.', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ]),
    );
  }

  // ═══════════════════ HELPERS ═══════════════════
  Widget _stepTitle(String title, String subtitle, Color color) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
      const SizedBox(height: 6),
      Text(subtitle, style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      const SizedBox(height: 2),
      Container(height: 3, width: 60, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
    ]);
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon, TextInputType type) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _paysDropdown(String hint, int? value, Function(int, String) onChanged, Color color) {
    return DropdownButtonFormField<int>(
      value: value,
      isExpanded: true,
      hint: Row(children: [
        Icon(Icons.place_outlined, color: color, size: 18),
        const SizedBox(width: 8),
        Text(hint, style: TextStyle(color: Colors.grey.shade500)),
      ]),
      items: _pays.map((p) => DropdownMenuItem<int>(
        value: p['id'] as int,
        child: Row(children: [
          Icon(Icons.place, size: 16, color: color),
          const SizedBox(width: 8),
          Text(p['nom_pays'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500)),
        ]),
      )).toList(),
      onChanged: (val) {
        if (val != null) {
          final nom = _pays.firstWhere((p) => p['id'] == val)['nom_pays'] as String;
          onChanged(val, nom);
        }
      },
      decoration: InputDecoration(
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: color, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _recapCard(String title, List<Widget> rows, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14, color: color)),
        const Divider(height: 16),
        ...rows,
      ]),
    );
  }

  Widget _recapRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        SizedBox(width: 110, child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13))),
        Expanded(child: Text(value.isEmpty ? '—' : value, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontSize: 13), overflow: TextOverflow.ellipsis)),
      ]),
    );
  }
}
