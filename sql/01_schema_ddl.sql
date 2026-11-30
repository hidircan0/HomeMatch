-- HomeMatch PostgreSQL schema, aligned with Alembic revisions 0001–0003.
SET client_encoding = 'UTF8';
BEGIN;

CREATE TABLE users (
  user_id UUID PRIMARY KEY,
  email VARCHAR(320) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  display_name VARCHAR(80) NOT NULL,
  intro TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ix_users_email ON users(email);

CREATE TABLE roommate_posts (
  post_id UUID PRIMARY KEY,
  author_user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
  post_type VARCHAR(32) NOT NULL CHECK (post_type IN ('looking_for_room', 'looking_for_roommate')),
  title VARCHAR(120) NOT NULL,
  description TEXT NOT NULL,
  city VARCHAR(80) NOT NULL,
  district VARCHAR(80) NOT NULL,
  available_from DATE NOT NULL,
  monthly_budget NUMERIC(10,2),
  monthly_share NUMERIC(10,2),
  room_type VARCHAR(20),
  total_roommates INTEGER,
  utilities_note VARCHAR(300) NOT NULL DEFAULT '',
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ix_roommate_posts_author_user_id ON roommate_posts(author_user_id);
CREATE INDEX ix_roommate_posts_post_type ON roommate_posts(post_type);
CREATE INDEX ix_roommate_posts_city ON roommate_posts(city);
CREATE INDEX ix_roommate_posts_district ON roommate_posts(district);
CREATE INDEX ix_roommate_posts_is_active ON roommate_posts(is_active);

CREATE TABLE seeker_lifestyles (
  post_id UUID PRIMARY KEY REFERENCES roommate_posts(post_id) ON DELETE CASCADE,
  smokes BOOLEAN NOT NULL,
  has_pets BOOLEAN NOT NULL,
  sleep_schedule VARCHAR(16) NOT NULL CHECK (sleep_schedule IN ('early','night_owl','flexible')),
  cleanliness VARCHAR(16) NOT NULL CHECK (cleanliness IN ('tidy','average','relaxed')),
  guest_frequency VARCHAR(16) NOT NULL CHECK (guest_frequency IN ('rare','sometimes','often'))
);
CREATE TABLE household_rules (
  post_id UUID PRIMARY KEY REFERENCES roommate_posts(post_id) ON DELETE CASCADE,
  smoking_allowed BOOLEAN NOT NULL,
  pets_allowed BOOLEAN NOT NULL,
  sleep_schedule VARCHAR(16) NOT NULL CHECK (sleep_schedule IN ('early','night_owl','flexible')),
  cleanliness VARCHAR(16) NOT NULL CHECK (cleanliness IN ('tidy','average','relaxed')),
  guest_frequency VARCHAR(16) NOT NULL CHECK (guest_frequency IN ('rare','sometimes','often'))
);

CREATE FUNCTION enforce_post_preference_subtype() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE target_post_id UUID; target_type VARCHAR(32); has_seeker BOOLEAN; has_household BOOLEAN;
BEGIN
  IF TG_OP = 'DELETE' THEN target_post_id := OLD.post_id; ELSE target_post_id := NEW.post_id; END IF;
  SELECT post_type INTO target_type FROM roommate_posts WHERE post_id = target_post_id;
  IF NOT FOUND THEN RETURN NULL; END IF;
  SELECT EXISTS(SELECT 1 FROM seeker_lifestyles WHERE post_id = target_post_id),
         EXISTS(SELECT 1 FROM household_rules WHERE post_id = target_post_id)
    INTO has_seeker, has_household;
  IF target_type = 'looking_for_room' AND (NOT has_seeker OR has_household) THEN
    RAISE EXCEPTION 'seeker post requires seeker_lifestyles only';
  ELSIF target_type = 'looking_for_roommate' AND (has_seeker OR NOT has_household) THEN
    RAISE EXCEPTION 'roommate offer requires household_rules only';
  END IF;
  RETURN NULL;
END;
$$;
CREATE CONSTRAINT TRIGGER ct_post_preference_from_post
  AFTER INSERT OR UPDATE OF post_type ON roommate_posts DEFERRABLE INITIALLY DEFERRED
  FOR EACH ROW EXECUTE FUNCTION enforce_post_preference_subtype();
CREATE CONSTRAINT TRIGGER ct_post_preference_from_seeker
  AFTER INSERT OR UPDATE OR DELETE ON seeker_lifestyles DEFERRABLE INITIALLY DEFERRED
  FOR EACH ROW EXECUTE FUNCTION enforce_post_preference_subtype();
CREATE CONSTRAINT TRIGGER ct_post_preference_from_household
  AFTER INSERT OR UPDATE OR DELETE ON household_rules DEFERRABLE INITIALLY DEFERRED
  FOR EACH ROW EXECUTE FUNCTION enforce_post_preference_subtype();

CREATE TABLE post_images (
  image_id UUID PRIMARY KEY,
  post_id UUID NOT NULL REFERENCES roommate_posts(post_id) ON DELETE CASCADE,
  object_key VARCHAR(500) NOT NULL UNIQUE,
  content_type VARCHAR(80) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ix_post_images_post_id ON post_images(post_id);

CREATE TABLE favorites (
  favorite_id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
  post_id UUID NOT NULL REFERENCES roommate_posts(post_id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT uq_favorite_user_post UNIQUE(user_id, post_id)
);
CREATE INDEX ix_favorites_user_id ON favorites(user_id);
CREATE INDEX ix_favorites_post_id ON favorites(post_id);

CREATE TABLE conversations (
  conversation_id UUID PRIMARY KEY,
  post_id UUID NOT NULL REFERENCES roommate_posts(post_id) ON DELETE CASCADE,
  starter_user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT uq_conversation_post_starter UNIQUE(post_id, starter_user_id)
);
CREATE INDEX ix_conversations_post_id ON conversations(post_id);
CREATE INDEX ix_conversations_starter_user_id ON conversations(starter_user_id);

CREATE TABLE messages (
  message_id UUID PRIMARY KEY,
  conversation_id UUID NOT NULL REFERENCES conversations(conversation_id) ON DELETE CASCADE,
  sender_user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
  body TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ix_messages_conversation_id ON messages(conversation_id);
CREATE INDEX ix_messages_sender_user_id ON messages(sender_user_id);

-- Steve Conger style dynamic reporting: all figures are computed at read time.
CREATE VIEW vw_listing_analytics AS
SELECT city, district, post_type,
       COUNT(*) AS active_listing_count,
       ROUND(AVG(COALESCE(monthly_share, monthly_budget)), 2) AS average_monthly_amount,
       MIN(COALESCE(monthly_share, monthly_budget)) AS minimum_monthly_amount,
       MAX(COALESCE(monthly_share, monthly_budget)) AS maximum_monthly_amount
FROM roommate_posts
WHERE is_active = TRUE
GROUP BY city, district, post_type;

CREATE VIEW vw_platform_kpis AS
SELECT COUNT(*) FILTER (WHERE is_active) AS active_listing_count,
       COUNT(*) FILTER (WHERE is_active AND post_type = 'looking_for_room') AS seeker_listing_count,
       COUNT(*) FILTER (WHERE is_active AND post_type = 'looking_for_roommate') AS offer_listing_count,
       COUNT(DISTINCT city) FILTER (WHERE is_active) AS active_city_count,
       ROUND(AVG(COALESCE(monthly_share, monthly_budget)) FILTER (WHERE is_active), 2) AS average_monthly_amount
FROM roommate_posts;
COMMIT;
