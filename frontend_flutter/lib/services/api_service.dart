import '../scrapers/unstop_scraper.dart';
import '../scrapers/internshala_scraper.dart';
import '../scrapers/indeed_scraper.dart';
import 'recommender_service.dart';
import 'local_storage_service.dart';

class ApiService {
  // We keep the method signatures the same to minimize UI changes.

  static Future<List<dynamic>> fetchRecommendations(String email) async {
    try {
      // 1. Load Profile
      final profile = await LocalStorageService.fetchProfile(email);
      
      // 2. Run all scrapers concurrently
      final futures = [
        UnstopScraper.scrape(),
        InternshalaScraper.scrape(),
        IndeedScraper.scrape(),
      ];
      
      final results = await Future.wait(futures);
      final List<Map<String, dynamic>> allOpportunities = results.expand((x) => x).toList();
      
      // 3. Rank with Recommender
      final ranked = RecommenderService.recommend(profile, allOpportunities);
      
      return ranked;
    } catch (e) {
      throw Exception("Discovery Error: $e");
    }
  }

  static Future<void> saveProfile(Map<String, dynamic> profile) async {
    await LocalStorageService.saveProfile(profile);
  }

  static Future<Map<String, dynamic>> fetchProfile(String email) async {
    return await LocalStorageService.fetchProfile(email);
  }
}
