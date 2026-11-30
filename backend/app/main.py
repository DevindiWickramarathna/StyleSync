
from fastapi import FastAPI
from sqlalchemy import text
from app.database import engine


app = FastAPI(title="StyleSync API")

@app.get("/health")
def health():
    return {"status": "ok"}

@app.get("/products/count")
def get_product_count():
    with engine.connect() as connection:
        result = connection.execute(
            text("SELECT COUNT(*) from product")
        )
        product_count = result.scalar_one()
    return {"count": product_count}