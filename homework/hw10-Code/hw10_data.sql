CREATE TABLE parents AS
  SELECT 'abraham' AS parent, 'barack' AS child UNION
  SELECT 'abraham'          , 'clinton'         UNION
  SELECT 'delano'           , 'herbert'         UNION
  SELECT 'fillmore'         , 'abraham'         UNION
  SELECT 'fillmore'         , 'delano'          UNION
  SELECT 'fillmore'         , 'grover'          UNION
  SELECT 'eisenhower'       , 'fillmore';

CREATE TABLE dogs AS
  SELECT 'abraham' AS name, 'long' AS fur, 26 AS height UNION
  SELECT 'barack'         , 'short'      , 52           UNION
  SELECT 'clinton'        , 'long'       , 47           UNION
  SELECT 'delano'         , 'long'       , 46           UNION
  SELECT 'eisenhower'     , 'short'      , 35           UNION
  SELECT 'fillmore'       , 'curly'      , 32           UNION
  SELECT 'grover'         , 'short'      , 28           UNION
  SELECT 'herbert'        , 'curly'      , 31;

CREATE TABLE sizes AS
  SELECT 'toy' AS size, 24 AS min, 28 AS max UNION
  SELECT 'mini'       , 28       , 35        UNION
  SELECT 'medium'     , 35       , 45        UNION
  SELECT 'standard'   , 45       , 60;

