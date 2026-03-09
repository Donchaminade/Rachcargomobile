class ApiConstants {
  static const String baseUrl = 'http://192.168.213.118:8000/api';

  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String tracking = '$baseUrl/colis/tracking';

  // Admin — Dashboard & Pays
  static const String createColis = '$baseUrl/admin/colis/create';
  static const String bulkUpdate = '$baseUrl/admin/colis/bulk_update';
  static const String dashboard = '$baseUrl/admin/dashboard';
  static const String pays = '$baseUrl/admin/pays';
  static const String colisList = '$baseUrl/admin/colis';

  // Admin — Colis individuel
  static String colisDetail(int id) => '$baseUrl/admin/colis/$id/detail';
  static String updateColisStatut(int id) => '$baseUrl/admin/colis/$id/statut';
  static String addEtape(int id) => '$baseUrl/admin/colis/$id/etape';

  // Admin — Utilisateurs
  static const String utilisateurs = '$baseUrl/admin/utilisateurs';
  static const String createUtilisateur = '$baseUrl/admin/utilisateurs/create';
  static String utilisateurDetail(int id) => '$baseUrl/admin/utilisateurs/$id';
  static String updateUtilisateur(int id) => '$baseUrl/admin/utilisateurs/$id';
  static String deleteUtilisateur(int id) => '$baseUrl/admin/utilisateurs/$id';
}
