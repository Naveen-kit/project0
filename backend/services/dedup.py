from fuzzywuzzy import fuzz

def is_duplicate(new_item, existing_items):
    for item in existing_items:
        if fuzz.ratio(new_item["event_name"], item["event_name"]) > 90:
            return True
    return False
