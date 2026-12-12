-- Demonstration listing data for a freshly created schema.
-- Seed accounts use an intentionally unusable password hash; create a real
-- account through /auth/register to demonstrate authenticated CRUD in the UI.
BEGIN;
INSERT INTO users (user_id,email,password_hash,display_name,intro) VALUES
('10000000-0000-4000-8000-000000000001','ayse.seed@homematch.local','seed-login-disabled','Ayşe Yılmaz','Kadıköy tarafında çalışan, ortak alanları düzenli kullanan sakin bir ev arkadaşı arıyorum.'),
('10000000-0000-4000-8000-000000000002','mert.seed@homematch.local','seed-login-disabled','Mert Demir','Üniversite ve işe yakın bir oda arıyorum. Temizliğe ve açık iletişime önem veririm.'),
('10000000-0000-4000-8000-000000000003','elif.seed@homematch.local','seed-login-disabled','Elif Kaya','Beşiktaş’ta paylaşımlı evimde uygun bir oda var; ev kurallarını birlikte konuşabiliriz.'),
('10000000-0000-4000-8000-000000000004','deniz.seed@homematch.local','seed-login-disabled','Deniz Arslan','İstanbul’da uzun dönem kalabileceğim, ulaşımı kolay bir oda arıyorum.'),
('10000000-0000-4000-8000-000000000005','selin.seed@homematch.local','seed-login-disabled','Selin Aydın','İzmir’de denize ve toplu taşımaya yakın bir evde oda arıyorum. Ev düzeni ve açık iletişim benim için önemli.'),
('10000000-0000-4000-8000-000000000006','emre.seed@homematch.local','seed-login-disabled','Emre Koç','Bursa’da çalışıyorum. Uzun süre kalabileceğim, ortak alanları düzenli kullanılan bir ev arıyorum.'),
('10000000-0000-4000-8000-000000000007','zeynep.seed@homematch.local','seed-login-disabled','Zeynep Şahin','Ankara’da yüksek lisans öğrencisiyim. Sessiz çalışma ortamı ve metroya yakınlık arıyorum.'),
('10000000-0000-4000-8000-000000000008','kaan.seed@homematch.local','seed-login-disabled','Kaan Yıldız','İstanbul’da hibrit çalışıyorum. Evcil hayvan dostu ve sakin bir ev tercih ederim.'),
('10000000-0000-4000-8000-000000000009','duru.seed@homematch.local','seed-login-disabled','Duru Çelik','İzmir’de yeni işe başladım; güvenli, aydınlık ve uzun dönem kalabileceğim bir oda arıyorum.'),
('10000000-0000-4000-8000-000000000010','baran.seed@homematch.local','seed-login-disabled','Baran Özdemir','Bursa’da düzenli bir ev ortamı arıyorum. Faturaları ve ev işlerini paylaşmaya hazırım.'),
('10000000-0000-4000-8000-000000000011','ece.seed@homematch.local','seed-login-disabled','Ece Yalçın','Ankara’da çalışan bir mimarım. Evde bitki ve kedi olması benim için sorun değil.'),
('10000000-0000-4000-8000-000000000012','onur.seed@homematch.local','seed-login-disabled','Onur Güneş','İstanbul’da uzun dönemli oda arıyorum. Ulaşım, temizlik ve karşılıklı saygıya önem veriyorum.')
ON CONFLICT DO NOTHING;

