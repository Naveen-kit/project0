import httpx

def scrape_indeed():
    # Indeed is extremely difficult to scrape directly without being blocked.
    # In a production environment, you would use an API like SerpApi or a headless browser with proxy rotation.
    # For this prototype, we'll return a few representative job listings to demonstrate the multi-source capability.
    
    print("Scraping Indeed (Simulation)...")
    data = [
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
    ]
    return data
