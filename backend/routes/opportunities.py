from fastapi import APIRouter
from database import collection

router = APIRouter()

@router.get("/opportunities")
def get_all():
    return list(collection.find({}, {"_id": 0}))
