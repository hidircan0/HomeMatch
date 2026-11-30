"""Add dynamic Lab 3 analytics views.

Revision ID: 0003_reporting_views
Revises: 0002_normalize
"""

from alembic import op

revision = "0003_reporting_views"
down_revision = "0002_normalize"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("""
        CREATE VIEW vw_listing_analytics AS
        SELECT city, district, post_type,
               COUNT(*) AS active_listing_count,
               ROUND(AVG(COALESCE(monthly_share, monthly_budget)), 2) AS average_monthly_amount,
               MIN(COALESCE(monthly_share, monthly_budget)) AS minimum_monthly_amount,
               MAX(COALESCE(monthly_share, monthly_budget)) AS maximum_monthly_amount
        FROM roommate_posts
        WHERE is_active = TRUE
        GROUP BY city, district, post_type
    """)
    op.execute("""
        CREATE VIEW vw_platform_kpis AS
        SELECT COUNT(*) FILTER (WHERE is_active) AS active_listing_count,
               COUNT(*) FILTER (WHERE is_active AND post_type = 'looking_for_room') AS seeker_listing_count,
               COUNT(*) FILTER (WHERE is_active AND post_type = 'looking_for_roommate') AS offer_listing_count,
               COUNT(DISTINCT city) FILTER (WHERE is_active) AS active_city_count,
               ROUND(AVG(COALESCE(monthly_share, monthly_budget)) FILTER (WHERE is_active), 2) AS average_monthly_amount
        FROM roommate_posts
    """)


def downgrade() -> None:
    op.execute("DROP VIEW IF EXISTS vw_platform_kpis")
    op.execute("DROP VIEW IF EXISTS vw_listing_analytics")
