-- 校园体育赛事管理系统：本地功能测试数据
-- 适用版本：已执行 008-project-coaches.sql；已有 admin、teacher1、teacher2 演示账号。
-- 新学生密码均为123456。只追加校园赛事资料，不清空已有数据，不重置已有账号。
-- 旧版资料先执行009-campus-content.sql，再导入本脚本，避免重复创建。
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
SELECT 'test_s01','$2b$10$9K20PaabaIQvn5uD95DxvOXy.o8b92t1J4e87MnILSd9bImD12OS.','林晨',1,'STUDENT','2025010101',
       '计算机学院',(SELECT id FROM college WHERE name='计算机学院'),'2025级1班',1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username='test_s01' OR student_no='2025010101');
SET @test_s01=(SELECT MIN(id) FROM sys_user WHERE username='test_s01');

INSERT INTO sys_user(username,password,real_name,gender,role,student_no,department,college_id,class_name,status)
SELECT 'test_s02','$2b$10$9K20PaabaIQvn5uD95DxvOXy.o8b92t1J4e87MnILSd9bImD12OS.','陈雨',2,'STUDENT','2025010102',
       '计算机学院',(SELECT id FROM college WHERE name='计算机学院'),'2025级1班',1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username='test_s02' OR student_no='2025010102');
SET @test_s02=(SELECT MIN(id) FROM sys_user WHERE username='test_s02');

INSERT INTO sys_user(username,password,real_name,gender,role,student_no,department,college_id,class_name,status)
SELECT 'test_s03','$2b$10$9K20PaabaIQvn5uD95DxvOXy.o8b92t1J4e87MnILSd9bImD12OS.','周浩',1,'STUDENT','2025020101',
       '机械学院',(SELECT id FROM college WHERE name='机械学院'),'2025级1班',1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username='test_s03' OR student_no='2025020101');
SET @test_s03=(SELECT MIN(id) FROM sys_user WHERE username='test_s03');

INSERT INTO sys_user(username,password,real_name,gender,role,student_no,department,college_id,class_name,status)
SELECT 'test_s04','$2b$10$9K20PaabaIQvn5uD95DxvOXy.o8b92t1J4e87MnILSd9bImD12OS.','李悦',2,'STUDENT','2025020102',
       '机械学院',(SELECT id FROM college WHERE name='机械学院'),'2025级1班',1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username='test_s04' OR student_no='2025020102');
SET @test_s04=(SELECT MIN(id) FROM sys_user WHERE username='test_s04');

INSERT INTO sys_user(username,password,real_name,gender,role,student_no,department,college_id,class_name,status)
SELECT 'test_s05','$2b$10$9K20PaabaIQvn5uD95DxvOXy.o8b92t1J4e87MnILSd9bImD12OS.','吴昊',1,'STUDENT','2025030101',
       '经济学院',(SELECT id FROM college WHERE name='经济学院'),'2025级1班',1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username='test_s05' OR student_no='2025030101');
SET @test_s05=(SELECT MIN(id) FROM sys_user WHERE username='test_s05');

INSERT INTO sys_user(username,password,real_name,gender,role,student_no,department,college_id,class_name,status)
SELECT 'test_s06','$2b$10$9K20PaabaIQvn5uD95DxvOXy.o8b92t1J4e87MnILSd9bImD12OS.','赵宁',2,'STUDENT','2025030102',
       '经济学院',(SELECT id FROM college WHERE name='经济学院'),'2025级1班',1
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username='test_s06' OR student_no='2025030102');
SET @test_s06=(SELECT MIN(id) FROM sys_user WHERE username='test_s06');

INSERT INTO event(event_name,event_type,participation_scope,description,start_date,end_date,
 reg_start_date,reg_end_date,location,organizer,status,create_by)
SELECT '冬季校园体育邀请赛','TRACK_FIELD','OPEN','面向在校学生开展个人及团队体育竞赛，参赛选手须完成报名和资格审核后参加比赛。',
 @test_today,@test_today+INTERVAL 3 DAY,@test_today-INTERVAL 14 DAY,@test_today-INTERVAL 1 DAY,'东区田径场','体育部',3,@test_admin
