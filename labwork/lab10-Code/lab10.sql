.read lab10_data.sql


CREATE TABLE bluedog AS
  SELECT color, pet FROM students where color = 'blue' and pet = 'dog';

CREATE TABLE bluedog_songs AS
  SELECT color, pet, song FROM students where color = 'blue' and pet = 'dog';


CREATE TABLE smallest_int_having AS
  SELECT time, smallest FROM students group by smallest HAVING count(* ) = 1;


CREATE TABLE matchmaker AS
  SELECT a.pet, a.song, a.color, b.color FROM students AS a, students AS b WHERE a.time < b.time AND a.pet = b.pet AND a.song = b.song;


CREATE TABLE sevens AS
  SELECT seven FROM students, numbers WHERE students.time = numbers.time AND number = 7 AND "7" = 'True';


CREATE TABLE avg_difference AS
  SELECT round(avg(abs(number - smallest))) FROM students;



CREATE TABLE q1_avg AS
  SELECT AVG(ai_q1) AS avg_ai_q1,
         AVG(midterm) AS avg_midterm
  FROM lab0;


CREATE TABLE q1_correlation AS
  SELECT
    SUM((ai_q1 - avg_ai_q1) * (midterm - avg_midterm))
    /
    SQRT(
      SUM((ai_q1 - avg_ai_q1) * (ai_q1 - avg_ai_q1))
      *
      SUM((midterm - avg_midterm) * (midterm - avg_midterm))
    ) AS ai_q1_correlation
  FROM lab0, q1_avg;

 CREATE TABLE q2_avg AS
  SELECT AVG(ai_q2) AS avg_ai_q2,
         AVG(midterm) AS avg_midterm
  FROM lab0;


CREATE TABLE q2_correlation AS
  SELECT
    SUM((ai_q2 - avg_ai_q2) * (midterm - avg_midterm))
    /
    SQRT(
      SUM((ai_q2 - avg_ai_q2) * (ai_q2 - avg_ai_q2))
      *
      SUM((midterm - avg_midterm) * (midterm - avg_midterm))
    ) AS ai_q2_correlation
  FROM lab0, q2_avg;

CREATE TABLE q3_avg AS
  SELECT AVG(ai_q3) AS avg_ai_q3,
         AVG(midterm) AS avg_midterm
  FROM lab0;

CREATE TABLE q3_correlation AS
  SELECT
    SUM((ai_q3 - avg_ai_q3) * (midterm - avg_midterm))
    /
    SQRT(
      SUM((ai_q3 - avg_ai_q3) * (ai_q3 - avg_ai_q3))
      *
      SUM((midterm - avg_midterm) * (midterm - avg_midterm))
    ) AS ai_q3_correlation
  FROM lab0, q3_avg;


CREATE TABLE q4_avg AS
  SELECT AVG(ai_q4) AS avg_ai_q4,
         AVG(midterm) AS avg_midterm
  FROM lab0;

CREATE TABLE q4_correlation AS
  SELECT
    SUM((ai_q4 - avg_ai_q4) * (midterm - avg_midterm))
    /
    SQRT(
      SUM((ai_q4 - avg_ai_q4) * (ai_q4 - avg_ai_q4))
      *
      SUM((midterm - avg_midterm) * (midterm - avg_midterm))
    ) AS ai_q4_correlation
  FROM lab0, q4_avg;


CREATE TABLE correlation AS
  SELECT ai_q1_correlation,
         ai_q2_correlation,
         ai_q3_correlation,
         ai_q4_correlation
  FROM q1_correlation, q2_correlation,
       q3_correlation, q4_correlation;
  