INSERT INTO roommate_posts (post_id,author_user_id,post_type,title,description,city,district,available_from,monthly_budget,utilities_note,is_active) VALUES
('20000000-0000-4000-8000-000000000001','10000000-0000-4000-8000-000000000002','looking_for_room','Kadıköy yakınında oda arıyorum','Metroya yakın, aydınlık ve uzun dönem kalabileceğim bir oda arıyorum. Ev arkadaşlarıyla ortak alanları paylaşmaya hazırım.','İstanbul','Kadıköy','2026-12-15',18000,'',true),
('20000000-0000-4000-8000-000000000002','10000000-0000-4000-8000-000000000004','looking_for_room','Beşiktaş veya Şişli’de oda','Ulaşımı kolay, eşyalı oda arıyorum. Hafta içi çalışıyorum ve sakin bir ev tercih ederim.','İstanbul','Beşiktaş','2027-01-01',22000,'',true),
('20000000-0000-4000-8000-000000000003','10000000-0000-4000-8000-000000000001','looking_for_room','Ankara’da kısa dönem oda arayışı','İş başlangıcım için Çankaya civarında oda arıyorum. Ev içinde temiz ve saygılı bir düzen benim için önemli.','Ankara','Çankaya','2027-01-10',15000,'',true)
ON CONFLICT DO NOTHING;

INSERT INTO seeker_lifestyles(post_id,smokes,has_pets,sleep_schedule,cleanliness,guest_frequency) VALUES
('20000000-0000-4000-8000-000000000001',false,false, 'early','tidy','rare'),
('20000000-0000-4000-8000-000000000002',false,true, 'flexible','average','sometimes'),
('20000000-0000-4000-8000-000000000003',false,false, 'early','tidy','sometimes')
ON CONFLICT DO NOTHING;

INSERT INTO roommate_posts (post_id,author_user_id,post_type,title,description,city,district,available_from,monthly_share,room_type,total_roommates,utilities_note,is_active) VALUES
('20000000-0000-4000-8000-000000000004','10000000-0000-4000-8000-000000000003','looking_for_roommate','Beşiktaş’ta eşyalı oda','Paylaşımlı dairemizde aydınlık ve eşyalı bir oda boşalıyor. Market, otobüs ve metroya yürüme mesafesinde.','İstanbul','Beşiktaş','2026-12-20',20000,'private',2,'Aidat dahil, faturalar paylaşılır.',true),
('20000000-0000-4000-8000-000000000005','10000000-0000-4000-8000-000000000001','looking_for_roommate','Kadıköy’de sakin ev arkadaşı','Dairede bir oda boş. Evden çalıştığım günler var; ortak alanlarda karşılıklı sessizliğe dikkat ediyoruz.','İstanbul','Kadıköy','2027-01-05',17000,'private',1,'Isıtma ve su dahil.',true),
('20000000-0000-4000-8000-000000000006','10000000-0000-4000-8000-000000000003','looking_for_roommate','Çankaya’da oda ve çalışma alanı','Aydınlık oda ve ortak çalışma alanı. Uzun dönem kalacak, iletişime açık bir ev arkadaşı arıyoruz.','Ankara','Çankaya','2027-01-15',14500,'private',2,'Elektrik ve internet paylaşılır.',true)
ON CONFLICT DO NOTHING;

INSERT INTO household_rules(post_id,smoking_allowed,pets_allowed,sleep_schedule,cleanliness,guest_frequency) VALUES
('20000000-0000-4000-8000-000000000004',false,true,'flexible','average','sometimes'),
('20000000-0000-4000-8000-000000000005',false,false,'early','tidy','rare'),
('20000000-0000-4000-8000-000000000006',false,true,'flexible','tidy','sometimes')
ON CONFLICT DO NOTHING;

