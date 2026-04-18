from fastapi import FastAPI
from routes.opportunities import router as opp_router
from routes.recommend import router as rec_router
from routes.users import router as user_router
from workers.scheduler import start_scheduler

app = FastAPI()

app.include_router(opp_router)
app.include_router(rec_router)
app.include_router(user_router)

@app.on_event("startup")
def on_startup():
    start_scheduler()

@app.get("/")
def root():
    return {"message": "Opportunity Pulse Running"}
