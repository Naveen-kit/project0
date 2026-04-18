def recommend(user, data):
    result = []

    for d in data:
        score = 0
        
        # 1. Match Passion (Keywords in title/tags)
        passion = user.get("passion", "").lower()
        title = d.get("event_name", "").lower()
        tags = [t.lower() for t in d.get("tags", [])]
        
        if passion and (passion in title or any(passion in t for t in tags)):
            score += 10
            
        # 2. Match Department/Major
        dept = user.get("department", "").lower()
        if dept and (dept in title or any(dept in t for t in tags)):
            score += 5
            
        # 3. Match Study Year (Eligibility)
        # Higher score for internships if user is in 2nd/3rd/4th year
        category = d.get("category", "")
        year = user.get("study_year", 1)
        if category == "Internship" and year >= 2:
            score += 5
            
        # 4. Check skills (Original logic)
        user_skills = user.get("skills", []) # Legacy or future addition
        if any(skill.lower() in [t.lower() for t in tags] for skill in user_skills):
            score += 5

        # 5. Reward (Original logic)
        reward = d.get("reward", "")
        if "Cash" in reward:
            score += 2

        result.append((score, d))

    # Sort by score descending
    return [x[1] for x in sorted(result, key=lambda x: x[0], reverse=True)]
