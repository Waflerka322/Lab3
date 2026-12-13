-- 1. Удалить внешний ключ и добавить запись с несуществующим факультетом для нарушения целостности.
ALTER TABLE groups DROP CONSTRAINT IF EXISTS fk_groups_faculty;

INSERT INTO groups (group_id, max_people, faculty_id, curator)
VALUES ('25ош1-1', 20, 999, 'Тестов Тест Тестович')
ON CONFLICT (group_id) DO NOTHING;

SELECT * FROM faculties;
SELECT * FROM groups;

-- 2. Выполнить запрос с левосторонним соединением (вывести все факультеты и их группы).
SELECT 
    f.faculty_id,
    f.faculty_name,
    f.activity_type,
    g.group_id,
    g.max_people,
    g.curator
FROM faculties f
LEFT JOIN groups g ON f.faculty_id = g.faculty_id
ORDER BY f.faculty_id;

-- 3. Выполнить запрос с правосторонним соединением (вывести все группы и их факультеты).
SELECT 
    f.faculty_id AS fac_table_id,
    f.faculty_name,
    g.group_id,
    g.faculty_id AS group_fac_id,
    g.max_people,
    g.curator
FROM faculties f
RIGHT JOIN groups g ON f.faculty_id = g.faculty_id
ORDER BY g.group_id;

-- 4. Выполнить запрос с полным внешним соединением (вывести все факультеты и все группы).
SELECT 
    f.faculty_id AS fac_table_id,
    f.faculty_name,
    g.group_id,
    g.faculty_id AS group_fac_id,
    g.max_people,
    g.curator
FROM faculties f
FULL OUTER JOIN groups g ON f.faculty_id = g.faculty_id
ORDER BY f.faculty_id NULLS LAST;

-- 5. Найти записи, нарушающие ссылочную целостность (группы без существующего факультета).
SELECT g.*
FROM groups g
LEFT JOIN faculties f ON g.faculty_id = f.faculty_id
WHERE f.faculty_id IS NULL;

-- 6. Удалить некорректную запись и восстановить внешний ключ.
DELETE FROM groups WHERE faculty_id = 999;

ALTER TABLE groups 
ADD CONSTRAINT fk_groups_faculty FOREIGN KEY (faculty_id) 
    REFERENCES faculties (faculty_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE;

-- 7. Проверить, что нарушений нет и база больше не позволяет добавлять некорректные данные.
SELECT g.*
FROM groups g
LEFT JOIN faculties f ON g.faculty_id = f.faculty_id
WHERE f.faculty_id IS NULL;

INSERT INTO groups (group_id, max_people, faculty_id, curator)
VALUES ('тест_ошибка', 20, 999, 'Проверка');
