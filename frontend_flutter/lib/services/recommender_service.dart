class RecommenderService {
  static List<Map<String, dynamic>> recommend(Map<String, dynamic> user, List<Map<String, dynamic>> data) {
    List<MapEntry<int, Map<String, dynamic>>> results = [];

    for (var d in data) {
      int score = 0;

      // 1. Match Passion
      String passion = user["passion"]?.toString().toLowerCase() ?? "";
      String title = d["event_name"]?.toString().toLowerCase() ?? "";
      List<String> tags = (d["tags"] as List? ?? []).map((t) => t.toString().toLowerCase()).toList();

      if (passion.isNotEmpty && (title.contains(passion) || tags.any((t) => t.contains(passion)))) {
        score += 10;
      }

      // 2. Match Department
      String dept = user["department"]?.toString().toLowerCase() ?? "";
      if (dept.isNotEmpty && (title.contains(dept) || tags.any((t) => t.contains(dept)))) {
        score += 5;
      }

      // 3. Study Year
      String category = d["category"]?.toString() ?? "";
      int year = user["study_year"] is int ? user["study_year"] : int.tryParse(user["study_year"]?.toString() ?? "1") ?? 1;
      if (category == "Internship" && year >= 2) {
        score += 5;
      }

      // 4. Reward
      String reward = d["reward"]?.toString() ?? "";
      if (reward.contains("Cash")) {
        score += 2;
      }

      results.add(MapEntry(score, d));
    }

    // Sort by score descending
    results.sort((a, b) => b.key.compareTo(a.key));

    return results.map((e) => e.value).toList();
  }
}