WHERE NOT EXISTS (SELECT 1 FROM event WHERE event_name='冬季校园体育邀请赛');
SET @test_score_event=(SELECT MIN(id) FROM event WHERE event_name='冬季校园体育邀请赛');

INSERT INTO event(event_name,event_type,participation_scope,description,start_date,end_date,
 reg_start_date,reg_end_date,location,organizer,status,create_by)
SELECT '迎新趣味运动会','TRACK_FIELD','OPEN','面向在校学生开展个人及团队体育竞赛，参赛选手须完成报名和资格审核后参加比赛。',
 @test_today+INTERVAL 7 DAY,@test_today+INTERVAL 8 DAY,@test_today-INTERVAL 1 DAY,@test_today+INTERVAL 6 DAY,'东区田径场','体育部',2,@test_admin
WHERE NOT EXISTS (SELECT 1 FROM event WHERE event_name='迎新趣味运动会');
SET @test_signup_event=(SELECT MIN(id) FROM event WHERE event_name='迎新趣味运动会');

SET @test_score_day=(SELECT start_date FROM event WHERE id=@test_score_event);

INSERT INTO sport_item(event_id,item_name,item_type,gender_limit,participation_mode,
 min_team_size,max_team_size,max_participants,current_participants,result_type,result_unit,sort_rule,
 requires_match,responsible_coach_id,rules,status)
SELECT @test_score_event,'100米短跑','TRACK',0,'INDIVIDUAL',1,1,30,0,
 'TIME','秒','ASC',0,@test_coach1,'男女均可报名，按项目成绩和竞赛规则计算名次。',1
WHERE NOT EXISTS (SELECT 1 FROM sport_item WHERE event_id=@test_score_event AND item_name='100米短跑');
SET @test_run=(SELECT MIN(id) FROM sport_item WHERE event_id=@test_score_event AND item_name='100米短跑');

INSERT INTO sport_item(event_id,item_name,item_type,gender_limit,participation_mode,
 min_team_size,max_team_size,max_participants,current_participants,result_type,result_unit,sort_rule,
 requires_match,responsible_coach_id,rules,status)
SELECT @test_score_event,'立定跳远','FIELD',0,'INDIVIDUAL',1,1,30,0,
 'DISTANCE','米','DESC',0,@test_coach1,'男女均可报名，按项目成绩和竞赛规则计算名次。',1
WHERE NOT EXISTS (SELECT 1 FROM sport_item WHERE event_id=@test_score_event AND item_name='立定跳远');
SET @test_jump=(SELECT MIN(id) FROM sport_item WHERE event_id=@test_score_event AND item_name='立定跳远');

INSERT INTO sport_item(event_id,item_name,item_type,gender_limit,participation_mode,
 min_team_size,max_team_size,max_participants,current_participants,result_type,result_unit,sort_rule,
 requires_match,responsible_coach_id,rules,status)
SELECT @test_score_event,'定点投篮','OTHER',0,'INDIVIDUAL',1,1,30,0,
 'SCORE','个','DESC',0,@test_coach2,'男女均可报名，按项目成绩和竞赛规则计算名次。',1
WHERE NOT EXISTS (SELECT 1 FROM sport_item WHERE event_id=@test_score_event AND item_name='定点投篮');
SET @test_shoot=(SELECT MIN(id) FROM sport_item WHERE event_id=@test_score_event AND item_name='定点投篮');

INSERT INTO sport_item(event_id,item_name,item_type,gender_limit,participation_mode,
 min_team_size,max_team_size,max_participants,current_participants,result_type,result_unit,sort_rule,
 requires_match,responsible_coach_id,rules,status)
SELECT @test_score_event,'一分钟跳绳','OTHER',0,'INDIVIDUAL',1,1,30,0,
 'SCORE','次','DESC',0,NULL,'男女均可报名，按项目成绩和竞赛规则计算名次。',1
WHERE NOT EXISTS (SELECT 1 FROM sport_item WHERE event_id=@test_score_event AND item_name='一分钟跳绳');
SET @test_rope=(SELECT MIN(id) FROM sport_item WHERE event_id=@test_score_event AND item_name='一分钟跳绳');

