.read hw10_data.sql

-- The size of each dog
CREATE TABLE size_of_dogs AS
  SELECT name, size FROM dogs, sizes WHERE height <= max AND height > min;


-- All dogs with parents ordered by decreasing height of their parent
CREATE TABLE by_parent_height AS
  SELECT child AS name FROM parents, dogs WHERE parent = name order by height DESC;


-- Sentences about siblings that are the same size
CREATE TABLE helper AS
  SELECT a.child AS fir, b.child AS sec FROM parents AS a, parents AS b WHERE a.parent = b.parent AND a.child < b.child;

CREATE TABLE sentences AS
  SELECT 'The two siblings, '||h.fir||' plus '||h.sec||' have the same size: '||a.size 
  FROM helper AS h, size_of_dogs AS a, size_of_dogs AS b
  WHERE h.fir = a.name AND h.sec = b.name AND a.size = b.size;

-- The almighty midterm score of the SICP'26 students
CREATE TABLE midterm_almighty AS
  SELECT MAX(p1_wwpd)
       + MAX(p2_env)
       + MAX(p3_lists)
       + MAX(p4_generators)
       + MAX(p5_control)
       + MAX(p6_trees)
       + MAX(p7_functions)
       + MAX(p8_bonus)
  FROM midterm;


-- The total score distribution of SICP'26 midterm exam
CREATE TABLE midterm_distribution AS
  SELECT 
    FLOOR(total / 10) * 10 AS score,
    count(*) AS count
  FROM midterm
  GROUP BY FLOOR(total / 10) * 10
  ORDER BY score DESC;