CREATE TABLE midterm AS
  SELECT 102 AS student_id, 8 AS p1_wwpd, 3.5 AS p2_env, 1 AS p3_lists, 4 AS p4_generators, 6.5 AS p5_control, 2 AS p6_trees, 0 AS p7_functions, 3 AS p8_bonus, 28 AS total
  UNION
  SELECT 119, 5, 0, 0, 0, 2, 0, 0, 2, 9
  UNION
  SELECT 12, 15, 7.5, 13, 10, 14, 17, 9, 2, 87.5
  UNION
  SELECT 54, 5, 9, 12, 8.5, 14, 2, 10, 2, 62.5
  UNION
  SELECT 22, 11, 1, 10, 8, 15, 19, 13, 3, 80
  UNION
  SELECT 112, 5, 1, 7, 0, 4, 0, 4, 1, 22
  UNION
  SELECT 118, 1, 0, 6, 0, 4, 0, 0, 3, 14
  UNION
  SELECT 30, 12, 10, 6, 8, 11, 15, 10, 3, 75
  UNION
  SELECT 100, 3, 0, 9, 2, 9, 3, 1, 2, 29
  UNION
  SELECT 0, 14, 10, 15, 10, 15, 20, 15, 1, 100
  UNION
  SELECT 71, 11, 1.5, 10, 2, 11, 1, 10, 2, 48.5
  UNION
  SELECT 79, 9, 3, 8, 5, 12, 1, 7, 1, 46
  UNION
  SELECT 91, 7, 0, 10, 0, 9, 9, 0, 2, 37
  UNION
  SELECT 56, 13, 6, 12, 9, 11, 4, 4, 1, 60
  UNION
  SELECT 114, 4, 0, 3, 3, 0, 2, 4.5, 1, 17.5
  UNION
  SELECT 8, 11, 10, 14.5, 10, 14, 14, 15, 2, 90.5
  UNION
  SELECT 38, 12, 10, 10, 9, 15, 9, 5, 2, 72
  UNION
  SELECT 58, 14, 7.5, 13, 7, 9, 5, 1, 3, 59.5
  UNION
  SELECT 105, 3, 0, 8, 2, 8.5, 2, 0, 2, 25.5
  UNION
  SELECT 51, 10, 1, 11, 8, 12, 15, 3, 3, 63
  UNION
  SELECT 44, 10, 10, 15, 1, 3, 17, 11, 2, 69
  UNION
  SELECT 96, 10, 2.5, 7, 5, 3.5, 5, 0, 1, 34
  UNION
  SELECT 75, 5, 10, 2, 7, 12, 7, 1, 3, 47
  UNION
  SELECT 62, 11, 4.5, 10, 8, 11.5, 9, 1, 2, 57
  UNION
  SELECT 83, 8, 4, 9, 5, 8.5, 6, 0, 3, 43.5
  UNION
  SELECT 2, 12, 8.5, 15, 8, 15, 20, 15, 1, 94.5
  UNION
  SELECT 29, 12, 3, 12, 7, 14, 17, 9, 1, 75
  UNION
  SELECT 13, 14, 5.5, 13, 10, 15, 18, 8, 3, 86.5
  UNION
  SELECT 37, 7, 1.5, 7, 9, 14, 20, 12, 2, 72.5
  UNION
  SELECT 3, 14, 7.5, 13, 9, 15, 20, 14, 2, 94.5
  UNION
  SELECT 32, 11, 7.5, 4, 8, 15, 16, 10, 3, 74.5
  UNION
  SELECT 76, 10, 10, 11, 0, 6, 5, 3, 2, 47
  UNION
  SELECT 60, 10, 6, 10, 8, 13, 8, 1, 1, 57
  UNION
  SELECT 97, 11, 0, 2, 0, 4, 8, 6.5, 2, 33.5
  UNION
  SELECT 14, 12, 10, 14, 6, 14, 19, 11, 0, 86
  UNION
  SELECT 111, 10, 0, 3, 0, 8, 0, 0, 1, 22
  UNION
  SELECT 69, 13, 8.5, 9, 6, 6, 4, 1, 2, 49.5
  UNION
  SELECT 72, 10, 3, 10, 1, 9, 6, 7, 2, 48
  UNION
  SELECT 6, 14, 9, 13, 8, 14, 20, 12, 2, 92
  UNION
  SELECT 10, 14, 6.5, 12, 9, 15, 19, 11, 2, 88.5
  UNION
  SELECT 25, 7, 5, 13, 10, 13, 13, 12, 3, 76
  UNION
  SELECT 63, 11, 0.5, 9, 8, 6, 13, 7, 2, 56.5
  UNION
  SELECT 33, 9, 1.5, 13, 10, 15, 14.5, 9, 2, 74
  UNION
  SELECT 20, 13, 4, 15, 8, 13.5, 17, 7, 3, 80.5
  UNION
  SELECT 7, 13, 7, 13, 9, 12, 20, 14, 3, 91
  UNION
  SELECT 64, 4, 0, 10, 7, 14, 8, 11, 2, 56
  UNION
  SELECT 27, 14, 9, 12, 7, 12.5, 14, 5, 2, 75.5
  UNION
  SELECT 34, 12, 2.5, 12, 9, 11, 14, 10, 3, 73.5
  UNION
  SELECT 48, 9, 7, 11, 6, 15, 8, 7, 3, 66
  UNION
  SELECT 67, 11, 2, 0, 0, 13, 17, 4, 3, 50
  UNION
  SELECT 39, 14, 10, 1, 8, 14, 12, 7.5, 3, 69.5
  UNION
  SELECT 115, 4, 2.5, 5, 0, 3, 0, 0, 1, 15.5
  UNION
  SELECT 17, 10, 10, 9, 10, 13, 16, 11, 3, 82
  UNION
  SELECT 90, 9, 3, 2, 6, 7, 0, 9, 2, 38
  UNION
  SELECT 21, 12, 5.5, 13, 9, 13, 15, 10, 3, 80.5
  UNION
  SELECT 55, 13, 1, 10, 5, 11, 12, 7, 3, 62
  UNION
  SELECT 35, 14, 9, 11, 6, 11, 9, 10, 3, 73
  UNION
  SELECT 18, 14, 10, 8, 6, 14, 16, 11, 3, 82
  UNION
  SELECT 68, 9, 5, 11, 6, 1, 8, 7, 3, 50
  UNION
  SELECT 42, 13, 9.5, 11, 5, 12.5, 10, 5, 3, 69
  UNION
  SELECT 4, 12, 10, 15, 9, 14.5, 19, 11, 3, 93.5
  UNION
  SELECT 106, 6, 2, 0, 6, 4.5, 0, 4, 2, 24.5
  UNION
  SELECT 46, 12, 7, 15, 0, 14, 5, 11, 3, 67
  UNION
  SELECT 77, 6, 6.5, 8, 4, 10.5, 3, 5.5, 3, 46.5
  UNION
  SELECT 113, 8, 0, 0, 0, 7, 1, 0, 2, 18
  UNION
  SELECT 110, 9, 3.5, 1, 1, 4, 3, 0, 1, 22.5
  UNION
  SELECT 59, 11, 3.5, 9, 5, 11.5, 11, 6, 1, 58
  UNION
  SELECT 61, 9, 0, 11, 7, 14, 12, 4, 0, 57
  UNION
  SELECT 11, 13, 10, 12, 8, 14, 19, 9, 3, 88
  UNION
  SELECT 57, 10, 2.5, 8, 7, 10, 13, 7, 2, 59.5
  UNION
  SELECT 23, 13, 7.5, 15, 10, 13, 13, 5, 2, 78.5
  UNION
  SELECT 101, 11, 0.5, 8, 1, 2, 3, 0, 3, 28.5
  UNION
  SELECT 52, 11, 7.5, 11, 7, 13, 11, 0, 2, 62.5
  UNION
  SELECT 1, 14, 10, 11, 10, 14, 20, 14, 3, 96
  UNION
  SELECT 66, 9, 6.5, 10, 6, 7, 2, 7, 3, 50.5
  UNION
  SELECT 40, 11, 6.5, 12, 6, 10, 15, 7, 2, 69.5
  UNION
  SELECT 5, 14, 8, 14, 9, 15, 20, 12, 1, 93
  UNION
  SELECT 19, 13, 8, 15, 10, 12, 17, 4, 3, 82
  UNION
  SELECT 16, 12, 7, 11, 9, 11, 19, 12, 3, 84
  UNION
  SELECT 81, 5, 2.5, 8, 9, 4, 10, 3, 3, 44.5
  UNION
  SELECT 26, 11, 10, 11, 9, 13, 9, 10, 3, 76
  UNION
  SELECT 41, 12, 7.5, 11, 9, 14, 7, 6, 3, 69.5
  UNION
  SELECT 88, 7, 1, 8, 6, 9, 4, 2, 3, 40
  UNION
  SELECT 9, 14, 10, 13, 9, 12, 17, 12, 3, 90
  UNION
  SELECT 107, 10, 0, 2, 2, 7, 0, 0, 3, 24
  UNION
  SELECT 86, 9, 1, 2, 3, 6, 8, 10, 3, 42
  UNION
  SELECT 49, 11, 9, 15, 5, 5, 16, 1, 2, 64
  UNION
  SELECT 70, 10, 3.5, 10, 9, 11, 3, 0, 3, 49.5
  UNION
  SELECT 93, 11, 1.5, 10, 1, 7.5, 1, 0, 2, 34
  UNION
  SELECT 31, 12, 10, 10, 9, 7.5, 19, 5, 2, 74.5
  UNION
  SELECT 82, 9, 5.5, 1, 8, 4, 8, 6, 3, 44.5
  UNION
  SELECT 45, 4, 9, 10, 8, 11.5, 17, 7, 2, 68.5
  UNION
  SELECT 104, 10, 0, 3, 1, 6, 3, 0, 3, 26
  UNION
  SELECT 53, 12, 4.5, 7, 0, 14, 16, 6, 3, 62.5
  UNION
  SELECT 78, 6, 0, 11, 6, 10.5, 9, 2, 2, 46.5
  UNION
  SELECT 103, 5, 0, 5, 2, 9, 2, 2, 2, 27
  UNION
  SELECT 92, 12, 0, 7, 3, 4, 8, 0, 2, 36
  UNION
  SELECT 15, 11, 10, 13, 6, 13, 20, 10, 3, 86
  UNION
  SELECT 80, 8, 2.5, 1, 9, 7, 11, 4, 3, 45.5
  UNION
  SELECT 65, 10, 7, 7, 1, 10, 9, 6, 3, 53
  UNION
  SELECT 117, 3, 2.5, 1, 0, 4, 2, 0, 2, 14.5
  UNION
  SELECT 43, 13, 0, 4, 8, 13, 18, 10, 3, 69
  UNION
  SELECT 89, 9, 8.5, 9, 1, 7, 3, 1, 1, 39.5
  UNION
  SELECT 47, 10, 8, 12, 5, 10, 8, 11, 3, 67
  UNION
  SELECT 24, 13, 2.5, 12, 7, 13, 18, 9, 3, 77.5
  UNION
  SELECT 85, 9, 2.5, 10, 3, 9, 6, 1, 2, 42.5
  UNION
  SELECT 87, 12, 6.5, 1, 0, 5, 12, 2, 3, 41.5
  UNION
  SELECT 109, 6, 0, 3, 0, 6, 4, 2, 2, 23
  UNION
  SELECT 50, 11, 6, 13, 9, 6, 6, 11, 1, 63
  UNION
  SELECT 98, 8, 3, 6, 1, 5, 3, 1, 2, 29
  UNION
  SELECT 84, 11, 5.5, 3, 5, 9.5, 5, 2, 2, 43
  UNION
  SELECT 108, 6, 0, 4, 2, 4, 4, 1, 3, 24
  UNION
  SELECT 94, 6, 0, 9, 3, 4, 7, 3, 2, 34
  UNION
  SELECT 36, 13, 8, 15, 8, 5, 19, 4, 1, 73
  UNION
  SELECT 28, 6, 10, 12, 9, 13.5, 15, 9, 1, 75.5
  UNION
  SELECT 99, 10, 0, 5, 4, 7, 1, 0, 2, 29
  UNION
  SELECT 95, 11, 3, 9, 3, 5, 0, 1, 2, 34
  UNION
  SELECT 73, 8, 3, 6, 4, 13, 6, 5, 3, 48
  UNION
  SELECT 74, 9, 4, 9, 1, 11, 10, 1, 2, 47
  UNION
  SELECT 116, 5, 0, 7, 0, 2, 0, 0, 1, 15;
