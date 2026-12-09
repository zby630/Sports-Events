# 校园赛事资料与名称更新

页面中的赛事、学院、人员、项目、队伍、场地和资讯统一采用校园日常用语。数据为虚构，供本地系统展示与操作使用；校纪录保留原来源标识，页面显示“参考成绩”，不作为正式学校纪录。

本次只更新与旧预置文字完全一致的名称、说明及学号，不改变数据ID、登录账号、密码、角色权限、负责人、报名和队伍关系、比赛日期、成绩数值、审核和公示状态。手动改过的文字不会被覆盖。

## 已有数据库更新

先备份数据库，再在已完成001—008迁移的环境执行：

```text
docker cp docs/04-DB/migrations/009-campus-content.sql sports-events-mysql:/tmp/009-campus-content.sql
docker exec sports-events-mysql sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql --default-character-set=utf8mb4 -uroot sports_events < /tmp/009-campus-content.sql'
```

脚本可重复执行。旧环境先执行009，再导入新版追加数据脚本，避免按旧名称重复创建赛事。
新数据库直接按 Docker Compose 的现有初始化顺序导入新版数据，不需要单独运行009。不要在已有数据库重新执行会清表的schema.sql或data.sql。

## 上台操作对应名称

| 用途 | 当前名称 |
| --- | --- |
| 教练录分、公示与查询 | 冬季校园体育邀请赛 |
| 团队报名和审核 | 迎新趣味运动会 |
| 指派负责人项目 | 一分钟跳绳 |
| 报名项目 | 双人接力 |
| 教练 | 张教练，登录账号teacher1 |
| 主线学生 | 陈雨，登录账号test_s02，学号2025010102 |
| 另一名接力队员 | 林晨，登录账号test_s01，学号2025010101 |
| 第二条录分学生 | 周浩，登录账号test_s03，学号2025020101 |
| 新闻草稿 | 冬季校园体育邀请赛开幕筹备工作有序开展 |
| 统计成绩分布 | 秋季综合运动会 |
| 对阵编排与发布 | 校园球类公开赛 |

登录账号和初始密码保持原样，初始密码仍为123456；学号已换为数字编号，团队报名请使用新版[账号清单](full-demo-accounts.txt)，不再输入TEST、SHOW或DEMO开头的旧学号。

## 数据脚本

- `backend/src/main/resources/db/demo_functional.sql`：邀请赛、趣味运动会、录分和公告流程。
- `backend/src/main/resources/db/demo_full.sql`：田径、球类、游泳、团体赛、统计与校纪录。
- `backend/src/main/resources/db/demo_extended.sql`：特色体能项目及其他参赛形式。

脚本中的demo_和test_登录账号保留以兼容现有使用；内部SQL变量及is_demo来源字段保留，页面数据使用新的自然名称。
