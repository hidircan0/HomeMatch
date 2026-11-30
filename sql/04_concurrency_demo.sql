-- PostgreSQL row-lock demonstration for favorite creation (approved DBMS variant).
-- Run with psql variables from the target database, e.g.:
-- psql -v ON_ERROR_STOP=1 -v post_id="$POST_ID" \
--   -v user_id="$USER_ID" -v favorite_id="$FAVORITE_ID" \
--   -f sql/04_concurrency_demo.sql
-- Find suitable UUIDs with SELECT post_id FROM roommate_posts WHERE is_active;
-- and SELECT user_id FROM users; then pass them in environment variables.
-- Session A holds the post row until COMMIT; a concurrent operation on the
-- same listing waits for the lock. The unique association key is a second guard.
BEGIN;
SELECT post_id
FROM roommate_posts
WHERE post_id = :'post_id'::uuid
  AND is_active = TRUE
FOR UPDATE;

INSERT INTO favorites (favorite_id, user_id, post_id)
VALUES (:'favorite_id'::uuid, :'user_id'::uuid, :'post_id'::uuid)
ON CONFLICT (user_id, post_id) DO NOTHING;
COMMIT;