-- Additional listings: four cities, varied budgets, dates, and household preferences.
INSERT INTO roommate_posts (post_id,author_user_id,post_type,title,description,city,district,available_from,monthly_budget,utilities_note,is_active) VALUES
('20000000-0000-4000-8000-000000000007','10000000-0000-4000-8000-000000000005','looking_for_room','Karşıyaka’da oda arıyorum','İzmir’de işe başladım. Tramvay ve vapura yakın, uzun süre kalabileceğim eşyalı bir oda arıyorum.','İzmir','Karşıyaka','2027-01-01',16000,'',true),
('20000000-0000-4000-8000-000000000008','10000000-0000-4000-8000-000000000006','looking_for_room','Nilüfer’de çalışma düzenime uygun oda','Hibrit çalışıyorum ve evde çalışma masası kurabileceğim aydınlık bir oda arıyorum.','Bursa','Nilüfer','2027-01-10',14000,'',true),
('20000000-0000-4000-8000-000000000009','10000000-0000-4000-8000-000000000007','looking_for_room','Ankara Bahçelievler’de oda','Üniversiteye ulaşımı kolay, sessiz ve düzenli bir evde oda arıyorum. Dönem boyunca kalacağım.','Ankara','Çankaya','2027-02-01',13500,'',true),
('20000000-0000-4000-8000-000000000010','10000000-0000-4000-8000-000000000008','looking_for_room','Kadıköy’de evcil hayvan dostu oda','Kedimle birlikte taşınacağım. Balkon veya güneş alan ortak alanı olan sakin bir ev tercih ederim.','İstanbul','Kadıköy','2027-01-15',21000,'',true),
('20000000-0000-4000-8000-000000000011','10000000-0000-4000-8000-000000000009','looking_for_room','Bornova’da uzun dönem oda','Metroya yakın, faturaların paylaşılabildiği ve ortak yaşam kurallarının net olduğu bir ev arıyorum.','İzmir','Bornova','2027-01-20',14500,'',true),
('20000000-0000-4000-8000-000000000012','10000000-0000-4000-8000-000000000010','looking_for_room','Osmangazi’de eşyalı oda','Bursa merkezde çalışıyorum. Eşyalı oda ve toplu taşımaya yakınlık önceliğim.','Bursa','Osmangazi','2027-02-01',12000,'',true),
('20000000-0000-4000-8000-000000000013','10000000-0000-4000-8000-000000000011','looking_for_room','Ankara’da kedi kabul eden ev','Çankaya’da çalışıyorum; kedimle birlikte taşınabileceğim, düzenli ve aydınlık bir oda arıyorum.','Ankara','Çankaya','2027-01-05',17000,'',true),
('20000000-0000-4000-8000-000000000014','10000000-0000-4000-8000-000000000012','looking_for_room','Şişli’de metroya yakın oda','İstanbul’da ofise dönüş günlerim arttı. Metroya yakın ve uzun dönem kalabileceğim bir oda arıyorum.','İstanbul','Şişli','2027-02-15',23000,'',true)
ON CONFLICT DO NOTHING;

INSERT INTO seeker_lifestyles(post_id,smokes,has_pets,sleep_schedule,cleanliness,guest_frequency) VALUES
('20000000-0000-4000-8000-000000000007',false,false,'flexible','tidy','sometimes'),
('20000000-0000-4000-8000-000000000008',false,false,'early','average','rare'),
('20000000-0000-4000-8000-000000000009',false,false,'early','tidy','rare'),
('20000000-0000-4000-8000-000000000010',false,true,'night_owl','average','sometimes'),
('20000000-0000-4000-8000-000000000011',false,false,'flexible','tidy','sometimes'),
('20000000-0000-4000-8000-000000000012',false,false,'early','average','rare'),
('20000000-0000-4000-8000-000000000013',false,true,'flexible','tidy','sometimes'),
('20000000-0000-4000-8000-000000000014',false,false,'night_owl','relaxed','often')
ON CONFLICT DO NOTHING;

