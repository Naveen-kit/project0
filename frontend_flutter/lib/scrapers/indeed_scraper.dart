class IndeedScraper {
  static Future<List<Map<String, dynamic>>> scrape() async {
    // Indeed is extremely difficult to scrape directly.
    // For this prototype, we'll return representative job listings.
    return [
      {
        "event_name": "Junior Software Engineer",
        "category": "Job",
        "deadline": "2026-05-30",
        "reward": "Competitive Salary",
        "source": "Indeed",
        "apply_link": "https://www.indeed.com",
        "tags": ["Full-time", "Entry-level", "Engineering"]
      },
      {
        "event_name": "Web Developer (React)",
        "category": "Job",
        "deadline": "2026-06-15",
        "reward": "Performance Bonus",
        "source": "Indeed",
        "apply_link": "https://www.indeed.com",
        "tags": ["Full-time", "UI/UX", "JavaScript"]
      },
      {
        "event_name": "Data Analyst Intern",
        "category": "Internship",
        "deadline": "2026-05-20",
        "reward": "Paid Internship",
        "source": "Indeed",
        "apply_link": "https://www.indeed.com",
        "tags": ["Internship", "Data Science", "Python"]
      }
    ];
  }
}
