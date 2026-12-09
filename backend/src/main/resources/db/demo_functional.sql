-- 校园体育赛事管理系统：本地功能测试数据
-- 适用版本：已执行 008-project-coaches.sql；已有 admin、teacher1、teacher2 演示账号。
-- 新学生密码均为 123456。只追加【测试】数据，不清空已有数据，不重置已有账号。
-- 可重复导入：既有测试数据和人工修改会保留。赛事日期以第一次导入日为准。
SET NAMES utf8mb4;
SET time_zone = '+08:00';
START TRANSACTION;
SET @test_today = CURRENT_DATE;
SET @test_admin = (SELECT MIN(id) FROM sys_user WHERE username='admin' AND is_deleted=0);
SET @test_coach1 = (SELECT MIN(id) FROM sys_user WHERE username='teacher1' AND role='TEACHER' AND is_deleted=0);
SET @test_coach2 = (SELECT MIN(id) FROM sys_user WHERE username='teacher2' AND role='TEACHER' AND is_deleted=0);
INSERT IGNORE INTO college(name) VALUES ('计算机学院'),('机械学院'),('经济学院');

INSERT INTO sys_user(username,password,real_name,gender,role,student_no,department,college_id,class_name,status)
SELECT 'test_s01','$2b$10$9K20PaabaIQvn5uD95DxvOXy.o8b92t1J4e87MnILSd9bImD12OS.','测试林晨',1,'STUDENT','TEST001',
       '计算机学院',(SELECT id FROM college WHERE name='计算机学院'),'功能测试班',1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username='test_s01' OR student_no='TEST001');
SET @test_s01=(SELECT MIN(id) FROM sys_user WHERE username='test_s01');

INSERT INTO sys_user(username,password,real_name,gender,role,student_no,department,college_id,class_name,status)
SELECT 'test_s02','$2b$10$9K20PaabaIQvn5uD95DxvOXy.o8b92t1J4e87MnILSd9bImD12OS.','测试陈雨',2,'STUDENT','TEST002',
       '计算机学院',(SELECT id FROM college WHERE name='计算机学院'),'功能测试班',1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username='test_s02' OR student_no='TEST002');
SET @test_s02=(SELECT MIN(id) FROM sys_user WHERE username='test_s02');

INSERT INTO sys_user(username,password,real_name,gender,role,student_no,department,college_id,class_name,status)
SELECT 'test_s03','$2b$10$9K20PaabaIQvn5uD95DxvOXy.o8b92t1J4e87MnILSd9bImD12OS.','测试周浩',1,'STUDENT','TEST003',
       '机械学院',(SELECT id FROM college WHERE name='机械学院'),'功能测试班',1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username='test_s03' OR student_no='TEST003');
SET @test_s03=(SELECT MIN(id) FROM sys_user WHERE username='test_s03');

INSERT INTO sys_user(username,password,real_name,gender,role,student_no,department,college_id,class_name,status)
SELECT 'test_s04','$2b$10$9K20PaabaIQvn5uD95DxvOXy.o8b92t1J4e87MnILSd9bImD12OS.','测试李悦',2,'STUDENT','TEST004',
       '机械学院',(SELECT id FROM college WHERE name='机械学院'),'功能测试班',1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username='test_s04' OR student_no='TEST004');
SET @test_s04=(SELECT MIN(id) FROM sys_user WHERE username='test_s04');

INSERT INTO sys_user(username,password,real_name,gender,role,student_no,department,college_id,class_name,status)
SELECT 'test_s05','$2b$10$9K20PaabaIQvn5uD95DxvOXy.o8b92t1J4e87MnILSd9bImD12OS.','测试吴昊',1,'STUDENT','TEST005',
       '经济学院',(SELECT id FROM college WHERE name='经济学院'),'功能测试班',1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username='test_s05' OR student_no='TEST005');
SET @test_s05=(SELECT MIN(id) FROM sys_user WHERE username='test_s05');

