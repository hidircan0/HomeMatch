-- HomeMatch advanced PostgreSQL business queries (Lab 3).
-- Run after 01_schema_ddl.sql + 02_data_seed.sql, or after Alembic migrations.

-- Q1: Monthly supply and price position by city/type, ranked with window functions.
WITH monthly_supply AS (
  SELECT date_trunc('month', p.available_from)::date AS move_in_month,
         p.city, p.post_type, COUNT(*) AS listing_count,
         ROUND(AVG(COALESCE(p.monthly_share, p.monthly_budget)), 2) AS avg_amount
  FROM roommate_posts p
  WHERE p.is_active
  GROUP BY date_trunc('month', p.available_from)::date, p.city, p.post_type
)
SELECT move_in_month, city, post_type, listing_count, avg_amount,
       RANK() OVER (PARTITION BY move_in_month, post_type ORDER BY listing_count DESC) AS supply_rank,
       ROUND(avg_amount - AVG(avg_amount) OVER (PARTITION BY city), 2) AS delta_from_city_avg
FROM monthly_supply
ORDER BY move_in_month, post_type, supply_rank, city;

-- Q2: Candidate complementary matches by district and rent feasibility.
SELECT seeker.post_id AS seeker_post_id, seeker.title AS seeker_title,
       offer.post_id AS offer_post_id, offer.title AS offer_title,
       seeker.city, seeker.district,
       seeker.monthly_budget AS seeker_budget, offer.monthly_share AS requested_share,
       seeker.monthly_budget - offer.monthly_share AS remaining_budget,
       sl.has_pets, hr.pets_allowed, sl.sleep_schedule AS seeker_schedule,
       hr.sleep_schedule AS household_schedule
FROM roommate_posts seeker
JOIN seeker_lifestyles sl ON sl.post_id = seeker.post_id
JOIN roommate_posts offer
  ON offer.city = seeker.city AND offer.district = seeker.district
 AND offer.post_type = 'looking_for_roommate' AND offer.is_active
JOIN household_rules hr ON hr.post_id = offer.post_id
WHERE seeker.post_type = 'looking_for_room' AND seeker.is_active
  AND offer.monthly_share <= seeker.monthly_budget
  AND (NOT sl.has_pets OR hr.pets_allowed)
ORDER BY remaining_budget DESC, seeker.created_at DESC;

-- Q3: Engagement funnel using CTEs, outer joins, and grouped metrics.
WITH favorite_counts AS (
  SELECT post_id, COUNT(*) AS favorites FROM favorites GROUP BY post_id
), conversation_counts AS (
  SELECT post_id, COUNT(*) AS conversations FROM conversations GROUP BY post_id
), message_counts AS (
  SELECT c.post_id, COUNT(m.message_id) AS messages
  FROM conversations c LEFT JOIN messages m ON m.conversation_id = c.conversation_id
  GROUP BY c.post_id
)
SELECT p.city, p.post_type, COUNT(*) AS active_posts,
       SUM(COALESCE(f.favorites,0)) AS favorites,
       SUM(COALESCE(c.conversations,0)) AS conversations,
       SUM(COALESCE(m.messages,0)) AS messages,
       ROUND(AVG(COALESCE(f.favorites,0)),2) AS avg_favorites_per_post
FROM roommate_posts p
LEFT JOIN favorite_counts f ON f.post_id = p.post_id
LEFT JOIN conversation_counts c ON c.post_id = p.post_id
LEFT JOIN message_counts m ON m.post_id = p.post_id
WHERE p.is_active
GROUP BY p.city, p.post_type
ORDER BY conversations DESC, favorites DESC;

-- Q4: Member response activity with LAG and rolling seven-day window metrics.
WITH daily_messages AS (
  SELECT sender_user_id, created_at::date AS message_day, COUNT(*) AS sent_count
  FROM messages
  GROUP BY sender_user_id, created_at::date
)
SELECT u.display_name, d.message_day, d.sent_count,
       LAG(d.message_day) OVER (PARTITION BY d.sender_user_id ORDER BY d.message_day) AS previous_active_day,
       SUM(d.sent_count) OVER (
         PARTITION BY d.sender_user_id ORDER BY d.message_day
         RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW
       ) AS rolling_7_day_messages
FROM daily_messages d
JOIN users u ON u.user_id = d.sender_user_id
ORDER BY u.display_name, d.message_day DESC;

-- Q5: Favorite conversion by city with a city-level percentile window.
WITH per_post AS (
  SELECT p.post_id, p.city, p.post_type,
         COUNT(DISTINCT f.favorite_id) AS favorite_count,
         COUNT(DISTINCT c.conversation_id) AS conversation_count
  FROM roommate_posts p
  LEFT JOIN favorites f ON f.post_id = p.post_id
  LEFT JOIN conversations c ON c.post_id = p.post_id
  WHERE p.is_active
  GROUP BY p.post_id, p.city, p.post_type
)
SELECT city, post_type, COUNT(*) AS listing_count,
       SUM(favorite_count) AS favorites, SUM(conversation_count) AS conversations,
       ROUND(100.0 * SUM(conversation_count) / NULLIF(SUM(favorite_count),0),2) AS conversation_per_favorite_pct,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY favorite_count) AS median_favorites,
       DENSE_RANK() OVER (PARTITION BY post_type ORDER BY SUM(conversation_count) DESC) AS engagement_rank
FROM per_post
GROUP BY city, post_type
ORDER BY post_type, engagement_rank, city;

-- Q6: Dynamic view-backed current dashboard, the same views read by the API.
SELECT * FROM vw_platform_kpis;
SELECT * FROM vw_listing_analytics ORDER BY active_listing_count DESC, city, district;

-- Q7: PII-minimized member directory (no password hash, masked email).
SELECT * FROM vw_users_masked ORDER BY display_name;
