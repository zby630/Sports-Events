-- Representative quick-login accounts. Append only; existing passwords and assignments are preserved.
SET NAMES utf8mb4;
INSERT INTO sys_user(username,password,real_name,role,student_no,department,college_id,status)
SELECT 'teacher_view','$2b$10$9K20PaabaIQvn5uD95DxvOXy.o8b92t1J4e87MnILSd9bImD12OS.','许明远','TEACHER','G2026010',c.name,c.id,1
FROM college c
WHERE c.id=(SELECT MIN(id) FROM college)
  AND NOT EXISTS (SELECT 1 FROM sys_user WHERE username='teacher_view' OR student_no='G2026010');