INSERT INTO sys_user(username,password,real_name,gender,role,student_no,department,college_id,class_name,status)
SELECT 'test_s06','$2b$10$9K20PaabaIQvn5uD95DxvOXy.o8b92t1J4e87MnILSd9bImD12OS.','测试赵宁',2,'STUDENT','TEST006',
       '经济学院',(SELECT id FROM college WHERE name='经济学院'),'功能测试班',1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username='test_s06' OR student_no='TEST006');
SET @test_s06=(SELECT MIN(id) FROM sys_user WHERE username='test_s06');

INSERT INTO event(event_name,event_type,participation_scope,description,start_date,end_date,
 reg_start_date,reg_end_date,location,organizer,status,create_by)
SELECT '【测试】教练录分演示赛','TRACK_FIELD','OPEN','仅用于本地功能测试，可编辑操作；与正式比赛无关。',
 @test_today,@test_today+INTERVAL 3 DAY,@test_today-INTERVAL 14 DAY,@test_today-INTERVAL 1 DAY,'测试运动场','体育部',3,@test_admin
WHERE NOT EXISTS (SELECT 1 FROM event WHERE event_name='【测试】教练录分演示赛');
SET @test_score_event=(SELECT MIN(id) FROM event WHERE event_name='【测试】教练录分演示赛');

INSERT INTO event(event_name,event_type,participation_scope,description,start_date,end_date,
 reg_start_date,reg_end_date,location,organizer,status,create_by)
SELECT '【测试】学生报名体验赛','TRACK_FIELD','OPEN','仅用于本地功能测试，可编辑操作；与正式比赛无关。',
 @test_today+INTERVAL 7 DAY,@test_today+INTERVAL 8 DAY,@test_today-INTERVAL 1 DAY,@test_today+INTERVAL 6 DAY,'测试运动场','体育部',2,@test_admin
WHERE NOT EXISTS (SELECT 1 FROM event WHERE event_name='【测试】学生报名体验赛');
SET @test_signup_event=(SELECT MIN(id) FROM event WHERE event_name='【测试】学生报名体验赛');

SET @test_score_day=(SELECT start_date FROM event WHERE id=@test_score_event);

INSERT INTO sport_item(event_id,item_name,item_type,gender_limit,participation_mode,
 min_team_size,max_team_size,max_participants,current_participants,result_type,result_unit,sort_rule,
 requires_match,responsible_coach_id,rules,status)
SELECT @test_score_event,'测试100米','TRACK',0,'INDIVIDUAL',1,1,30,0,
 'TIME','秒','ASC',0,@test_coach1,'测试项目，按成绩自动排名，男女均可参加。',1
WHERE NOT EXISTS (SELECT 1 FROM sport_item WHERE event_id=@test_score_event AND item_name='测试100米');
SET @test_run=(SELECT MIN(id) FROM sport_item WHERE event_id=@test_score_event AND item_name='测试100米');

INSERT INTO sport_item(event_id,item_name,item_type,gender_limit,participation_mode,
 min_team_size,max_team_size,max_participants,current_participants,result_type,result_unit,sort_rule,
 requires_match,responsible_coach_id,rules,status)
SELECT @test_score_event,'测试跳远','FIELD',0,'INDIVIDUAL',1,1,30,0,
 'DISTANCE','米','DESC',0,@test_coach1,'测试项目，按成绩自动排名，男女均可参加。',1
WHERE NOT EXISTS (SELECT 1 FROM sport_item WHERE event_id=@test_score_event AND item_name='测试跳远');
SET @test_jump=(SELECT MIN(id) FROM sport_item WHERE event_id=@test_score_event AND item_name='测试跳远');

INSERT INTO sport_item(event_id,item_name,item_type,gender_limit,participation_mode,
 min_team_size,max_team_size,max_participants,current_participants,result_type,result_unit,sort_rule,
 requires_match,responsible_coach_id,rules,status)
SELECT @test_score_event,'测试定点投篮','OTHER',0,'INDIVIDUAL',1,1,30,0,
 'SCORE','个','DESC',0,@test_coach2,'测试项目，按成绩自动排名，男女均可参加。',1
WHERE NOT EXISTS (SELECT 1 FROM sport_item WHERE event_id=@test_score_event AND item_name='测试定点投篮');
SET @test_shoot=(SELECT MIN(id) FROM sport_item WHERE event_id=@test_score_event AND item_name='测试定点投篮');

