import '../../core/network/api_constants.dart';
import '../../core/network/api_service.dart';
import '../models/colis_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TrackingRepository {
  final ApiService _apiService = ApiService();

  Future<List<Colis>> trackColis(String query) async {
    final response = await _apiService.get('${ApiConstants.tracking}?q=$query');
    final List<dynamic> data = response['data'];
    
    // Save to recent history if searching by tracking number (simple naive check if it starts with COL)
    if (query.toUpperCase().startsWith('COL')) {
       _saveToHistory(query.toUpperCase());
    }

    return data.map((json) => Colis.fromJson(json)).toList();
  }

  Future<void> _saveToHistory(String trackingNumber) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList('tracking_history') ?? [];
    if (!history.contains(trackingNumber)) {
      history.insert(0, trackingNumber); // Add to top
      if (history.length > 5) history.removeLast(); // Keep max 5
      await prefs.setStringList('tracking_history', history);
    }
  }

  Future<List<String>> getTrackingHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('tracking_history') ?? [];
  }
}
