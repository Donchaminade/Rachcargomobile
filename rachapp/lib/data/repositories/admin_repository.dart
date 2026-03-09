import '../../core/network/api_constants.dart';
import '../../core/network/api_service.dart';

class AdminRepository {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getDashboardStats() async {
    final response = await _apiService.get(ApiConstants.dashboard);
    return Map<String, dynamic>.from(response['data']);
  }

  Future<List<Map<String, dynamic>>> getPays() async {
    final response = await _apiService.get(ApiConstants.pays);
    return List<Map<String, dynamic>>.from(response['data']);
  }

  Future<List<Map<String, dynamic>>> getColisList({String? search}) async {
    final url = search != null && search.isNotEmpty
        ? '${ApiConstants.colisList}?q=${Uri.encodeQueryComponent(search)}'
        : ApiConstants.colisList;
    final response = await _apiService.get(url);
    return List<Map<String, dynamic>>.from(response['data']);
  }

  Future<Map<String, dynamic>> getColisDetail(int id) async {
    final response = await _apiService.get(ApiConstants.colisDetail(id));
    return Map<String, dynamic>.from(response['data']);
  }

  Future<void> updateColisStatut({
    required int colisId,
    required String nouveauStatut,
    required int paysEtapeId,
    String? note,
  }) async {
    await _apiService.put(ApiConstants.updateColisStatut(colisId), {
      'nouveau_statut': nouveauStatut,
      'pays_etape_id': paysEtapeId,
      if (note != null && note.isNotEmpty) 'note': note,
    });
  }

  Future<void> addEtape({
    required int colisId,
    required int paysEtapeId,
    required String description,
  }) async {
    await _apiService.post(ApiConstants.addEtape(colisId), {
      'pays_etape_id': paysEtapeId,
      'description': description,
    });
  }

  Future<String> createColis(Map<String, dynamic> colisData) async {
    final response = await _apiService.post(ApiConstants.createColis, colisData);
    return response['data']['numero_suivi'];
  }

  Future<int> bulkUpdateStatus({
    required int paysDestinationId,
    required int paysRelaisActuelId,
    required String nouveauStatut,
    required int nouveauPaysEtapeId,
  }) async {
    final response = await _apiService.put(ApiConstants.bulkUpdate, {
      'pays_destination_id': paysDestinationId,
      'pays_relais_actuel_id': paysRelaisActuelId,
      'nouveau_statut': nouveauStatut,
      'nouveau_pays_etape_id': nouveauPaysEtapeId,
    });
    return response['data']['colis_mis_a_jour'];
  }

  Future<List<Map<String, dynamic>>> getUtilisateurs() async {
    final response = await _apiService.get(ApiConstants.utilisateurs);
    return List<Map<String, dynamic>>.from(response['data']);
  }

  Future<Map<String, dynamic>> getUtilisateurDetail(int id) async {
    final response = await _apiService.get(ApiConstants.utilisateurDetail(id));
    return Map<String, dynamic>.from(response['data']);
  }

  Future<void> updateUtilisateur(int id, Map<String, dynamic> data) async {
    await _apiService.put(ApiConstants.updateUtilisateur(id), data);
  }

  Future<void> deleteUtilisateur(int id) async {
    await _apiService.delete(ApiConstants.deleteUtilisateur(id));
  }

  Future<void> createUtilisateur({
    required String nom,
    required String email,
    required String motDePasse,
    required String role,
    String? telephone,
  }) async {
    await _apiService.post(ApiConstants.createUtilisateur, {
      'nom': nom,
      'email': email,
      'mot_de_passe': motDePasse,
      'role': role,
      if (telephone != null) 'telephone': telephone,
    });
  }
}