INSERT INTO sport_item(event_id,item_name,item_type,gender_limit,participation_mode,
 min_team_size,max_team_size,max_participants,current_participants,result_type,result_unit,sort_rule,
 requires_match,responsible_coach_id,rules,status)
SELECT @test_score_event,'测试跳绳（待指派）','OTHER',0,'INDIVIDUAL',1,1,30,0,
 'SCORE','次','DESC',0,NULL,'测试项目，按成绩自动排名，男女均可参加。',1
WHERE NOT EXISTS (SELECT 1 FROM sport_item WHERE event_id=@test_score_event AND item_name='测试跳绳（待指派）');
SET @test_rope=(SELECT MIN(id) FROM sport_item WHERE event_id=@test_score_event AND item_name='测试跳绳（待指派）');

INSERT INTO sport_item(event_id,item_name,item_type,gender_limit,participation_mode,
 min_team_size,max_team_size,max_participants,current_participants,result_type,result_unit,sort_rule,
 requires_match,responsible_coach_id,rules,status)
SELECT @test_signup_event,'测试个人跳绳','OTHER',0,'INDIVIDUAL',1,1,30,0,
 'SCORE','次','DESC',0,NULL,'测试项目，按成绩自动排名，男女均可参加。',1
WHERE NOT EXISTS (SELECT 1 FROM sport_item WHERE event_id=@test_signup_event AND item_name='测试个人跳绳');
SET @test_signup_solo=(SELECT MIN(id) FROM sport_item WHERE event_id=@test_signup_event AND item_name='测试个人跳绳');

INSERT INTO sport_item(event_id,item_name,item_type,gender_limit,participation_mode,
 min_team_size,max_team_size,max_participants,current_participants,result_type,result_unit,sort_rule,
 requires_match,responsible_coach_id,rules,status)
SELECT @test_signup_event,'测试双人接力','TRACK',0,'TEAM',2,2,30,0,
 'TIME','秒','ASC',0,NULL,'测试项目，按成绩自动排名，男女均可参加。',1
WHERE NOT EXISTS (SELECT 1 FROM sport_item WHERE event_id=@test_signup_event AND item_name='测试双人接力');
SET @test_signup_team=(SELECT MIN(id) FROM sport_item WHERE event_id=@test_signup_event AND item_name='测试双人接力');

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_run,u.id,2,u.department,u.college_id,@test_admin,NOW(),'测试数据：已审核，可录入成绩'
FROM sys_user u WHERE u.id=@test_s01 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_run AND user_id=@test_s01);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_run AND r.user_id=@test_s01
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_run,u.id,2,u.department,u.college_id,@test_admin,NOW(),'测试数据：已审核，可录入成绩'
FROM sys_user u WHERE u.id=@test_s03 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_run AND user_id=@test_s03);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_run AND r.user_id=@test_s03
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_run,u.id,2,u.department,u.college_id,@test_admin,NOW(),'测试数据：已审核，可录入成绩'
FROM sys_user u WHERE u.id=@test_s05 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_run AND user_id=@test_s05);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_run AND r.user_id=@test_s05
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_jump,u.id,2,u.department,u.college_id,@test_admin,NOW(),'测试数据：已审核，可录入成绩'
FROM sys_user u WHERE u.id=@test_s02 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_jump AND user_id=@test_s02);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_jump AND r.user_id=@test_s02
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_jump,u.id,2,u.department,u.college_id,@test_admin,NOW(),'测试数据：已审核，可录入成绩'
FROM sys_user u WHERE u.id=@test_s04 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_jump AND user_id=@test_s04);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_jump AND r.user_id=@test_s04
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_jump,u.id,2,u.department,u.college_id,@test_admin,NOW(),'测试数据：已审核，可录入成绩'
FROM sys_user u WHERE u.id=@test_s06 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_jump AND user_id=@test_s06);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_jump AND r.user_id=@test_s06
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_shoot,u.id,2,u.department,u.college_id,@test_admin,NOW(),'测试数据：已审核，可录入成绩'
FROM sys_user u WHERE u.id=@test_s01 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_shoot AND user_id=@test_s01);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_shoot AND r.user_id=@test_s01
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_shoot,u.id,2,u.department,u.college_id,@test_admin,NOW(),'测试数据：已审核，可录入成绩'
FROM sys_user u WHERE u.id=@test_s04 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_shoot AND user_id=@test_s04);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_shoot AND r.user_id=@test_s04
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_shoot,u.id,2,u.department,u.college_id,@test_admin,NOW(),'测试数据：已审核，可录入成绩'
FROM sys_user u WHERE u.id=@test_s05 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_shoot AND user_id=@test_s05);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_shoot AND r.user_id=@test_s05
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_rope,u.id,2,u.department,u.college_id,@test_admin,NOW(),'测试数据：已审核，可录入成绩'
FROM sys_user u WHERE u.id=@test_s02 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_rope AND user_id=@test_s02);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_rope AND r.user_id=@test_s02
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_rope,u.id,2,u.department,u.college_id,@test_admin,NOW(),'测试数据：已审核，可录入成绩'
FROM sys_user u WHERE u.id=@test_s03 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_rope AND user_id=@test_s03);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_rope AND r.user_id=@test_s03
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_rope,u.id,2,u.department,u.college_id,@test_admin,NOW(),'测试数据：已审核，可录入成绩'
FROM sys_user u WHERE u.id=@test_s06 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_rope AND user_id=@test_s06);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_rope AND r.user_id=@test_s06
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO schedule(event_id,sport_item_id,schedule_name,round_no,group_no,match_date,
 start_time,end_time,location,status,matches_published,remark)
