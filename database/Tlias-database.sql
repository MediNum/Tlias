#create database Tlias;
create table clazz
(
    id          int unsigned auto_increment comment 'ID,主键'
        primary key,
    name        varchar(30)      not null comment '班级名称',
    room        varchar(20)      null comment '班级教室',
    begin_date  date             not null comment '开课时间',
    end_date    date             not null comment '结课时间',
    master_id   int unsigned     null comment '班主任ID, 关联员工表ID',
    subject     tinyint unsigned not null comment '学科, 1:java, 2:前端, 3:大数据, 4:Python, 5:Go, 6: 嵌入式',
    create_time datetime         null comment '创建时间',
    update_time datetime         null comment '修改时间',
    constraint name
        unique (name)
)
    comment '班级表';

create table dept
(
    id          int unsigned auto_increment comment 'ID, 主键'
        primary key,
    name        varchar(10) not null comment '部门名称',
    create_time datetime    null comment '创建时间',
    update_time datetime    null comment '修改时间',
    constraint name
        unique (name)
)
    comment '部门表';

create table emp
(
    id          int unsigned auto_increment comment 'ID,主键'
        primary key,
    username    varchar(20)                  not null comment '用户名',
    password    varchar(50) default '123456' null comment '密码',
    name        varchar(10)                  not null comment '姓名',
    gender      tinyint unsigned             not null comment '性别, 1:男, 2:女',
    phone       char(11)                     not null comment '手机号',
    job         tinyint unsigned             null comment '职位, 1 班主任, 2 讲师 , 3 学工主管, 4 教研主管, 5 咨询师',
    salary      int unsigned                 null comment '薪资',
    image       varchar(300)                 null comment '头像',
    entry_date  date                         null comment '入职日期',
    dept_id     int unsigned                 null comment '部门ID',
    create_time datetime                     null comment '创建时间',
    update_time datetime                     null comment '修改时间',
    constraint phone
        unique (phone),
    constraint username
        unique (username)
)
    comment '员工表';

create table emp_expr
(
    id      int unsigned auto_increment comment 'ID, 主键'
        primary key,
    emp_id  int unsigned null comment '员工ID',
    begin   date         null comment '开始时间',
    end     date         null comment '结束时间',
    company varchar(50)  null comment '公司名称',
    job     varchar(50)  null comment '职位'
)
    comment '工作经历';

create table operate_log
(
    id             int unsigned auto_increment comment 'ID'
        primary key,
    operate_emp_id int unsigned  null comment '操作人ID',
    operate_time   datetime      null comment '操作时间',
    class_name     varchar(100)  null comment '操作的类名',
    method_name    varchar(100)  null comment '操作的方法名',
    method_params  varchar(1000) null comment '方法参数',
    return_value   varchar(2000) null comment '返回值',
    cost_time      int           null comment '方法执行耗时, 单位:ms'
)
    comment '操作日志表';

create table student
(
    id              int unsigned auto_increment comment 'ID,主键'
        primary key,
    name            varchar(10)                  not null comment '姓名',
    no              char(10)                     not null comment '学号',
    gender          tinyint unsigned             not null comment '性别, 1: 男, 2: 女',
    phone           varchar(11)                  not null comment '手机号',
    id_card         char(18)                     not null comment '身份证号',
    is_college      tinyint unsigned             not null comment '是否来自于院校, 1:是, 0:否',
    address         varchar(100)                 null comment '联系地址',
    degree          tinyint unsigned             null comment '最高学历, 1:初中, 2:高中, 3:大专, 4:本科, 5:硕士, 6:博士',
    graduation_date date                         null comment '毕业时间',
    clazz_id        int unsigned                 not null comment '班级ID, 关联班级表ID',
    violation_count tinyint unsigned default '0' not null comment '违纪次数',
    violation_score tinyint unsigned default '0' not null comment '违纪扣分',
    create_time     datetime                     null comment '创建时间',
    update_time     datetime                     null comment '修改时间',
    constraint id_card
        unique (id_card),
    constraint no
        unique (no),
    constraint phone
        unique (phone)
)
    comment '学员表';

