"""Add the read-only PII-masking view vw_users_masked.

Exposes user_id, display_name and a masked email (a***@domain.com); omits
password_hash and intro. LIMIT ALL keeps the view non-auto-updatable.

Revision ID: 0005_add_masked_users_view
Revises: 0004_align_post_constraints
"""

from alembic import op

revision = "0005_add_masked_users_view"
down_revision = "0004_align_post_constraints"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("""
        CREATE VIEW vw_users_masked AS
        SELECT user_id,
               display_name,
               left(email, 1) || '***' || substring(email FROM '@[^@]*$') AS email
        FROM users
        LIMIT ALL
    """)


def downgrade() -> None:
    op.execute("DROP VIEW IF EXISTS vw_users_masked")