SELECT @test_score_event,@test_run,'录分演示场',1,'测试组',@test_score_day,'09:00:00','10:00:00',
 '测试专用场地-录分演示场',3,0,'【测试】可在未开始的赛程中修改项目负责人'
WHERE NOT EXISTS (SELECT 1 FROM schedule WHERE event_id=@test_score_event AND sport_item_id=@test_run AND schedule_name='录分演示场');

INSERT INTO schedule(event_id,sport_item_id,schedule_name,round_no,group_no,match_date,
 start_time,end_time,location,status,matches_published,remark)
SELECT @test_score_event,@test_jump,'负责人改派演示场',1,'测试组',@test_score_day+INTERVAL 1 DAY,'09:00:00','10:00:00',
 '测试专用场地-负责人改派演示场',1,0,'【测试】可在未开始的赛程中修改项目负责人'
WHERE NOT EXISTS (SELECT 1 FROM schedule WHERE event_id=@test_score_event AND sport_item_id=@test_jump AND schedule_name='负责人改派演示场');

INSERT INTO schedule(event_id,sport_item_id,schedule_name,round_no,group_no,match_date,
 start_time,end_time,location,status,matches_published,remark)
SELECT @test_score_event,@test_shoot,'投篮演示场',1,'测试组',@test_score_day,'14:00:00','15:00:00',
 '测试专用场地-投篮演示场',2,0,'【测试】可在未开始的赛程中修改项目负责人'
WHERE NOT EXISTS (SELECT 1 FROM schedule WHERE event_id=@test_score_event AND sport_item_id=@test_shoot AND schedule_name='投篮演示场');

INSERT INTO schedule(event_id,sport_item_id,schedule_name,round_no,group_no,match_date,
 start_time,end_time,location,status,matches_published,remark)
SELECT @test_score_event,@test_rope,'待指派负责人演示场',1,'测试组',@test_score_day+INTERVAL 1 DAY,'15:00:00','16:00:00',
 '测试专用场地-待指派负责人演示场',1,0,'【测试】可在未开始的赛程中修改项目负责人'
WHERE NOT EXISTS (SELECT 1 FROM schedule WHERE event_id=@test_score_event AND sport_item_id=@test_rope AND schedule_name='待指派负责人演示场');

INSERT INTO result(event_id,sport_item_id,registration_id,user_id,score,score_unit,result_type,
 result_status,ranking,points,is_record,published,recorder_id,record_by,record_time,remark)
