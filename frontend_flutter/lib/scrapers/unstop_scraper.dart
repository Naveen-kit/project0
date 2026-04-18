import 'dart:convert';
import 'package:http/http.dart' as http;

class UnstopScraper {
  static Future<List<Map<String, dynamic>>> scrape() async {
    const url = "https://unstop.com/api/public/opportunity/search-result?opportunity_type=hackathons&per_page=15&page=1";
    
    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        final items = result["data"]?["data"] as List? ?? [];
        
        return items.map((item) {
          final tags = (item["required_skills"] as List? ?? [])
              .map((s) => s["skill"]?.toString())
              .where((s) => s != null)
              .cast<String>()
              .toList();

          String reward = "Certificate";
          final prizes = item["prizes"] as List? ?? [];
          if (prizes.isNotEmpty) {
            final cashPrizes = prizes
                .map((p) => p["cash"])
                .where((c) => c != null)
                .cast<num>()
                .toList();
            if (cashPrizes.isNotEmpty) {
              reward = "Cash: ${cashPrizes.reduce((a, b) => a > b ? a : b)}";
            }
          }

          return {
            "event_name": item["title"]?.toString() ?? "No Title",
            "category": "Hackathon",
            "deadline": (item["end_date"]?.toString() ?? "2026-12-30").substring(0, 10),
            "reward": reward,
            "source": "Unstop",
            "apply_link": item["seo_url"]?.toString() ?? "https://unstop.com",
            "tags": tags.isEmpty ? ["Hackathon"] : tags,
          };
        }).toList();
      }
    } catch (e) {
      print("Unstop Scraping Error: $e");
    }
    return [];
  }
}
