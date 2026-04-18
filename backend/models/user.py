from pydantic import BaseModel, EmailStr
from typing import Optional

class UserProfile(BaseModel):
    email: EmailStr
    name: str
    passion: str  # e.g., "UI/UX", "Machine Learning"
    study_year: int  # 1, 2, 3, or 4
    degree: str  # e.g., "B.Tech", "B.Sc"
    department: str  # e.g., "Computer Science", "Information Technology"
