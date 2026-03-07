-- 1. Busqué el reporte del crimen en la fecha y ciudad indicadas. Descubrí que hay dos testigos.
SELECT * FROM crime_scene_report 
WHERE date = 20180115 AND city = 'SQL City' AND type = 'murder';

-- 2. Busqué al primer testigo basándome en la pista anterior, busqué habitantes cuyo nombre contiene 'Annabel' y viven en la misma dirección que el crimen.
SELECT * FROM person 
WHERE name like '%Annabel%'
AND address_street_name = 'Franklin Ave';

--otra forma de como encontre a la testigo
--2.1
SELECT DISTINCT * FROM person WHERE address_street_name = 'Franklin Ave';
--2.2
SELECT * FROM person WHERE name = 'Annabel Miller';

-- 3. Busqué al testigo que vive en Northwestern Dr
-- La pista dice que es la casa con el número más alto
SELECT * FROM person 
WHERE address_street_name = 'Northwestern Dr' 
ORDER BY address_number DESC LIMIT 1;

-- 4. De los testigos obtuve la entrevista que dieron, busqué las entrevistas usando el id de cada testigo
SELECT person.name, interview.transcript FROM person 
JOIN interview ON person.id = interview.person_id
WHERE person.id = 14887 OR person.id = 16371;

-- otras formas de obtener las entrevistas de los testigos
--4.1
SELECT  * FROM interview WHERE person_id = 16371
--4.2
SELECT  * FROM interview WHERE person_id = 14887
--4.3
SELECT * FROM interview
WHERE person_id IN (14887, 16371);

-- 5. En la entrevista se menciona que el sospechoso tenía una placa que contenía los caracteres 'H42W'. Por ello busqué en la tabla
-- drivers_license las licencias con placas que coincidieran con ese patrón.

SELECT * FROM drivers_license
WHERE plate_number LIKE '%H42%';

-- 5.1 Después de identificar la licencia correspondiente,  busqué a qué persona pertenece esa licencia utilizando
-- la relación entre las tablas person y drivers_license.
SELECT person.name, drivers_license.id FROM person
JOIN drivers_license ON person.license_id = drivers_license.id
WHERE drivers_license.id = 423327;

-- 6. Además de la entrevista, se menciona que el sospechoso es miembro del gimnasio Get Fit Now. Por ello busqué en la tabla get_fit_now_member
-- los miembros cuyo id comienza con '48Z' y que tengan una membresía 'gold'.
SELECT * FROM get_fit_now_member
WHERE id LIKE '48Z%'
AND membership_status = 'gold';

-- 6.1 Luego verifiqué cuáles de esos miembros estuvieron en el gimnasio el día mencionado en la entrevista (9 de enero de 2018).
SELECT * FROM get_fit_now_check_in
WHERE membership_id LIKE '48Z%'
AND check_in_date = 20180109;

-- 7. Con la información obtenida anteriormente identifiqué que el sospechoso
-- con la membresía '48Z55' corresponde a Jeremy Bowers. Para comprobarlo registré la solución en la tabla correspondiente del ejercicio.
INSERT INTO solution VALUES (1, 'Jeremy Bowers');
SELECT value FROM solution;

-- 8. Después de encontrar al asesino, consulté la entrevista de Jeremy Bowers para descubrir si alguien más estuvo involucrado en el crimen.
SELECT * FROM interview 
JOIN person ON interview.person_id = person.id
WHERE person.name = 'Jeremy Bowers';

-- 9. En la entrevista Jeremy menciona varias características de la persona
-- que lo contrató: es una mujer, tiene cabello rojo, mide entre 65 y 67 pulgadas,
-- conduce un Tesla Model S y asistió tres veces al evento "SQL Symphony Concert"
-- en diciembre de 2017. Con estas pistas busqué en las tablas correspondientes
-- para encontrar a la persona que cumple con todas esas condiciones.
SELECT person.name FROM person
JOIN drivers_license 
ON person.license_id = drivers_license.id
JOIN facebook_event_checkin 
ON person.id = facebook_event_checkin.person_id
WHERE drivers_license.hair_color = 'red'
AND drivers_license.gender = 'female'
AND drivers_license.car_make = 'Tesla'
AND drivers_license.car_model = 'Model S'
AND drivers_license.height BETWEEN 65 AND 67
AND facebook_event_checkin.event_name = 'SQL Symphony Concert'
AND facebook_event_checkin.date BETWEEN 20171201 AND 20171231
GROUP BY person.id
HAVING COUNT(*) >= 3;

-- 10. El resultado de la consulta muestra que la verdadera persona
-- detrás del crimen es Miranda Priestly, por lo que registré la solución final.
INSERT INTO solution VALUES (1, 'Miranda Priestly');
SELECT value FROM solution;