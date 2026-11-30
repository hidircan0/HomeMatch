from fastapi import APIRouter, Depends
from sqlalchemy import text
from sqlalchemy.orm import Session

from database import get_db

router = APIRouter(prefix="/analytics", tags=["analytics"])


@router.get("/dashboard")
def dashboard(db: Session = Depends(get_db)):
    """Read live KPIs and city/type summaries from PostgreSQL reporting views."""
    summary = db.execute(text("SELECT * FROM vw_platform_kpis")).mappings().one()
    listings = db.execute(text("""
        SELECT city, district, post_type, active_listing_count,
               average_monthly_amount, minimum_monthly_amount, maximum_monthly_amount
        FROM vw_listing_analytics
        ORDER BY active_listing_count DESC, city, district, post_type
    """)).mappings().all()
    return {
        "summary": dict(summary),
        "listings": [dict(row) for row in listings],
    }
