import httpx

def scrape_unstop():
    data = []
    url = "https://unstop.com/api/public/opportunity/search-result?opportunity_type=hackathons&per_page=15&page=1"
    
    try:
        print("Fetching data from Unstop API...")
        with httpx.Client(timeout=30.0) as client:
            response = client.get(url)
            response.raise_for_status()
            result = response.json()
            
            items = result.get("data", {}).get("data", [])
            print(f"Found {len(items)} items in API response.")
            
            for item in items:
                try:
                    title = item.get("title")
                    if not title:
                        continue
                        
                    # Extract tags/skills
                    tags = [s.get("skill") for s in item.get("required_skills", []) if s.get("skill")]
                    
                    # Extract reward
                    reward = "Certificate"
                    prizes = item.get("prizes", [])
                    if prizes:
                        cash_prizes = [p.get("cash") for p in prizes if p.get("cash")]
                        if cash_prizes:
                            reward = f"Cash: {max(cash_prizes)}"

                    data.append({
                        "event_name": title,
                        "category": "Hackathon",
                        "deadline": item.get("end_date", "2026-12-30")[:10],
                        "reward": reward,
                        "source": "Unstop",
                        "apply_link": item.get("seo_url", "https://unstop.com"),
                        "tags": tags if tags else ["Hackathon"]
                    })
                except Exception as e:
                    print(f"Error parsing item: {e}")
                    continue
                    
    except Exception as e:
        print(f"Error during API scraping: {e}")
        
    return data
