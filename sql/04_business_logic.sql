SET search_path = personnel, public;

-- ЛОГИКА 1: Мониторинг текущей занятости специалистов
CREATE OR REPLACE VIEW personnel.v_specialist_workload_monitoring AS
SELECT
    s.name            AS "Сотрудник",
    p.project_name    AS "Проект",
    pr.role_name      AS "Роль в проекте",
    pp.workload_value AS "Нагрузка (доля)",
    s.workload_norm   AS "Макс. норма"
FROM personnel.specialist s
JOIN personnel.project_participation pp ON s.specialist_id = pp.specialist_id
JOIN personnel.project p               ON pp.project_id    = p.project_id
JOIN personnel.project_role pr         ON pp.role_id       = pr.role_id;

-- ЛОГИКА 2: Поиск доступных специалистов по минимальному свободному ресурсу
CREATE OR REPLACE FUNCTION personnel.get_available_staff(required_resource numeric)
RETURNS TABLE(fio varchar, position_name varchar, free_resource numeric) AS $$
BEGIN
    RETURN QUERY
    SELECT s.name, pos.position_name,
        (s.workload_norm - COALESCE(SUM(pp.workload_value), 0)) AS free_val
    FROM personnel.specialist s
    JOIN personnel.position pos ON s.position_id = pos.position_id
    LEFT JOIN personnel.project_participation pp ON s.specialist_id = pp.specialist_id
    GROUP BY s.specialist_id, s.name, pos.position_name, s.workload_norm
    HAVING (s.workload_norm - COALESCE(SUM(pp.workload_value), 0)) >= required_resource;
END;
$$ LANGUAGE plpgsql;

-- ЛОГИКА 3: Поиск специалистов по должности и свободному ресурсу
CREATE OR REPLACE FUNCTION personnel.get_staff_by_position(
    req_position_id bigint, req_resource numeric)
RETURNS TABLE(fio varchar, pos_name varchar, free_resource numeric) AS $$
BEGIN
    RETURN QUERY
    SELECT s.name, pos.position_name,
        (s.workload_norm - COALESCE(SUM(pp.workload_value), 0))
    FROM personnel.specialist s
    JOIN personnel.position pos ON s.position_id = pos.position_id
    LEFT JOIN personnel.project_participation pp ON s.specialist_id = pp.specialist_id
    WHERE s.position_id = req_position_id
    GROUP BY s.specialist_id, s.name, pos.position_name, s.workload_norm
    HAVING (s.workload_norm - COALESCE(SUM(pp.workload_value), 0)) >= req_resource;
END;
$$ LANGUAGE plpgsql;
