"""Align roommate_posts constraints and defaults with sql/01_schema_ddl.sql.

Adds the post-type CHECK, a CHECK tying each post type to its amount column,
the server defaults for is_active and utilities_note, and renames the three
foreign keys still named after the pre-0002 column names.

Revision ID: 0004_align_post_constraints
Revises: 0003_reporting_views
"""

from alembic import op
import sqlalchemy as sa

revision = "0004_align_post_constraints"
down_revision = "0003_reporting_views"
branch_labels = None
depends_on = None

POST_TYPE_CHECK = "post_type IN ('looking_for_room', 'looking_for_roommate')"
POST_AMOUNT_CHECK = (
    "(post_type = 'looking_for_room' AND monthly_budget IS NOT NULL AND monthly_share IS NULL)"
    " OR (post_type = 'looking_for_roommate' AND monthly_share IS NOT NULL AND monthly_budget IS NULL)"
)


FK_RENAMES = (
    ("roommate_posts", "roommate_posts_author_id_fkey", "roommate_posts_author_user_id_fkey"),
    ("conversations", "conversations_starter_id_fkey", "conversations_starter_user_id_fkey"),
    ("messages", "messages_sender_id_fkey", "messages_sender_user_id_fkey"),
)


def upgrade() -> None:
    for table, old_name, new_name in FK_RENAMES:
        op.execute(f'ALTER TABLE {table} RENAME CONSTRAINT "{old_name}" TO "{new_name}"')
    op.create_check_constraint("ck_post_type", "roommate_posts", POST_TYPE_CHECK)
    op.create_check_constraint("ck_post_amount_matches_type", "roommate_posts", POST_AMOUNT_CHECK)
    op.alter_column("roommate_posts", "is_active", server_default=sa.text("true"))
    op.alter_column("roommate_posts", "utilities_note", server_default=sa.text("''"))


def downgrade() -> None:
    op.alter_column("roommate_posts", "utilities_note", server_default=None)
    op.alter_column("roommate_posts", "is_active", server_default=None)
    op.drop_constraint("ck_post_amount_matches_type", "roommate_posts", type_="check")
    op.drop_constraint("ck_post_type", "roommate_posts", type_="check")
    for table, old_name, new_name in FK_RENAMES:
        op.execute(f'ALTER TABLE {table} RENAME CONSTRAINT "{new_name}" TO "{old_name}"')
