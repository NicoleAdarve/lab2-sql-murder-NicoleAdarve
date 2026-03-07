# lab2-sql-murder-NicoleAdarve

## Datos

* **Detective**: Nicole Mariana Adarve Tangarife
* **Correo**: nicole.adarve@udea.edu.co

# Resumen del caso 
El 15 de enero de 2018 ocurrió un asesinato en SQL City.  
Tras analizar los reportes policiales, entrevistar a los testigos y seguir varias pistas en la base de datos, se descubrió que el asesino fue **Jeremy Bowers**.  

Sin embargo, la investigación reveló que Jeremy Bowers no actuó solo: fue contratado por **Miranda Priestly**, quien resulta ser la verdadera autora intelectual del crimen.

# Bitácora de Investigación
##  1. Revisando el reporte del crimen
Primero consulté la tabla `crime_scene_report` para encontrar información sobre el asesinato ocurrido en la fecha indicada.

```sql
SELECT *  FROM crime_scene_report
WHERE date = 20180115 AND city = 'SQL City' AND type = 'murder';
```
De la consulta obtuvimos dos testigos que presenciaron el crimen y tiene información sobre el.

![Descripción de la captura o pista](evidencia/paso1_reporte.png)

## Identificando el primer testigo

De acuerdo al reporte, uno de los primeros testigos se llama Annabel y vive en Franklin Ave.
```sql
SELECT * FROM person 
WHERE name like '%Annabel%'
AND address_street_name = 'Franklin Ave';
```
Con esta query encontramos información relacionada sobre la primera testigo. 


![Descripción de la captura o pista](evidencia/paso2_testigo1.png)

## Identificando el segundo testigo

Ademas de Annabel, el reporte indicaba que el segundo testigo vive en Northwestern Dr y en la casa con el número más alto.
```sql
SELECT * FROM person 
WHERE address_street_name = 'Northwestern Dr' 
ORDER BY address_number DESC LIMIT 1;
```
Con esta query encontramos información relacionada sobre el segundo testigo que es Morty Shapiro. 

![Descripción de la captura o pista](evidencia/paso3_testigo2.png)

## Revisando las entrevistas
De los testigos obtuve las transcripciones de las entrevistas para revisar la información que dieron.

```sql
SELECT person.name, interview.transcript FROM person 
JOIN interview ON person.id = interview.person_id
WHERE person.id = 14887 OR person.id = 16371;
```
De la query anterior se obtuvo información importante sobre el sospechoso:
1. El sospechoso es miembro del gimnasio Get Fit Now

2. Su membresía empieza con 48Z

3. Su placa contiene H42W

4. Fue visto en el gimnasio el 9 de enero de 2018

![Descripción de la captura o pista](evidencia/paso4_entrevista_testigos.png)

## Buscar la placa del sospechoso
Con la pista de la placa, consulté la tabla drivers_license.

```sql
SELECT * FROM drivers_license
WHERE plate_number LIKE '%H42%';
```
Luego relacioné la licencia con la tabla person.

```sql
SELECT person.name, drivers_license.id FROM person
JOIN drivers_license ON person.license_id = drivers_license.id
WHERE drivers_license.id = 423327;
```
De estas consultas se obtuvo que la placa pertenece a Jeremy Bowers, quien es el sospechoso del crimen.

![Descripción de la captura o pista](evidencia/paso5_busqueda_sospechoso_carro.png)

## Investigando miembros del gimnasio
Las entrevistas indicaban que ademas de la placa el sospechoso era miembro de Get Fit Now. Por ello, busqué en la tabla get_fit_now_member los miembros del gimnasio y encontré que Jeremy Bowers es miembro.

```sql
SELECT * FROM get_fit_now_member
WHERE id LIKE '48Z%'
AND membership_status = 'gold';
```

![Descripción de la captura o pista](evidencia/paso6_busqueda_gym.png)

Luego verifiqué quién estuvo en el gimnasio el 9 de enero de 2018.

```sql
SELECT * FROM get_fit_now_check_in
WHERE membership_id LIKE '48Z%'
AND check_in_date = 20180109;
```
Esto permitió identificar que Jeremy si estuvo ese dia.

 ![Descripción de la captura o pista](evidencia/paso6_1busqueda_gym_fecha_crimen.png)

## Identificando al asesino
El sospechoso resultó ser Jeremy Bowers.

```sql
INSERT INTO solution VALUES (1, 'Jeremy Bowers');
SELECT value FROM solution;
```

![Descripción de la captura o pista](evidencia/paso7_confirmacion_asesino.png)

## Investigando quién lo contrató
Al revisar la entrevista de Jeremy Bowers descubrí nuevas pistas sobre la persona que lo contrató.

```sql
SELECT * FROM interview 
JOIN person ON interview.person_id = person.id
WHERE person.name = 'Jeremy Bowers';
```
Las pistas indicaban que la persona:

1. Es mujer
2. Tiene cabello rojo
3. Mide entre 65 y 67 pulgadas
4. Conduce un Tesla Model S
5. Asistió 3 veces al evento SQL Symphony Concert en diciembre de 2017

![Descripción de la captura o pista](evidencia/paso8_entrevista_asesino.png)

## Buscando a la persona que lo contrató
Con estas pistas consulté las tablas correspondientes.

```sql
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
```
Esta consulta permitió identificar a Miranda Priestly como la persona que contrató a Jeremy Bowers para cometer el crimen.

![Descripción de la captura o pista](evidencia/paso9_busqueda_involucrado.png)

## Confirmando la solución
Finalmente, con toda la información recopilada, se confirmó que Miranda Priestly es la verdadera autora

```sql
INSERT INTO solution VALUES (1, 'Miranda Priestly');
SELECT value FROM solution;
```

![Descripción de la captura o pista](evidencia/solucion_final.png)