SELECT @test_score_event,@test_run,r.id,@test_s01,12.8,'秒','TIME','NORMAL',1,0,0,0,
 @test_coach1,@test_coach1,NOW(),'【测试】可修改的初始成绩'
FROM registration r WHERE r.sport_item_id=@test_run AND r.user_id=@test_s01 AND r.is_deleted=0
AND NOT EXISTS (SELECT 1 FROM result WHERE sport_item_id=@test_run AND user_id=@test_s01);

INSERT INTO result(event_id,sport_item_id,registration_id,user_id,score,score_unit,result_type,
 result_status,ranking,points,is_record,published,recorder_id,record_by,record_time,remark)
SELECT @test_score_event,@test_jump,r.id,@test_s02,5.6,'米','DISTANCE','NORMAL',1,0,0,0,
 @test_coach1,@test_coach1,NOW(),'【测试】可修改的初始成绩'
FROM registration r WHERE r.sport_item_id=@test_jump AND r.user_id=@test_s02 AND r.is_deleted=0
AND NOT EXISTS (SELECT 1 FROM result WHERE sport_item_id=@test_jump AND user_id=@test_s02);

INSERT INTO result(event_id,sport_item_id,registration_id,user_id,score,score_unit,result_type,
 result_status,ranking,points,is_record,published,recorder_id,record_by,record_time,remark)
SELECT @test_score_event,@test_shoot,r.id,@test_s04,16,'个','SCORE','NORMAL',1,0,0,1,
 @test_coach2,@test_coach2,NOW(),'【测试】可修改的初始成绩'
FROM registration r WHERE r.sport_item_id=@test_shoot AND r.user_id=@test_s04 AND r.is_deleted=0
AND NOT EXISTS (SELECT 1 FROM result WHERE sport_item_id=@test_shoot AND user_id=@test_s04);

INSERT INTO news(title,news_type,content,event_id,is_top,view_count,publish_time,status,create_by)
SELECT '【测试】录分演示赛通知','NOTICE','## 测试赛事说明
这是本地测试通知。
- teacher1 负责测试100米和测试跳远。
- teacher2 负责测试定点投篮。
- 草稿与已下架资讯对学生不可见。',@test_score_event,0,0,NOW()-INTERVAL 1 HOUR,1,@test_admin
WHERE NOT EXISTS (SELECT 1 FROM news WHERE title='【测试】录分演示赛通知');

INSERT INTO news(title,news_type,content,event_id,is_top,view_count,publish_time,status,create_by)
SELECT '【测试】可编辑的新闻草稿','NEWS','## 请尝试编辑并发布
将本段内容改为你的测试新闻，然后点击“保存并发布”。',@test_score_event,0,0,NULL,0,@test_admin
WHERE NOT EXISTS (SELECT 1 FROM news WHERE title='【测试】可编辑的新闻草稿');

INSERT INTO news(title,news_type,content,event_id,is_top,view_count,publish_time,status,create_by)
SELECT '【测试】可重新发布的公告','ANNOUNCEMENT','这是已下架公告，用来测试重新发布和权限控制。',@test_score_event,0,0,NOW()-INTERVAL 2 HOUR,2,@test_admin
WHERE NOT EXISTS (SELECT 1 FROM news WHERE title='【测试】可重新发布的公告');

INSERT INTO news(title,news_type,content,event_id,is_top,view_count,publish_time,status,create_by)
SELECT '【测试】明日定时提醒','NOTICE','这条提醒已设置为明日显示，当前学生和教练看不到。',@test_score_event,0,0,NOW()+INTERVAL 1 DAY,1,@test_admin
WHERE NOT EXISTS (SELECT 1 FROM news WHERE title='【测试】明日定时提醒');

UPDATE sport_item p SET current_participants=(SELECT COUNT(*) FROM registration r
 WHERE r.sport_item_id=p.id AND r.is_deleted=0 AND r.status IN (1,2))
WHERE p.event_id IN (@test_score_event,@test_signup_event);
COMMIT;
SELECT '测试数据已准备',@test_score_event AS score_event_id,@test_signup_event AS signup_event_id;
