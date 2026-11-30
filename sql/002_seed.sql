-- Demonstration listing data for a freshly created schema.
-- Seed accounts use an intentionally unusable password hash; create a real
-- account through /auth/register to demonstrate authenticated CRUD in the UI.
BEGIN;
INSERT INTO users (user_id,email,password_hash,display_name,intro) VALUES
('10000000-0000-4000-8000-000000000001','ayse.seed@homematch.local','seed-login-disabled','Ayşe Yılmaz','Kadıköy tarafında çalışan, ortak alanları düzenli kullanan sakin bir ev arkadaşı arıyorum.'),
('10000000-0000-4000-8000-000000000002','mert.seed@homematch.local','seed-login-disabled','Mert Demir','Üniversite ve işe yakın bir oda arıyorum. Temizliğe ve açık iletişime önem veririm.'),
('10000000-0000-4000-8000-000000000003','elif.seed@homematch.local','seed-login-disabled','Elif Kaya','Beşiktaş’ta paylaşımlı evimde uygun bir oda var; ev kurallarını birlikte konuşabiliriz.'),
('10000000-0000-4000-8000-000000000004','deniz.seed@homematch.local','seed-login-disabled','Deniz Arslan','İstanbul’da uzun dönem kalabileceğim, ulaşımı kolay bir oda arıyorum.');

INSERT INTO roommate_posts (post_id,author_user_id,post_type,title,description,city,district,available_from,monthly_budget,is_active) VALUES
('20000000-0000-4000-8000-000000000001','10000000-0000-4000-8000-000000000002','looking_for_room','Kadıköy yakınında oda arıyorum','Metroya yakın, aydınlık ve uzun dönem kalabileceğim bir oda arıyorum. Ev arkadaşlarıyla ortak alanları paylaşmaya hazırım.','İstanbul','Kadıköy','2026-12-15',18000,true),
('20000000-0000-4000-8000-000000000002','10000000-0000-4000-8000-000000000004','looking_for_room','Beşiktaş veya Şişli’de oda','Ulaşımı kolay, eşyalı oda arıyorum. Hafta içi çalışıyorum ve sakin bir ev tercih ederim.','İstanbul','Beşiktaş','2027-01-01',22000,true),
('20000000-0000-4000-8000-000000000003','10000000-0000-4000-8000-000000000001','looking_for_room','Ankara’da kısa dönem oda arayışı','İş başlangıcım için Çankaya civarında oda arıyorum. Ev içinde temiz ve saygılı bir düzen benim için önemli.','Ankara','Çankaya','2027-01-10',15000,true);

INSERT INTO seeker_lifestyles(post_id,smokes,has_pets,sleep_schedule,cleanliness,guest_frequency) VALUES
('20000000-0000-4000-8000-000000000001',false,false, 'early','tidy','rare'),
('20000000-0000-4000-8000-000000000002',false,true, 'flexible','average','sometimes'),
('20000000-0000-4000-8000-000000000003',false,false, 'early','tidy','sometimes');

INSERT INTO roommate_posts (post_id,author_user_id,post_type,title,description,city,district,available_from,monthly_share,room_type,total_roommates,utilities_note,is_active) VALUES
('20000000-0000-4000-8000-000000000004','10000000-0000-4000-8000-000000000003','looking_for_roommate','Beşiktaş’ta eşyalı oda','Paylaşımlı dairemizde aydınlık ve eşyalı bir oda boşalıyor. Market, otobüs ve metroya yürüme mesafesinde.','İstanbul','Beşiktaş','2026-12-20',20000,'private',2,'Aidat dahil, faturalar paylaşılır.',true),
('20000000-0000-4000-8000-000000000005','10000000-0000-4000-8000-000000000001','looking_for_roommate','Kadıköy’de sakin ev arkadaşı','Dairede bir oda boş. Evden çalıştığım günler var; ortak alanlarda karşılıklı sessizliğe dikkat ediyoruz.','İstanbul','Kadıköy','2027-01-05',17000,'private',1,'Isıtma ve su dahil.',true),
('20000000-0000-4000-8000-000000000006','10000000-0000-4000-8000-000000000003','looking_for_roommate','Çankaya’da oda ve çalışma alanı','Aydınlık oda ve ortak çalışma alanı. Uzun dönem kalacak, iletişime açık bir ev arkadaşı arıyoruz.','Ankara','Çankaya','2027-01-15',14500,'private',2,'Elektrik ve internet paylaşılır.',true);

INSERT INTO household_rules(post_id,smoking_allowed,pets_allowed,sleep_schedule,cleanliness,guest_frequency) VALUES
('20000000-0000-4000-8000-000000000004',false,true,'flexible','average','sometimes'),
('20000000-0000-4000-8000-000000000005',false,false,'early','tidy','rare'),
('20000000-0000-4000-8000-000000000006',false,true,'flexible','tidy','sometimes');
COMMIT;