INSERT INTO roommate_posts (post_id,author_user_id,post_type,title,description,city,district,available_from,monthly_share,room_type,total_roommates,utilities_note,is_active) VALUES
('20000000-0000-4000-8000-000000000015','10000000-0000-4000-8000-000000000005','looking_for_roommate','Karşıyaka’da vapura yakın oda','Evimizde bir oda boşalıyor. Ortak alanları düzenli kullanıyor, ev işlerini dönüşümlü paylaşıyoruz.','İzmir','Karşıyaka','2027-01-10',15500,'private',2,'İnternet dahil, elektrik ve su paylaşılır.',true),
('20000000-0000-4000-8000-000000000016','10000000-0000-4000-8000-000000000006','looking_for_roommate','Nilüfer’de çalışma odalı daire','Sakin binadaki odamızda çalışma masası ve gardırop var. Evden çalışma düzenine uygun.','Bursa','Nilüfer','2027-01-15',13500,'private',1,'Aidat dahil.',true),
('20000000-0000-4000-8000-000000000017','10000000-0000-4000-8000-000000000007','looking_for_roommate','Bahçelievler’de öğrenci dostu oda','Üniversitelere ve metroya yakın dairemizde düzenli, uzun dönem kalacak bir ev arkadaşı arıyoruz.','Ankara','Çankaya','2027-02-01',13000,'private',2,'Faturalar kişi sayısına göre paylaşılır.',true),
('20000000-0000-4000-8000-000000000018','10000000-0000-4000-8000-000000000008','looking_for_roommate','Kadıköy’de kedi dostu ev','Evde sakin bir kedimiz var. Aydınlık oda, ortak balkon ve metroya kısa yürüyüş mesafesi.','İstanbul','Kadıköy','2027-01-20',20500,'private',1,'Aidat ve internet dahil.',true),
('20000000-0000-4000-8000-000000000019','10000000-0000-4000-8000-000000000009','looking_for_roommate','Bornova’da metro yanı oda','Metroya ve kampüse yakın, eşyalı odamız için temiz ve iletişime açık bir ev arkadaşı arıyoruz.','İzmir','Bornova','2027-02-01',14000,'private',2,'Elektrik ve su paylaşılır.',true),
('20000000-0000-4000-8000-000000000020','10000000-0000-4000-8000-000000000010','looking_for_roommate','Osmangazi’de merkezi dairede oda','Merkezi konumdaki evimizde özel oda boş. Evde sigara içilmiyor, ortak alanları birlikte düzenli tutuyoruz.','Bursa','Osmangazi','2027-02-10',11500,'private',2,'İnternet dahil.',true),
('20000000-0000-4000-8000-000000000021','10000000-0000-4000-8000-000000000011','looking_for_roommate','Çankaya’da evcil hayvan kabul eden oda','Kedi kabul eden, sessiz ve aydınlık bir daire. Evden çalışanlar için ortak çalışma köşesi mevcut.','Ankara','Çankaya','2027-01-15',16500,'private',1,'Aidat dahil, faturalar paylaşılır.',true),
('20000000-0000-4000-8000-000000000022','10000000-0000-4000-8000-000000000012','looking_for_roommate','Şişli’de metroya yakın eşyalı oda','Metroya yakın, eşyalı ve uzun dönem kiralanabilecek oda. Evde düzenli ve sakin bir yaşam tercih ediyoruz.','İstanbul','Şişli','2027-02-20',22500,'private',2,'Aidat ve su dahil.',true)
ON CONFLICT DO NOTHING;

INSERT INTO household_rules(post_id,smoking_allowed,pets_allowed,sleep_schedule,cleanliness,guest_frequency) VALUES
('20000000-0000-4000-8000-000000000015',false,true,'flexible','tidy','sometimes'),
('20000000-0000-4000-8000-000000000016',false,false,'early','tidy','rare'),
('20000000-0000-4000-8000-000000000017',false,false,'early','average','sometimes'),
('20000000-0000-4000-8000-000000000018',false,true,'flexible','average','sometimes'),
('20000000-0000-4000-8000-000000000019',false,false,'flexible','tidy','sometimes'),
('20000000-0000-4000-8000-000000000020',false,false,'early','tidy','rare'),
('20000000-0000-4000-8000-000000000021',false,true,'flexible','tidy','rare'),
('20000000-0000-4000-8000-000000000022',false,false,'early','average','sometimes')
ON CONFLICT DO NOTHING;

