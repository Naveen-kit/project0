from fastapi import APIRouter, HTTPException
from database import users_collection
from models.user import UserProfile

router = APIRouter()

@router.post("/users")
async def save_profile(profile: UserProfile):
    # Update if exists, otherwise insert
    users_collection.update_one(
        {"email": profile.email},
        {"$set": profile.dict()},
        upsert=True
    )
    return {"message": "Profile saved successfully"}

@router.get("/users/{email}")
async def get_profile(email: str):
    user = users_collection.find_one({"email": email}, {"_id": 0})
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    return user
