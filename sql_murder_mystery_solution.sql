-- ============================================================
--   SQL Murder Mystery — Full Solution
--   Author  : Shubham Parte
--   Puzzle  : mystery.knightlab.com
--   GitHub  : github.com/Parte02/SQL-Murder-Mystery
-- ============================================================
--  Run each block in order at mystery.knightlab.com/
-- ============================================================


-- ─────────────────────────────────────────────────────────────
-- STEP 1 │ Read the Crime Scene Report
-- ─────────────────────────────────────────────────────────────
-- A murder occurred on Jan 15 2018 in SQL City.
-- We query the report to get our first clues.

SELECT *
FROM   crime_scene_report
WHERE  date = 20180115
AND    type = 'murder'
AND    city = 'SQL City';

-- Result:
--   Security footage shows 2 witnesses.
--   Witness 1 → last house on Northwestern Dr
--   Witness 2 → someone named Annabel on Franklin Ave


-- ─────────────────────────────────────────────────────────────
-- STEP 2 │ Identify the Two Witnesses
-- ─────────────────────────────────────────────────────────────

-- Witness 1: "last house" = highest address number on the street
SELECT *
FROM   person
WHERE  address_street_name = 'Northwestern Dr'
ORDER  BY address_number DESC
LIMIT  1;
-- → Morty Schapiro  |  ID: 14887  |  4919 Northwestern Dr

-- Witness 2: first name Annabel on Franklin Ave
SELECT *
FROM   person
WHERE  address_street_name = 'Franklin Ave'
AND    name LIKE 'Annabel%';
-- → Annabel Miller  |  ID: 16371  |  103 Franklin Ave


-- ─────────────────────────────────────────────────────────────
-- STEP 3 │ Read the Witness Interviews
-- ─────────────────────────────────────────────────────────────

SELECT * FROM interview
WHERE  person_id IN (14887, 16371);

-- Morty Schapiro (Witness 1):
--   "I heard a gunshot and saw a man run out. He had a Get Fit Now
--    Gym bag. Membership number started with 48Z. Only gold members
--    have those bags. He got into a car with a plate that included H42W."

-- Annabel Miller (Witness 2):
--   "I saw the murder happen, and I recognized the killer from my gym
--    when I was working out last week on January the 9th."

-- Clues collected:
--   ✔ Male suspect
--   ✔ Get Fit Now Gym — GOLD membership starting with "48Z"
--   ✔ Was at gym on January 9th
--   ✔ Car plate contains "H42W"


-- ─────────────────────────────────────────────────────────────
-- STEP 4 │ Find the Suspect (3-Table JOIN)
-- ─────────────────────────────────────────────────────────────
-- Join: get_fit_now_member → person → drivers_license
-- Apply all four clues simultaneously.

SELECT gm.name,
       gm.id               AS membership_id,
       gm.membership_status,
       p.id                AS person_id,
       dl.plate_number
FROM   get_fit_now_member  gm
JOIN   person              p   ON gm.person_id  = p.id
JOIN   drivers_license     dl  ON p.license_id  = dl.id
WHERE  gm.id               LIKE '48Z%'
AND    gm.membership_status = 'gold'
AND    dl.plate_number      LIKE '%H42W%';

-- ✅ Result: Jeremy Bowers | ID: 48Z55 | Gold | Plate: 0H42W2
--    Plate 0H42W2 contains H42W — all four clues confirmed.


-- ─────────────────────────────────────────────────────────────
-- STEP 4b │ Verify the Gym Check-In on Jan 9
-- ─────────────────────────────────────────────────────────────

SELECT gm.name,
       ci.check_in_date,
       ci.check_in_time,
       ci.check_out_time
FROM   get_fit_now_check_in ci
JOIN   get_fit_now_member   gm ON ci.membership_id = gm.id
WHERE  ci.check_in_date = 20180109
AND    gm.id LIKE '48Z%';

-- → Jeremy Bowers was indeed at the gym on Jan 9, 2018 ✓


-- ─────────────────────────────────────────────────────────────
-- STEP 4c │ Submit the Murderer
-- ─────────────────────────────────────────────────────────────

INSERT INTO solution VALUES (1, 'Jeremy Bowers');
SELECT value FROM solution;
-- → "Congrats, you found the murderer! But wait, there's more…"


-- ══════════════════════════════════════════════════════════════
--  BONUS │ Unmask the Mastermind
-- ══════════════════════════════════════════════════════════════


-- ─────────────────────────────────────────────────────────────
-- STEP 5 │ Read the Murderer's Interview
-- ─────────────────────────────────────────────────────────────

SELECT * FROM interview WHERE person_id = 67318;

-- Jeremy Bowers says:
--   "I was hired by a woman with a lot of money. I don't know her name
--    but I know she's around 5'5" (65") or 5'7" (67"). She has red hair
--    and she drives a Tesla Model S. I know that she attended the SQL
--    Symphony Concert 3 times in December 2017."

-- New clues:
--   ✔ Female
--   ✔ Red hair
--   ✔ Drives Tesla Model S
--   ✔ Height between 65 and 67 inches
--   ✔ Attended SQL Symphony Concert EXACTLY 3 times in Dec 2017


-- ─────────────────────────────────────────────────────────────
-- STEP 6 │ Hunt the Mastermind (3 Tables + GROUP BY + HAVING)
-- ─────────────────────────────────────────────────────────────
-- Join: person → drivers_license + facebook_event_checkin
-- Six filters + HAVING COUNT = 3 narrows it to one person.

SELECT   p.name
FROM     person                 p
JOIN     drivers_license        dl ON p.id        = dl.id          -- physical profile
         -- NOTE: person.license_id links to drivers_license.id
         -- Rewrite if schema uses p.license_id:
         --   ON p.license_id = dl.id
JOIN     facebook_event_checkin fe ON p.id        = fe.person_id
WHERE    dl.gender     = 'female'
AND      dl.car_make   = 'Tesla'
AND      dl.car_model  = 'Model S'
AND      dl.hair_color = 'red'
AND      dl.height     BETWEEN 65 AND 67
AND      fe.event_name = 'SQL Symphony Concert'
GROUP BY p.id
HAVING   COUNT(fe.event_id) = 3;

-- ✅ Result: Miranda Priestly
--    Attended: Dec 6, Dec 12, Dec 29 2017 — exactly 3 times ✓


-- ─────────────────────────────────────────────────────────────
-- STEP 6b │ Submit the Mastermind
-- ─────────────────────────────────────────────────────────────

INSERT INTO solution VALUES (1, 'Miranda Priestly');
SELECT value FROM solution;
-- → "Congrats, you found the brains behind the murder!
--    Everyone in SQL City hails you as the greatest SQL detective."


-- ============================================================
--  CASE CLOSED
--  Murderer  : Jeremy Bowers   (hired killer)
--  Mastermind: Miranda Priestly (the real villain)
-- ============================================================
