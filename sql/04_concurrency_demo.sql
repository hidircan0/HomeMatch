-- PostgreSQL row-lock demonstration for favorite creation (approved DBMS variant).
-- Run in a disposable/lab database. Session A holds the post row until COMMIT;
-- a concurrent favorite or delete for that same post must wait for this lock.
BEGIN;
SELECT post_id
FROM roommate_posts
WHERE post_id = '20000000-0000-4000-8000-000000000001'::uuid
  AND is_active = TRUE
FOR UPDATE;

-- Idempotent association insert; the unique key is a second integrity guard.
INSERT INTO favorites (favorite_id, user_id, post_id)
VALUES (
  '30000000-0000-4000-8000-000000000001'::uuid,
  '10000000-0000-4000-8000-000000000005'::uuid,
  '20000000-0000-4000-8000-000000000001'::uuid
)
ON CONFLICT (user_id, post_id) DO NOTHING;
COMMIT;
