-- Схема БД учёта загрузки специалистов консалтинговой компании (PostgreSQL)
-- Запускать первым. ВНИМАНИЕ: удаляет схему personnel, если она уже есть.
DROP SCHEMA IF EXISTS personnel CASCADE;
CREATE SCHEMA personnel;

SET search_path = personnel, public;

-- Справочник должностей
CREATE TABLE IF NOT EXISTS personnel."position" (
    position_id bigserial NOT NULL,
    position_name character varying(100) NOT NULL,
    CONSTRAINT position_pkey PRIMARY KEY (position_id),
    CONSTRAINT position_position_name_key UNIQUE (position_name)
);

-- Справочник статусов проектов
CREATE TABLE IF NOT EXISTS personnel.project_status (
    status_id smallserial NOT NULL,
    status_name character varying(30) NOT NULL,
    CONSTRAINT project_status_pkey PRIMARY KEY (status_id)
);

-- Справочник ролей
CREATE TABLE IF NOT EXISTS personnel.project_role (
    role_id smallserial NOT NULL,
    role_name character varying(50) NOT NULL,
    CONSTRAINT project_role_pkey PRIMARY KEY (role_id),
    CONSTRAINT project_role_role_name_key UNIQUE (role_name)
);

-- Справочник типов задач
CREATE TABLE IF NOT EXISTS personnel.task_type (
    type_id smallserial NOT NULL,
    type_name character varying(50) NOT NULL,
    CONSTRAINT task_type_pkey PRIMARY KEY (type_id)
);

-- Специалисты
CREATE TABLE IF NOT EXISTS personnel.specialist (
    specialist_id bigserial NOT NULL,
    name character varying(200) NOT NULL,
    position_id bigint NOT NULL,
    workload_norm numeric(5,2) NOT NULL,
    CONSTRAINT specialist_pkey PRIMARY KEY (specialist_id),
    CONSTRAINT specialist_workload_norm_check CHECK (workload_norm > 0),
    CONSTRAINT specialist_position_fkey FOREIGN KEY (position_id)
        REFERENCES personnel."position"(position_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Проекты
CREATE TABLE IF NOT EXISTS personnel.project (
    project_id bigserial NOT NULL,
    project_name character varying(200) NOT NULL,
    start_date_plan date NOT NULL,
    end_date_plan date NOT NULL,
    status_id smallint NOT NULL,
    CONSTRAINT project_pkey PRIMARY KEY (project_id),
    CONSTRAINT chk_project_dates CHECK (end_date_plan >= start_date_plan),
    CONSTRAINT project_status_fkey FOREIGN KEY (status_id)
        REFERENCES personnel.project_status(status_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Участие в проектах
CREATE TABLE IF NOT EXISTS personnel.project_participation (
    participation_id bigserial NOT NULL,
    specialist_id bigint NOT NULL,
    project_id bigint NOT NULL,
    role_id smallint NOT NULL,
    workload_value numeric(5,2) NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    CONSTRAINT project_participation_pkey PRIMARY KEY (participation_id),
    CONSTRAINT project_participation_workload_value_check CHECK (workload_value > 0),
    CONSTRAINT chk_participation_dates CHECK (end_date >= start_date),
    CONSTRAINT participation_specialist_fkey FOREIGN KEY (specialist_id)
        REFERENCES personnel.specialist(specialist_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT participation_project_fkey FOREIGN KEY (project_id)
        REFERENCES personnel.project(project_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT participation_role_fkey FOREIGN KEY (role_id)
        REFERENCES personnel.project_role(role_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Задачи
CREATE TABLE IF NOT EXISTS personnel.task (
    task_id bigserial NOT NULL,
    project_id bigint NOT NULL,
    specialist_id bigint,
    task_type_id smallint NOT NULL,
    description text NOT NULL,
    planned_hours numeric(6,2) NOT NULL,
    CONSTRAINT task_pkey PRIMARY KEY (task_id),
    CONSTRAINT task_planned_hours_check CHECK (planned_hours > 0),
    CONSTRAINT task_project_fkey FOREIGN KEY (project_id)
        REFERENCES personnel.project(project_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT task_specialist_fkey FOREIGN KEY (specialist_id)
        REFERENCES personnel.specialist(specialist_id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT task_type_fkey FOREIGN KEY (task_type_id)
        REFERENCES personnel.task_type(type_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);