create
    definer = root@localhost procedure generate_emp_expr_data()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_emp_id INT;
    DECLARE v_begin DATE;
    DECLARE v_end DATE;
    DECLARE v_company VARCHAR(50);
    DECLARE v_job VARCHAR(50);

    -- 定义公司和职位的基础词库
    DECLARE company_prefix VARCHAR(200) DEFAULT '星辰,云海,智汇,创想,云端,天际,博睿,瑞信,华科,中软,东软,浪潮,神州,数码,金蝶,用友,新浪,搜狐,网易,百度';
    DECLARE company_suffix VARCHAR(100) DEFAULT '科技,网络,信息,数据,智能,云计算,大数据,互联网,软件,系统';

    DECLARE job_prefix VARCHAR(200) DEFAULT '高级,资深,初级,中级,首席,特聘,助理,实习,首席,核心';
    DECLARE job_suffix VARCHAR(200) DEFAULT 'Java工程师,前端开发,产品经理,UI设计师,测试工程师,运维工程师,数据分析师,算法工程师,架构师,项目经理,后端开发,全栈工程师,DBA,安全专家,技术总监';

    -- 清空旧数据（可选）
    -- TRUNCATE TABLE emp_expr;

    WHILE i <= 100 DO
            -- 1. emp_id: 1-130 随机
            SET v_emp_id = FLOOR(1 + RAND() * 130);

            -- 2. begin: 从 2015-01-01 开始，每次递增 15~45 天，保证绝对不重复且递增
            SET v_begin = DATE_ADD('2015-01-01', INTERVAL (i * 30 + FLOOR(RAND() * 15)) DAY);

            -- 3. end: begin 日期往后推 6个月 ~ 3年，保证 end > begin 且不重复
            SET v_end = DATE_ADD(v_begin, INTERVAL (180 + FLOOR(RAND() * 900)) DAY);

            -- 4. company: 词库随机组合 + i 后缀，保证 100% 不重复
            SET v_company = CONCAT(
                    SUBSTRING_INDEX(SUBSTRING_INDEX(company_prefix, ',', FLOOR(1 + RAND() * 20)), ',', -1),
                    SUBSTRING_INDEX(SUBSTRING_INDEX(company_suffix, ',', FLOOR(1 + RAND() * 10)), ',', -1),
                    '(', i, '部)'
                            );

            -- 5. job: 词库随机组合 + 随机编号，保证 100% 不重复
            SET v_job = CONCAT(
                    SUBSTRING_INDEX(SUBSTRING_INDEX(job_prefix, ',', FLOOR(1 + RAND() * 10)), ',', -1),
                    SUBSTRING_INDEX(SUBSTRING_INDEX(job_suffix, ',', FLOOR(1 + RAND() * 15)), ',', -1),
                    '-NO.', LPAD(i, 3, '0')
                        );

            -- 插入数据
            INSERT INTO emp_expr (emp_id, begin, end, company, job)
            VALUES (v_emp_id, v_begin, v_end, v_company, v_job);

            SET i = i + 1;
        END WHILE;
END;

USE Tlias;  -- 改成你的数据库名

-- ============ 1. 部门 ============
INSERT INTO dept (name, create_time, update_time) VALUES
                                                      ('教研部', NOW(), NOW()),
                                                      ('学工部', NOW(), NOW()),
                                                      ('咨询部', NOW(), NOW()),
                                                      ('行政部', NOW(), NOW()),
                                                      ('人事部', NOW(), NOW()),
                                                      ('市场部', NOW(), NOW());

-- ============ 存储过程：生成 emp / clazz / student / emp_expr ============
DROP PROCEDURE IF EXISTS generate_tlias_data;
DELIMITER $$

