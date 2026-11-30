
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

@app.get("/products")
def get_products():
    with engine.connect() as connection:
        result = connection.execute(
            text("""
                SELECT
                    p.product_id,
                    p.name,
                    s.name AS store_name,
                    p.product_url
                FROM product AS p
                JOIN store AS s
                    ON p.store_id = s.store_id
                ORDER BY p.product_id
                LIMIT 20
            """)
        )

        rows = result.mappings().all()
        products = [dict(row) for row in rows]

    return {"products": products}
