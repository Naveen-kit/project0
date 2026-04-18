from apscheduler.schedulers.background import BackgroundScheduler
from scrapers.unstop import scrape_unstop
from scrapers.internshala import scrape_internshala
from scrapers.indeed import scrape_indeed
from database import collection
from services.dedup import is_duplicate

def job():
    print("Starting master scraping job...")
    
    # Run all scrapers
    all_new_data = []
    all_new_data.extend(scrape_unstop())
    all_new_data.extend(scrape_internshala())
    all_new_data.extend(scrape_indeed())
    
    existing = list(collection.find({}, {"_id": 0}))

    new_count = 0
    for item in all_new_data:
        if not is_duplicate(item, existing):
            collection.insert_one(item)
            new_count += 1
    print(f"Master scraping job completed. Added {new_count} new items across all sources.")

def start_scheduler():
    scheduler = BackgroundScheduler()
    scheduler.add_job(job, "interval", hours=4)
    scheduler.start()
    print("Scheduler started.")
