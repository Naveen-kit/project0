from pymongo import MongoClient
import os

# Use environment variable for MongoDB URL to support Docker
MONGO_URL = os.getenv("MONGO_URL", "mongodb://localhost:27018")
client = MongoClient(MONGO_URL)
db = client["opportunity_pulse"]

collection = db["opportunities"]
users_collection = db["users"]