-- Add 30 deterministic, varied listings (IDs 23–52): 15 seekers and 15 offers.
-- Combined with the explicit examples above, the seed covers 52 posts and 116+
-- rows across users, listings, and preference subtypes. Safe to re-run.
DO $$
DECLARE
  i INTEGER;
  post_uuid UUID;
  author_uuid UUID;
  city_value TEXT;
  district_value TEXT;
  city_values TEXT[] := ARRAY['İstanbul','İstanbul','Ankara','İzmir','Bursa'];
  district_values TEXT[] := ARRAY['Kadıköy','Beşiktaş','Çankaya','Bornova','Nilüfer'];
BEGIN
  FOR i IN 23..37 LOOP
    post_uuid := ('20000000-0000-4000-8000-' || lpad(i::TEXT,12,'0'))::UUID;
    author_uuid := ('10000000-0000-4000-8000-' || lpad((((i-23)%12)+1)::TEXT,12,'0'))::UUID;
    city_value := city_values[((i-23)%5)+1];
    district_value := district_values[((i-23)%5)+1];
    INSERT INTO roommate_posts
      (post_id,author_user_id,post_type,title,description,city,district,available_from,monthly_budget,utilities_note,is_active)
    VALUES
      (post_uuid,author_uuid,'looking_for_room',
       format('%s %s için oda arıyorum',district_value,city_value),
       format('%s ilçesinde toplu taşımaya yakın, uzun süre kalabileceğim bir oda arıyorum. Bütçem ve taşınma tarihim esnektir.',district_value),
       city_value,district_value,CURRENT_DATE + ((i % 75)+10),
       (12000 + ((i*613)%12500))::NUMERIC(10,2),'',true)
    ON CONFLICT DO NOTHING;

    INSERT INTO seeker_lifestyles(post_id,smokes,has_pets,sleep_schedule,cleanliness,guest_frequency)
    VALUES (post_uuid,false,(i%5=0),
      CASE i%3 WHEN 0 THEN 'early' WHEN 1 THEN 'flexible' ELSE 'night_owl' END,
      CASE i%3 WHEN 0 THEN 'tidy' WHEN 1 THEN 'average' ELSE 'relaxed' END,
      CASE i%3 WHEN 0 THEN 'rare' WHEN 1 THEN 'sometimes' ELSE 'often' END)
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR i IN 38..52 LOOP
    post_uuid := ('20000000-0000-4000-8000-' || lpad(i::TEXT,12,'0'))::UUID;
    author_uuid := ('10000000-0000-4000-8000-' || lpad((((i-38+5)%12)+1)::TEXT,12,'0'))::UUID;
    city_value := city_values[((i-38)%5)+1];
    district_value := district_values[((i-38)%5)+1];
    INSERT INTO roommate_posts
      (post_id,author_user_id,post_type,title,description,city,district,available_from,monthly_share,room_type,total_roommates,utilities_note,is_active)
    VALUES
      (post_uuid,author_uuid,'looking_for_roommate',
       format('%s bölgesinde paylaşımlı evde oda',district_value),
       format('%s ilçesindeki evimizde bir oda boş. Ortak yaşam kurallarına uyacak, iletişime açık bir ev arkadaşı arıyoruz.',district_value),
       city_value,district_value,CURRENT_DATE + ((i % 75)+10),
       (11000 + ((i*577)%12000))::NUMERIC(10,2),'private',((i%3)+1),
       CASE i%2 WHEN 0 THEN 'Aidat dahil, faturalar paylaşılır.' ELSE 'İnternet dahil, diğer faturalar paylaşılır.' END,true)
    ON CONFLICT DO NOTHING;

    INSERT INTO household_rules(post_id,smoking_allowed,pets_allowed,sleep_schedule,cleanliness,guest_frequency)
    VALUES (post_uuid,false,(i%4=0),
      CASE i%3 WHEN 0 THEN 'early' WHEN 1 THEN 'flexible' ELSE 'night_owl' END,
      CASE i%3 WHEN 0 THEN 'tidy' WHEN 1 THEN 'average' ELSE 'relaxed' END,
      CASE i%3 WHEN 0 THEN 'rare' WHEN 1 THEN 'sometimes' ELSE 'often' END)
    ON CONFLICT DO NOTHING;
  END LOOP;
