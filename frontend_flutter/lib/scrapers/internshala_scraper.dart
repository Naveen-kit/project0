import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;

class InternshalaScraper {
  static Future<List<Map<String, dynamic>>> scrape() async {
    const url = "https://internshala.com/internships/computer-science-internship";

    
    
    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        final document = parse(response.body);
        final cards = document.querySelectorAll(".individual_internship");
        
        List<Map<String, dynamic>> data = [];
        for (var c in cards) {
          try {
            final title = c.querySelector(".job-internship-name")?.text.trim() ?? "No Title";
            final company = c.querySelector(".company-name")?.text.trim() ?? "No Company";
            
            final linkElem = c.querySelector("a.view_detail_button");
            final link = linkElem != null ? "https://internshala.com${linkElem.attributes['href']}" : "https://internshala.com";
            
            final stipend = c.querySelector(".stipend")?.text.trim() ?? "Unpaid";
            
            data.add({
              "event_name": "$title at $company",
              "category": "Internship",
              "deadline": "Check website",
              "reward": "Stipend: $stipend",
              "source": "Internshala",
              "apply_link": link,
              "tags": ["Internship", "Tech"]
            });
          } catch (e) {
            continue;
          }
        }
        return data;
      }
    } catch (e) {
      print("Internshala Scraping Error: $e");
    }
    return [];
  }
}
