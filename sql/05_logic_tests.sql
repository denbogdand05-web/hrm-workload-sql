-- Ожидаемые результаты указаны для малого набора данных (02_seed_small.sql).

SET search_path = personnel, public;

-- Тест 1: Мониторинг загрузки (ожидаем 5 строк)
SELECT * FROM personnel.v_specialist_workload_monitoring;

-- Тест 2а: Свободные >= 50% (ожидаем 4 человека без Иванова)
SELECT * FROM personnel.get_available_staff(0.5);

-- Тест 2б: Свободные >= 80% (ожидаем только Новикова)
SELECT * FROM personnel.get_available_staff(0.8);

-- Тест 2в: Граничный — никто не свободен на 150% (ожидаем 0 строк)
SELECT * FROM personnel.get_available_staff(1.5);

-- Тест 3а: Аналитики (id=1) со свободным ресурсом >= 10% (Иванов + Козлова)
SELECT * FROM personnel.get_staff_by_position(1, 0.1);

-- Тест 3б: Несуществующая должность (ожидаем 0 строк)
SELECT * FROM personnel.get_staff_by_position(99, 0.1);
