🔍 SQL Murder Mystery — Full Case Report

A murder has been committed in SQL City. Armed with nothing but SQL queries and a database, I tracked down both the killer and the mastermind behind the crime.
Puzzle: mystery.knightlab.com


📋 Case Summary
FieldDetailsCrimeMurderDateJanuary 15, 2018LocationSQL CityMurdererJeremy Bowers ✅MastermindMiranda Priestly ✅Tables Usedcrime_scene_report, person, interview, get_fit_now_member, get_fit_now_check_in, drivers_license, facebook_event_checkin

🗺️ Database Schema
The puzzle uses 8 tables connected through foreign keys. Understanding the schema is the first step — knowing which table holds what data tells you exactly where to look next.
TableWhat it containscrime_scene_reportDate, type, description and city of every crime. The starting point.personEvery person in SQL City — name, address, SSN, and license_id.interviewWitness and suspect transcripts, linked to person via person_id.get_fit_now_memberGym membership details — member ID, person_id, join date, gold/silver status.get_fit_now_check_inGym entry logs — who checked in on which date and at what time.drivers_licensePhysical description (height, hair, eye, gender) plus car make, model, plate.facebook_event_checkinRecords of which person attended which event and on what date.incomeAnnual income linked to a person via SSN.

🕵️ The Investigation
Step 1 — Read the Crime Scene Report
The case began with a single query. I filtered the crime scene report by date, type, and city.
sqlSELECT *
FROM   crime_scene_report
WHERE  date = 20180115
AND    type = 'murder'
AND    city = 'SQL City';
Result: Security footage shows 2 witnesses.

Witness 1 → last house on Northwestern Dr
Witness 2 → someone named Annabel on Franklin Ave


Step 2 — Identify the Two Witnesses
sql-- Witness 1: highest address number = last house
SELECT *
FROM   person
WHERE  address_street_name = 'Northwestern Dr'
ORDER  BY address_number DESC
LIMIT  1;

-- Witness 2: first name Annabel on Franklin Ave
SELECT *
FROM   person
WHERE  address_street_name = 'Franklin Ave'
AND    name LIKE 'Annabel%';
WitnessNameIDWitness 1Morty Schapiro14887Witness 2Annabel Miller16371

Step 3 — Read the Witness Interviews
sqlSELECT * FROM interview
WHERE  person_id IN (14887, 16371);

Morty Schapiro: "I heard a gunshot and saw a man run out. He had a Get Fit Now Gym bag. Membership number started with 48Z. Only gold members have those bags. He got into a car with a plate that included H42W."


Annabel Miller: "I saw the murder happen, and I recognized the killer from my gym when I was working out last week on January the 9th."

Clues collected:

✔ Male suspect
✔ Get Fit Now Gym — gold membership starting with 48Z
✔ Was at the gym on January 9th
✔ Car plate contains H42W


Step 4 — Find the Suspect (3-Table JOIN)
Cross-referencing gym membership, identity, and vehicle data all at once.
sqlSELECT gm.name,
       gm.id               AS membership_id,
       gm.membership_status,
       p.id                AS person_id,
       dl.plate_number
FROM   get_fit_now_member  gm
JOIN   person              p   ON gm.person_id = p.id
JOIN   drivers_license     dl  ON p.license_id  = dl.id
WHERE  gm.id               LIKE '48Z%'
AND    gm.membership_status = 'gold'
AND    dl.plate_number      LIKE '%H42W%';
✅ Result: Jeremy Bowers

Membership ID: 48Z55 | Status: Gold
Plate: 0H42W2 → contains H42W ✓

sqlINSERT INTO solution VALUES (1, 'Jeremy Bowers');
SELECT value FROM solution;
-- "Congrats, you found the murderer! But wait, there's more…"

🎭 Bonus — Unmasking the Mastermind
Jeremy was just the hired killer. Someone else planned the whole thing.
Step 5 — Read the Murderer's Interview
sqlSELECT * FROM interview WHERE person_id = 67318;

Jeremy Bowers: "I was hired by a woman with a lot of money. I don't know her name but I know she's around 5'5" or 5'7". She has red hair and she drives a Tesla Model S. I know that she attended the SQL Symphony Concert 3 times in December 2017."

New clues:

✔ Female
✔ Red hair, Tesla Model S
✔ Height between 65–67 inches
✔ Attended SQL Symphony Concert exactly 3 times in Dec 2017


Step 6 — Hunt the Mastermind (GROUP BY + HAVING)
The most powerful query of the whole case. Six filters + HAVING COUNT = 3 narrows it to one person.
sqlSELECT   p.name
FROM     person                 p
JOIN     drivers_license        dl ON p.license_id  = dl.id
JOIN     facebook_event_checkin fe ON p.id          = fe.person_id
WHERE    dl.gender     = 'female'
AND      dl.car_make   = 'Tesla'
AND      dl.car_model  = 'Model S'
AND      dl.hair_color = 'red'
AND      dl.height     BETWEEN 65 AND 67
AND      fe.event_name = 'SQL Symphony Concert'
GROUP BY p.id
HAVING   COUNT(fe.event_id) = 3;
✅ Result: Miranda Priestly

Attended: Dec 6, Dec 12, Dec 29, 2017 — exactly 3 times ✓

sqlINSERT INTO solution VALUES (1, 'Miranda Priestly');
SELECT value FROM solution;
-- "Congrats, you found the brains behind the murder!
--  Everyone in SQL City hails you as the greatest SQL detective."

🏁 Final Verdict
The MurdererThe MastermindNameJeremy BowersMiranda PriestlyHow caughtGym ID 48Z55 + gold status + Jan 9 check-in + plate H42W6-filter query + HAVING COUNT = 3 on concert attendanceVehicleChevrolet Spark LS · Plate 0H42W2Tesla Model SProfileGet Fit Now Gym gold memberRed hair · 66" · Wealthy

🧠 SQL Concepts Used
ConceptWhere I used itWHERE + multiple ANDFiltering crime scene report by date, type, cityORDER BY DESC + LIMIT 1Finding the last (highest-numbered) house on a streetLIKEPartial match on membership ID (48Z%) and plate (%H42W%)INQuerying both witness interviews in one statementMulti-table JOINChaining 3 tables to link gym data with car dataBETWEENFiltering suspect height range 65–67 inchesGROUP BY + HAVING COUNTFinding the person who attended the concert exactly 3 times

🚀 Try It Yourself
The puzzle is completely free and takes about an hour if you know basic SQL.
👉 mystery.knightlab.com

📁 Files in This Repo
FileDescriptionsql_murder_mystery_solution.sqlAll queries in order — copy and run on the puzzle siteREADME.mdThis case report

👤 Author
Shubham Parte — Data Analyst