CREATE PROCEDURE generate_tlias_data()
BEGIN
    DECLARE v_i          INT DEFAULT 1;
    DECLARE v_dept_jy    INT;
    DECLARE v_dept_xg    INT;
    DECLARE v_dept_zx    INT;
    DECLARE v_master     INT;
    DECLARE v_clazz      INT;
    DECLARE v_emp_id     INT;
    DECLARE v_done       INT DEFAULT 0;
    DECLARE v_j          INT;
    DECLARE v_cnt        INT;
    DECLARE v_begin      DATE;
    DECLARE v_end        DATE;
    DECLARE v_company    VARCHAR(50);
    DECLARE v_job        VARCHAR(50);

    -- 姓名/地址/公司/职位词库
    DECLARE surname   VARCHAR(200) DEFAULT '张,王,李,赵,刘,陈,杨,黄,周,吴,徐,孙,马,朱,胡,郭,何,高,林,罗';
    DECLARE given     VARCHAR(300) DEFAULT '伟,芳,娜,敏,静,丽,强,磊,军,洋,勇,艳,杰,娟,涛,明,超,秀英,霞,平,鹏,华,婷,浩,宇';
    DECLARE addr      VARCHAR(300) DEFAULT '北京市朝阳区,上海市浦东新区,广州市天河区,深圳市南山区,杭州市西湖区,成都市武侯区,武汉市洪山区,西安市雁塔区,南京市鼓楼区,重庆市渝北区';
    DECLARE comp_pre  VARCHAR(200) DEFAULT '星辰,云海,智汇,创想,云端,天际,博睿,瑞信,华科,中软,东软,浪潮,神州,数码,金蝶,用友';
    DECLARE comp_suf  VARCHAR(100) DEFAULT '科技,网络,信息,数据,智能,云计算,大数据,互联网,软件,系统';
    DECLARE job_pre   VARCHAR(200) DEFAULT '高级,资深,初级,中级,首席,助理,实习';
    DECLARE job_suf   VARCHAR(200) DEFAULT 'Java工程师,前端开发,产品经理,UI设计师,测试工程师,运维工程师,数据分析师,算法工程师,架构师,项目经理,后端开发,全栈工程师';

    DECLARE cur_emp CURSOR FOR SELECT id FROM emp;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    -- 取部门 id
    SELECT id INTO v_dept_jy FROM dept WHERE name='教研部';
    SELECT id INTO v_dept_xg FROM dept WHERE name='学工部';
    SELECT id INTO v_dept_zx FROM dept WHERE name='咨询部';

    -- ============ 2. emp：共 50 人 ============
    -- 1-20 班主任(学工部) / 21-40 讲师(教研部) / 41-43 学工主管 / 44-46 教研主管 / 47-50 咨询师
    WHILE v_i <= 50 DO
            INSERT INTO emp (username, password, name, gender, phone, job, salary, image, entry_date, dept_id, create_time, update_time)
            VALUES (
                       CONCAT('emp', LPAD(v_i, 3, '0')),
                       '123456',
                       CONCAT(
                               SUBSTRING_INDEX(SUBSTRING_INDEX(surname, ',', FLOOR(1 + RAND()*20)), ',', -1),
                               SUBSTRING_INDEX(SUBSTRING_INDEX(given,   ',', FLOOR(1 + RAND()*25)), ',', -1)
                       ),
                       FLOOR(1 + RAND()*2),
                       CONCAT('139', LPAD(v_i, 8, '0')),
                       CASE
                           WHEN v_i <= 20 THEN 1
                           WHEN v_i <= 40 THEN 2
                           WHEN v_i <= 43 THEN 3
                           WHEN v_i <= 46 THEN 4
                           ELSE 5
                           END,
                       FLOOR(8000 + RAND()*22000),
                       NULL,
                       DATE_SUB('2024-01-01', INTERVAL FLOOR(RAND()*3650) DAY),
                       CASE
                           WHEN v_i <= 20 THEN v_dept_xg
                           WHEN v_i <= 40 THEN v_dept_jy
                           WHEN v_i <= 43 THEN v_dept_xg
                           WHEN v_i <= 46 THEN v_dept_jy
                           ELSE v_dept_zx
                           END,
                       NOW(), NOW()
                   );
            SET v_i = v_i + 1;
        END WHILE;

    -- ============ 3. clazz：共 20 个班 ============
    SET v_i = 1;
    WHILE v_i <= 20 DO
            SELECT id INTO v_master FROM emp WHERE job = 1 ORDER BY RAND() LIMIT 1;

            INSERT INTO clazz (name, room, begin_date, end_date, master_id, subject, create_time, update_time)
            VALUES (
                       CONCAT('Tlias', LPAD(v_i, 2, '0'), '期就业班'),
                       CONCAT('A-', LPAD(FLOOR(1 + RAND()*20), 2, '0')),
                       DATE_SUB('2025-06-01', INTERVAL FLOOR(RAND()*300) DAY),
                       DATE_ADD('2025-06-01', INTERVAL FLOOR(120 + RAND()*180) DAY),
                       v_master,
                       ((v_i - 1) % 6) + 1,
                       NOW(), NOW()
                   );
            SET v_i = v_i + 1;
        END WHILE;

    -- ============ 4. student：共 500 条 ============
    SET v_i = 1;
    WHILE v_i <= 500 DO
            SELECT id INTO v_clazz FROM clazz ORDER BY RAND() LIMIT 1;

            INSERT INTO student
            (name, no, gender, phone, id_card, is_college, address, degree,
             graduation_date, clazz_id, violation_count, violation_score, create_time, update_time)
            VALUES (
                       CONCAT(
                               SUBSTRING_INDEX(SUBSTRING_INDEX(surname, ',', FLOOR(1 + RAND()*20)), ',', -1),
                               SUBSTRING_INDEX(SUBSTRING_INDEX(given,   ',', FLOOR(1 + RAND()*25)), ',', -1)
                       ),
                       CONCAT('S', LPAD(v_i, 9, '0')),                         -- char(10) 唯一
                       FLOOR(1 + RAND()*2),
                       CONCAT('138', LPAD(v_i, 8, '0')),                       -- varchar(11) 唯一
                       CONCAT('11010119900101', LPAD(v_i, 4, '0')),            -- char(18) 唯一
                       FLOOR(RAND()*2),
                       SUBSTRING_INDEX(SUBSTRING_INDEX(addr, ',', FLOOR(1 + RAND()*10)), ',', -1),
                       FLOOR(1 + RAND()*6),
                       DATE_SUB('2024-01-01', INTERVAL FLOOR(RAND()*1500) DAY),
                       v_clazz,
                       FLOOR(RAND()*4),
                       FLOOR(RAND()*11),
                       NOW(), NOW()
                   );
            SET v_i = v_i + 1;
        END WHILE;

    -- ============ 5. emp_expr：每个员工 1~3 条工作经历 ============
    SET v_done = 0;
    OPEN cur_emp;
    read_loop: LOOP
        FETCH cur_emp INTO v_emp_id;
        IF v_done = 1 THEN LEAVE read_loop; END IF;

        SET v_j   = 1;
        SET v_cnt = 1 + FLOOR(RAND()*3);

        WHILE v_j <= v_cnt DO
                SET v_begin = DATE_SUB('2015-01-01', INTERVAL FLOOR(RAND()*2000) DAY);
                SET v_end   = DATE_ADD(v_begin, INTERVAL (180 + FLOOR(RAND()*900)) DAY);

                SET v_company = CONCAT(
                        SUBSTRING_INDEX(SUBSTRING_INDEX(comp_pre, ',', FLOOR(1 + RAND()*16)), ',', -1),
                        SUBSTRING_INDEX(SUBSTRING_INDEX(comp_suf, ',', FLOOR(1 + RAND()*10)), ',', -1),
                        '(', v_emp_id, '-', v_j, ')'
                                );
                SET v_job = CONCAT(
                        SUBSTRING_INDEX(SUBSTRING_INDEX(job_pre, ',', FLOOR(1 + RAND()*7)), ',', -1),
                        SUBSTRING_INDEX(SUBSTRING_INDEX(job_suf, ',', FLOOR(1 + RAND()*12)), ',', -1)
                            );

                INSERT INTO emp_expr (emp_id, begin, end, company, job)
                VALUES (v_emp_id, v_begin, v_end, v_company, v_job);

                SET v_j = v_j + 1;
            END WHILE;
    END LOOP;
    CLOSE cur_emp;

END$$

DELIMITER ;

-- 执行
CALL generate_tlias_data();

-- 用完删除过程（可选）
DROP PROCEDURE generate_tlias_data;

