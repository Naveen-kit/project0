from fastapi import APIRouter, Query
from database import collection, users_collection
from services.recommender import recommend
from typing import Dict, Any, Optional

router = APIRouter()

@router.get("/recommend")
def recommend_api(email: Optional[str] = Query(None)):
    data = list(collection.find({}, {"_id": 0}))
    
    # Fetch user profile if email provided
    user_profile = {}
    if email:
        user_profile = users_collection.find_one({"email": email}, {"_id": 0}) or {}
    
    return recommend(user_profile, data)