INSERT INTO sport_item(event_id,item_name,item_type,gender_limit,participation_mode,
 min_team_size,max_team_size,max_participants,current_participants,result_type,result_unit,sort_rule,
 requires_match,responsible_coach_id,rules,status)
SELECT @test_signup_event,'个人跳绳','OTHER',0,'INDIVIDUAL',1,1,30,0,
 'SCORE','次','DESC',0,NULL,'男女均可报名，按项目成绩和竞赛规则计算名次。',1
WHERE NOT EXISTS (SELECT 1 FROM sport_item WHERE event_id=@test_signup_event AND item_name='个人跳绳');
SET @test_signup_solo=(SELECT MIN(id) FROM sport_item WHERE event_id=@test_signup_event AND item_name='个人跳绳');

INSERT INTO sport_item(event_id,item_name,item_type,gender_limit,participation_mode,
 min_team_size,max_team_size,max_participants,current_participants,result_type,result_unit,sort_rule,
 requires_match,responsible_coach_id,rules,status)
SELECT @test_signup_event,'双人接力','TRACK',0,'TEAM',2,2,30,0,
 'TIME','秒','ASC',0,NULL,'男女均可报名，按项目成绩和竞赛规则计算名次。',1
WHERE NOT EXISTS (SELECT 1 FROM sport_item WHERE event_id=@test_signup_event AND item_name='双人接力');
SET @test_signup_team=(SELECT MIN(id) FROM sport_item WHERE event_id=@test_signup_event AND item_name='双人接力');

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_run,u.id,2,u.department,u.college_id,@test_admin,NOW(),'参赛资格审核通过'
FROM sys_user u WHERE u.id=@test_s01 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_run AND user_id=@test_s01);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_run AND r.user_id=@test_s01
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_run,u.id,2,u.department,u.college_id,@test_admin,NOW(),'参赛资格审核通过'
FROM sys_user u WHERE u.id=@test_s03 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_run AND user_id=@test_s03);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_run AND r.user_id=@test_s03
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_run,u.id,2,u.department,u.college_id,@test_admin,NOW(),'参赛资格审核通过'
FROM sys_user u WHERE u.id=@test_s05 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_run AND user_id=@test_s05);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_run AND r.user_id=@test_s05
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_jump,u.id,2,u.department,u.college_id,@test_admin,NOW(),'参赛资格审核通过'
FROM sys_user u WHERE u.id=@test_s02 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_jump AND user_id=@test_s02);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_jump AND r.user_id=@test_s02
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_jump,u.id,2,u.department,u.college_id,@test_admin,NOW(),'参赛资格审核通过'
FROM sys_user u WHERE u.id=@test_s04 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_jump AND user_id=@test_s04);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_jump AND r.user_id=@test_s04
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_jump,u.id,2,u.department,u.college_id,@test_admin,NOW(),'参赛资格审核通过'
FROM sys_user u WHERE u.id=@test_s06 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_jump AND user_id=@test_s06);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_jump AND r.user_id=@test_s06
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_shoot,u.id,2,u.department,u.college_id,@test_admin,NOW(),'参赛资格审核通过'
FROM sys_user u WHERE u.id=@test_s01 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_shoot AND user_id=@test_s01);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_shoot AND r.user_id=@test_s01
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_shoot,u.id,2,u.department,u.college_id,@test_admin,NOW(),'参赛资格审核通过'
FROM sys_user u WHERE u.id=@test_s04 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_shoot AND user_id=@test_s04);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_shoot AND r.user_id=@test_s04
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_shoot,u.id,2,u.department,u.college_id,@test_admin,NOW(),'参赛资格审核通过'
FROM sys_user u WHERE u.id=@test_s05 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_shoot AND user_id=@test_s05);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_shoot AND r.user_id=@test_s05
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_rope,u.id,2,u.department,u.college_id,@test_admin,NOW(),'参赛资格审核通过'
FROM sys_user u WHERE u.id=@test_s02 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_rope AND user_id=@test_s02);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_rope AND r.user_id=@test_s02
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_rope,u.id,2,u.department,u.college_id,@test_admin,NOW(),'参赛资格审核通过'
FROM sys_user u WHERE u.id=@test_s03 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_rope AND user_id=@test_s03);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_rope AND r.user_id=@test_s03
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO registration(event_id,sport_item_id,user_id,status,college,college_id,audit_by,audit_time,remark)
SELECT @test_score_event,@test_rope,u.id,2,u.department,u.college_id,@test_admin,NOW(),'参赛资格审核通过'
FROM sys_user u WHERE u.id=@test_s06 AND NOT EXISTS
 (SELECT 1 FROM registration WHERE sport_item_id=@test_rope AND user_id=@test_s06);
