-- Проверка ограничений целостности. Каждый запрос ниже, кроме помеченных OK,
-- должен завершиться ошибкой с указанным кодом. Запускайте по одному.
-- Ожидается, что данные загружены из 02_seed_small.sql или 03_seed_full.sql.
SET search_path = personnel, public;

-- CHECK: дата окончания проекта раньше даты начала  -> ERROR 23514 (chk_project_dates)
INSERT INTO project (project_name, start_date_plan, end_date_plan, status_id)
VALUES ('Ошибка дат', '2025-06-01', '2025-01-01', 1);

-- FK: несуществующий статус проекта  -> ERROR 23503 (project_status_fkey)
INSERT INTO project (project_name, start_date_plan, end_date_plan, status_id)
VALUES ('Тест', '2025-01-01', '2025-05-01', 999);

-- CHECK: отрицательная норма загрузки  -> ERROR 23514 (specialist_workload_norm_check)
INSERT INTO specialist (name, position_id, workload_norm)
VALUES ('Ошибка', 1, -10);

-- CHECK: отрицательные плановые часы  -> ERROR 23514 (task_planned_hours_check)
INSERT INTO task (project_id, specialist_id, task_type_id, description, planned_hours)
VALUES (1, 1, 1, 'Ошибка', -5);

-- CHECK при UPDATE: отрицательная загрузка  -> ERROR 23514
UPDATE project_participation SET workload_value = -40 WHERE participation_id = 1;

-- RESTRICT: удаление проекта, у которого есть участия  -> ERROR 23503
DELETE FROM project WHERE project_id = 1;

-- RESTRICT: удаление должности, на которой есть специалисты  -> ERROR 23503
DELETE FROM position WHERE position_id = 1;

-- SET NULL (OK, ошибки нет): при удалении специалиста его задачи остаются, specialist_id становится NULL
INSERT INTO specialist (name, position_id, workload_norm) VALUES ('Временный Т.Т.', 1, 1.00);
INSERT INTO task (project_id, specialist_id, task_type_id, description, planned_hours)
VALUES (1, (SELECT specialist_id FROM specialist WHERE name = 'Временный Т.Т.'), 1, 'Проверка SET NULL', 8);
DELETE FROM specialist WHERE name = 'Временный Т.Т.';
SELECT task_id, specialist_id, description FROM task WHERE description = 'Проверка SET NULL';
