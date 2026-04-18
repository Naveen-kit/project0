from playwright.sync_api import sync_playwright
from bs4 import BeautifulSoup

def scrape_internshala():
    data = []
    # Scraping a general set of engineering/tech internships
    url = "https://internshala.com/internships/computer-science-internship"
    
    try:
        print("Scraping Internshala...")
        with sync_playwright() as p:
            browser = p.chromium.launch(headless=True)
            page = browser.new_page()
            page.goto(url, wait_until="networkidle", timeout=60000)
            
            soup = BeautifulSoup(page.content(), "html.parser")
            cards = soup.select(".individual_internship")
            print(f"Found {len(cards)} cards on Internshala.")
            
            for c in cards:
                try:
                    title = c.select_one(".job-internship-name").text.strip()
                    company = c.select_one(".company-name").text.strip()
                    
                    # Internshala links are often relative
                    link_elem = c.select_one("a.view_detail_button")
                    link = "https://internshala.com" + link_elem['href'] if link_elem else "https://internshala.com"
                    
                    # Basic parsing for reward (stipend)
                    stipend = c.select_one(".stipend").text.strip() if c.select_one(".stipend") else "Unpaid"
                    
                    data.append({
                        "event_name": f"{title} at {company}",
                        "category": "Internship",
                        "deadline": "Check website",
                        "reward": f"Stipend: {stipend}",
                        "source": "Internshala",
                        "apply_link": link,
                        "tags": ["Internship", "Tech"]
                    })
                except Exception as e:
                    print(f"Error parsing Internshala card: {e}")
                    continue
            browser.close()
    except Exception as e:
        print(f"Error scraping Internshala: {e}")
        
    return data