INSERT INTO registration_member(registration_id,sport_item_id,user_id)
SELECT r.id,r.sport_item_id,r.user_id FROM registration r
WHERE r.sport_item_id=@test_rope AND r.user_id=@test_s06
AND NOT EXISTS (SELECT 1 FROM registration_member rm WHERE rm.registration_id=r.id AND rm.user_id=r.user_id);

INSERT INTO schedule(event_id,sport_item_id,schedule_name,round_no,group_no,match_date,
 start_time,end_time,location,status,matches_published,remark)
SELECT @test_score_event,@test_run,'100米决赛',1,'A组',@test_score_day,'09:00:00','10:00:00',
 '东区田径场直道区',3,0,'请参赛选手提前15分钟到场检录'
WHERE NOT EXISTS (SELECT 1 FROM schedule WHERE event_id=@test_score_event AND sport_item_id=@test_run AND schedule_name='100米决赛');

INSERT INTO schedule(event_id,sport_item_id,schedule_name,round_no,group_no,match_date,
 start_time,end_time,location,status,matches_published,remark)
SELECT @test_score_event,@test_jump,'跳远决赛',1,'A组',@test_score_day+INTERVAL 1 DAY,'09:00:00','10:00:00',
 '东区田径场跳远区',1,0,'请参赛选手提前15分钟到场检录'
WHERE NOT EXISTS (SELECT 1 FROM schedule WHERE event_id=@test_score_event AND sport_item_id=@test_jump AND schedule_name='跳远决赛');

INSERT INTO schedule(event_id,sport_item_id,schedule_name,round_no,group_no,match_date,
 start_time,end_time,location,status,matches_published,remark)
SELECT @test_score_event,@test_shoot,'定点投篮决赛',1,'A组',@test_score_day,'14:00:00','15:00:00',
 '东区篮球场1号场',2,0,'请参赛选手提前15分钟到场检录'
WHERE NOT EXISTS (SELECT 1 FROM schedule WHERE event_id=@test_score_event AND sport_item_id=@test_shoot AND schedule_name='定点投篮决赛');

INSERT INTO schedule(event_id,sport_item_id,schedule_name,round_no,group_no,match_date,
 start_time,end_time,location,status,matches_published,remark)
SELECT @test_score_event,@test_rope,'一分钟跳绳决赛',1,'A组',@test_score_day+INTERVAL 1 DAY,'15:00:00','16:00:00',
 '东区体育馆跳绳区',1,0,'请参赛选手提前15分钟到场检录'
WHERE NOT EXISTS (SELECT 1 FROM schedule WHERE event_id=@test_score_event AND sport_item_id=@test_rope AND schedule_name='一分钟跳绳决赛');

INSERT INTO result(event_id,sport_item_id,registration_id,user_id,score,score_unit,result_type,
 result_status,ranking,points,is_record,published,recorder_id,record_by,record_time,remark)
SELECT @test_score_event,@test_run,r.id,@test_s01,12.8,'秒','TIME','NORMAL',1,0,0,0,
 @test_coach1,@test_coach1,NOW(),'裁判组核定成绩'
FROM registration r WHERE r.sport_item_id=@test_run AND r.user_id=@test_s01 AND r.is_deleted=0
AND NOT EXISTS (SELECT 1 FROM result WHERE sport_item_id=@test_run AND user_id=@test_s01);