END $$;

-- Engagement activity so analytics queries Q3–Q5 have data on a fresh seed:
-- 40 favorites, 24 conversations, and 72 messages. Each favorite/conversation
-- targets a distinct post (7 and 11 are coprime with 52), the member is never
-- the post author, and only the starter or the post author sends messages.
DO $$
DECLARE
  k INTEGER;
  j INTEGER;
  post_uuid UUID;
  member_uuid UUID;
  author_uuid UUID;
  conversation_uuid UUID;
  started_at TIMESTAMPTZ;
BEGIN
  FOR k IN 1..40 LOOP
    post_uuid := ('20000000-0000-4000-8000-' || lpad((((k*7)%52)+1)::TEXT,12,'0'))::UUID;
    SELECT author_user_id INTO author_uuid FROM roommate_posts WHERE post_id = post_uuid;
    member_uuid := ('10000000-0000-4000-8000-' || lpad((((k*5)%12)+1)::TEXT,12,'0'))::UUID;
    IF member_uuid = author_uuid THEN
      member_uuid := ('10000000-0000-4000-8000-' || lpad(((((k*5)+1)%12)+1)::TEXT,12,'0'))::UUID;
    END IF;
    INSERT INTO favorites (favorite_id,user_id,post_id,created_at)
    VALUES (('30000000-0000-4000-8000-' || lpad(k::TEXT,12,'0'))::UUID, member_uuid, post_uuid,
            now() - make_interval(days => k % 14, hours => k % 24))
    ON CONFLICT DO NOTHING;
  END LOOP;

  FOR k IN 1..24 LOOP
    post_uuid := ('20000000-0000-4000-8000-' || lpad((((k*11)%52)+1)::TEXT,12,'0'))::UUID;
    SELECT author_user_id INTO author_uuid FROM roommate_posts WHERE post_id = post_uuid;
    member_uuid := ('10000000-0000-4000-8000-' || lpad((((k*7)%12)+1)::TEXT,12,'0'))::UUID;
    IF member_uuid = author_uuid THEN
      member_uuid := ('10000000-0000-4000-8000-' || lpad(((((k*7)+1)%12)+1)::TEXT,12,'0'))::UUID;
    END IF;
    conversation_uuid := ('40000000-0000-4000-8000-' || lpad(k::TEXT,12,'0'))::UUID;
    started_at := now() - make_interval(days => k % 14, hours => (k*3) % 24);
    INSERT INTO conversations (conversation_id,post_id,starter_user_id,created_at)
    VALUES (conversation_uuid, post_uuid, member_uuid, started_at)
    ON CONFLICT DO NOTHING;

    FOR j IN 1..((k % 3) + 2) LOOP
      INSERT INTO messages (message_id,conversation_id,sender_user_id,body,created_at)
      VALUES (('50000000-0000-4000-8000-' || lpad((k*10+j)::TEXT,12,'0'))::UUID, conversation_uuid,
              CASE WHEN j % 2 = 1 THEN member_uuid ELSE author_uuid END,
              CASE j
                WHEN 1 THEN 'Merhaba, ilan hâlâ güncel mi? Taşınma tarihim uygun görünüyor.'
                WHEN 2 THEN 'Merhaba, evet güncel. Ev kurallarımızı ve faturaları konuşabiliriz.'
                WHEN 3 THEN 'Harika, bu hafta evi görmeye gelebilir miyim?'
                ELSE 'Olur, hafta sonu öğleden sonra uygun.'
              END,
              started_at + make_interval(days => j - 1, hours => j))
      ON CONFLICT DO NOTHING;
    END LOOP;
  END LOOP;
END $$;
COMMIT;