INSERT INTO result(event_id,sport_item_id,registration_id,user_id,score,score_unit,result_type,
 result_status,ranking,points,is_record,published,recorder_id,record_by,record_time,remark)
SELECT @test_score_event,@test_jump,r.id,@test_s02,5.6,'米','DISTANCE','NORMAL',1,0,0,0,
 @test_coach1,@test_coach1,NOW(),'裁判组核定成绩'
FROM registration r WHERE r.sport_item_id=@test_jump AND r.user_id=@test_s02 AND r.is_deleted=0
AND NOT EXISTS (SELECT 1 FROM result WHERE sport_item_id=@test_jump AND user_id=@test_s02);

INSERT INTO result(event_id,sport_item_id,registration_id,user_id,score,score_unit,result_type,
 result_status,ranking,points,is_record,published,recorder_id,record_by,record_time,remark)
SELECT @test_score_event,@test_shoot,r.id,@test_s04,16,'个','SCORE','NORMAL',1,0,0,1,
 @test_coach2,@test_coach2,NOW(),'裁判组核定成绩'
FROM registration r WHERE r.sport_item_id=@test_shoot AND r.user_id=@test_s04 AND r.is_deleted=0
AND NOT EXISTS (SELECT 1 FROM result WHERE sport_item_id=@test_shoot AND user_id=@test_s04);

INSERT INTO news(title,news_type,content,event_id,is_top,view_count,publish_time,status,create_by)
SELECT '冬季校园体育邀请赛参赛须知','NOTICE','## 冬季校园体育邀请赛参赛须知
请各参赛选手携带校园卡，提前15分钟到东区田径场检录。
- 短跑、跳远项目由张教练负责现场组织。
- 定点投篮项目由李教练负责。
- 比赛成绩经核对后统一公示，请及时关注通知。',@test_score_event,0,0,NOW()-INTERVAL 1 HOUR,1,@test_admin
WHERE NOT EXISTS (SELECT 1 FROM news WHERE title='冬季校园体育邀请赛参赛须知');

INSERT INTO news(title,news_type,content,event_id,is_top,view_count,publish_time,status,create_by)
SELECT '冬季校园体育邀请赛开幕筹备工作有序开展','NEWS','## 冬季校园体育邀请赛筹备进展
体育部会同各学院完成参赛名单核对、比赛场地布置和裁判分工。工作人员将继续完善检录、志愿服务和现场保障安排，确保比赛有序开展。',@test_score_event,0,0,NULL,0,@test_admin
WHERE NOT EXISTS (SELECT 1 FROM news WHERE title='冬季校园体育邀请赛开幕筹备工作有序开展');

INSERT INTO news(title,news_type,content,event_id,is_top,view_count,publish_time,status,create_by)
SELECT '关于调整冬季邀请赛检录地点的通知','ANNOUNCEMENT','因场地维护，冬季校园体育邀请赛检录地点调整至东区田径场入口处。请参赛选手关注后续通知。',@test_score_event,0,0,NOW()-INTERVAL 2 HOUR,2,@test_admin
WHERE NOT EXISTS (SELECT 1 FROM news WHERE title='关于调整冬季邀请赛检录地点的通知');

INSERT INTO news(title,news_type,content,event_id,is_top,view_count,publish_time,status,create_by)
SELECT '冬季校园体育邀请赛赛前提醒','NOTICE','请各参赛队伍核对比赛时间，携带校园卡并提前15分钟到场检录。',@test_score_event,0,0,NOW()+INTERVAL 1 DAY,1,@test_admin
WHERE NOT EXISTS (SELECT 1 FROM news WHERE title='冬季校园体育邀请赛赛前提醒');

UPDATE sport_item p SET current_participants=(SELECT COUNT(*) FROM registration r
 WHERE r.sport_item_id=p.id AND r.is_deleted=0 AND r.status IN (1,2))
WHERE p.event_id IN (@test_score_event,@test_signup_event);
COMMIT;
SELECT '校园赛事资料已导入',@test_score_event AS score_event_id,@test_signup_event AS signup_event_id;
