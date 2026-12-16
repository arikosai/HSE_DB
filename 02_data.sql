-- =====================================================================
-- Тестовые данные: справочники вручную, операции генерируются
-- Период операций: 01.01.2025 — 10.12.2026
-- =====================================================================

SELECT setseed(0.42);   -- одинаковые «случайные» данные при каждом запуске

-- ---------------------------------------------------------------------
-- Категории и производители
-- ---------------------------------------------------------------------
INSERT INTO categories (name, description) VALUES
 ('Акустические гитары',   'Акустические и классические гитары'),
 ('Электрогитары',         'Электрогитары всех форм'),
 ('Бас-гитары',            'Электрические бас-гитары'),
 ('Клавишные',             'Цифровые пианино и синтезаторы'),
 ('Ударные',               'Акустические и электронные ударные установки'),
 ('Духовые',               'Саксофоны, трубы и другие духовые'),
 ('Звуковое оборудование', 'Комбоусилители и микрофоны'),
 ('Аксессуары',            'Струны, медиаторы, кабели, тюнеры');

INSERT INTO manufacturers (name, country) VALUES
 ('Yamaha', 'Япония'), ('Fender', 'США'), ('Gibson', 'США'),
 ('Ibanez', 'Япония'), ('Roland', 'Япония'), ('Korg', 'Япония'),
 ('Casio', 'Япония'), ('Pearl', 'Япония'), ('Tama', 'Япония'),
 ('Marshall', 'Великобритания'), ('Boss', 'Япония'),
 ('D''Addario', 'США'), ('Shure', 'США'), ('Cort', 'Южная Корея'),
 ('Ernie Ball', 'США');

-- ---------------------------------------------------------------------
-- Каталог моделей (цена, ставка проката в сутки, залог)
-- ---------------------------------------------------------------------
INSERT INTO instruments (category_id, manufacturer_id, model_name,
                         sale_price, rental_price_per_day, deposit_amount)
SELECT c.category_id, m.manufacturer_id, v.model, v.price, v.rent, v.dep
FROM (VALUES
 ('Акустические гитары','Yamaha','F310',                 15000, 300, 8000),
 ('Акустические гитары','Yamaha','FG800',                28000, 450, 15000),
 ('Акустические гитары','Cort','AD810',                  17000, NULL, NULL),
 ('Акустические гитары','Ibanez','AW54',                 32000, 500, 15000),
 ('Акустические гитары','Fender','CD-60S',               30000, NULL, NULL),
 ('Электрогитары','Fender','Player Stratocaster',       115000, 1500, 60000),
 ('Электрогитары','Gibson','Les Paul Standard 50s',     320000, NULL, NULL),
 ('Электрогитары','Ibanez','RG421',                      55000, 900, 30000),
 ('Электрогитары','Yamaha','Pacifica 112V',              33000, 600, 20000),
 ('Электрогитары','Cort','G110',                         22000, NULL, NULL),
 ('Бас-гитары','Fender','Player Jazz Bass',             120000, 1500, 60000),
 ('Бас-гитары','Ibanez','GSR200',                        30000, 600, 20000),
 ('Бас-гитары','Yamaha','TRBX174',                       28000, NULL, NULL),
 ('Клавишные','Roland','FP-30X',                         75000, 700, 40000),
 ('Клавишные','Yamaha','P-145',                          55000, 600, 30000),
 ('Клавишные','Casio','CT-S300',                         18000, 300, 10000),
 ('Клавишные','Korg','B2',                               52000, NULL, NULL),
 ('Клавишные','Roland','JUNO-DS61',                     110000, 1200, 50000),
 ('Ударные','Pearl','Roadshow',                          85000, 1500, 50000),
 ('Ударные','Tama','Imperialstar',                      110000, NULL, NULL),
 ('Ударные','Roland','TD-07KV',                         120000, 1500, 60000),
 ('Ударные','Yamaha','DTX402K',                          55000, 900, 30000),
 ('Духовые','Yamaha','YAS-280',                         140000, 1500, 70000),
 ('Духовые','Yamaha','YTR-2330',                         65000, 900, 35000),
 ('Звуковое оборудование','Marshall','MG15G',            15000, 400, 8000),
 ('Звуковое оборудование','Boss','Katana-50 MkII',       32000, 500, 15000),
 ('Звуковое оборудование','Shure','SM58',                12000, 300, 6000),
 ('Звуковое оборудование','Fender','Frontman 20G',       12000, NULL, NULL),
 ('Аксессуары','D''Addario','EJ16 (струны)',               900, NULL, NULL),
 ('Аксессуары','Ernie Ball','Regular Slinky (струны)',     800, NULL, NULL),
 ('Аксессуары','Boss','TU-3 (тюнер)',                     9500, NULL, NULL),
 ('Аксессуары','D''Addario','Медиаторы, набор 10 шт.',     400, NULL, NULL),
 ('Аксессуары','Fender','Кабель инструментальный 3 м',    1500, NULL, NULL)
) AS v(cat, manuf, model, price, rent, dep)
JOIN categories    c ON c.name = v.cat
JOIN manufacturers m ON m.name = v.manuf;

UPDATE instruments SET stock_qty = floor(random() * 20)::int;

-- ---------------------------------------------------------------------
-- Сотрудники
-- ---------------------------------------------------------------------
INSERT INTO employees (last_name, first_name, position, phone, hired_at) VALUES
 ('Сидорова',  'Анна',     'старший консультант', '+79000000001', '2022-03-01'),
 ('Ковалёв',   'Дмитрий',  'консультант',         '+79000000002', '2023-06-15'),
 ('Морозова',  'Екатерина','консультант',         '+79000000003', '2024-02-01'),
 ('Лебедев',   'Игорь',    'консультант',         '+79000000004', '2024-09-10'),
 ('Новикова',  'Мария',    'менеджер проката',    '+79000000005', '2022-11-20'),
 ('Волков',    'Сергей',   'менеджер проката',    '+79000000006', '2023-08-01'),
 ('Зайцева',   'Ольга',    'консультант',         '+79000000007', '2025-01-15'),
 ('Соколов',   'Артём',    'консультант',         '+79000000008', '2025-04-01'),
 ('Павлова',   'Наталья',  'старший консультант', '+79000000009', '2021-05-05'),
 ('Кузнецов',  'Андрей',   'управляющий',         '+79000000010', '2020-01-10');

-- ---------------------------------------------------------------------
-- Клиенты: 2000 человек
-- ---------------------------------------------------------------------
INSERT INTO customers (last_name, first_name, phone, email, birth_date, registered_at)
SELECT
    CASE WHEN g.female
         THEN (ARRAY['Иванова','Смирнова','Кузнецова','Попова','Васильева','Петрова',
                     'Соколова','Михайлова','Фёдорова','Морозова','Волкова','Алексеева',
                     'Лебедева','Семёнова','Егорова'])[1 + floor(random()*15)::int]
         ELSE (ARRAY['Иванов','Смирнов','Кузнецов','Попов','Васильев','Петров',
                     'Соколов','Михайлов','Фёдоров','Морозов','Волков','Алексеев',
                     'Лебедев','Семёнов','Егоров'])[1 + floor(random()*15)::int]
    END,
    CASE WHEN g.female
         THEN (ARRAY['Анна','Мария','Елена','Ольга','Наталья','Татьяна','Ирина',
                     'Дарья','Алина','Полина'])[1 + floor(random()*10)::int]
         ELSE (ARRAY['Александр','Дмитрий','Максим','Сергей','Андрей','Алексей',
                     'Иван','Михаил','Никита','Егор'])[1 + floor(random()*10)::int]
    END,
    '+79' || lpad((100000000 + g.i)::text, 9, '0'),
    CASE WHEN random() < 0.8 THEN 'client' || g.i || '@example.ru' END,
    DATE '1960-01-01' + floor(random() * 16000)::int,
    DATE '2023-01-01' + floor(random() * 730)::int
FROM (SELECT i, random() < 0.45 AS female FROM generate_series(1, 2000) AS i) AS g;

-- ---------------------------------------------------------------------
-- Продажи: 20 000 чеков, ~15% — анонимные покупатели
-- ---------------------------------------------------------------------
INSERT INTO sales (customer_id, employee_id, sale_date)
SELECT
    CASE WHEN random() < 0.15 THEN NULL ELSE 1 + floor(random() * 2000)::int END,
    (ARRAY[1,2,3,4,7,8,9])[1 + floor(random() * 7)::int],   -- консультанты
    TIMESTAMP '2025-01-01 10:00' + floor(random() * 709) * INTERVAL '1 day'
                                 + floor(random() * 600) * INTERVAL '1 minute'
FROM generate_series(1, 20000);

-- Позиции чеков: 1–3 разных модели в чеке.
-- Взвешенный случайный выбор: аксессуары покупают чаще, чем инструменты.
INSERT INTO sale_items (sale_id, instrument_id, quantity, unit_price, discount_pct)
SELECT
    s.sale_id,
    pick.instrument_id,
    CASE WHEN pick.cat = 'Аксессуары' THEN 1 + floor(random() * 4)::int ELSE 1 END,
    -- в 2025 году прайс был на 10% ниже: цена в чеке историческая
    round(pick.sale_price * CASE WHEN s.sale_date < '2026-01-01' THEN 0.9 ELSE 1 END, 2),
    CASE WHEN random() < 0.10 THEN 10 WHEN random() < 0.15 THEN 5 ELSE 0 END
FROM sales s
CROSS JOIN LATERAL (
    SELECT i.instrument_id, i.sale_price, c.name AS cat,
           row_number() OVER (ORDER BY -ln(random()) /
               CASE c.name WHEN 'Аксессуары' THEN 8
                           WHEN 'Звуковое оборудование' THEN 2
                           ELSE 1 END
               + s.sale_id * 0) AS rn
    FROM instruments i
    JOIN categories  c ON c.category_id = i.category_id
) AS pick
WHERE pick.rn <= 1 + (s.sale_id % 3);

-- Оплата чеков: одним платежом на весь чек; каждый 50-й чек (2%) ещё не оплачен.
-- (Условие намеренно детерминированное: random() в WHERE применялся бы
--  к каждой строке-позиции отдельно и «ломал» суммы платежей.)
INSERT INTO payments (sale_id, amount, paid_at, method, payment_type)
SELECT s.sale_id,
       sum(si.quantity * si.unit_price * (1 - si.discount_pct / 100)),
       s.sale_date,
       (ARRAY['наличные','карта','карта','карта','перевод'])[1 + floor(random() * 5)::int],
       'оплата'
FROM sales s
JOIN sale_items si ON si.sale_id = s.sale_id
WHERE s.sale_id % 50 <> 0
GROUP BY s.sale_id, s.sale_date;

-- ---------------------------------------------------------------------
-- Прокатный фонд: 2–4 экземпляра каждой сдаваемой модели
-- ---------------------------------------------------------------------
INSERT INTO rental_units (instrument_id, serial_number, condition)
SELECT i.instrument_id,
       upper(left(m.name, 2)) || '-' || i.instrument_id || '-' || lpad(n::text, 3, '0'),
       (ARRAY['новый','хороший','хороший','удовлетворительный'])[1 + floor(random() * 4)::int]
FROM instruments i
JOIN manufacturers m ON m.manufacturer_id = i.manufacturer_id
CROSS JOIN LATERAL generate_series(1, 2 + (i.instrument_id % 3)) AS n
WHERE i.rental_price_per_day IS NOT NULL;

-- ---------------------------------------------------------------------
-- Договоры проката: каждый экземпляр сдаётся «цепочкой» договоров
-- с шагом 20 дней, поэтому договоры одного экземпляра не пересекаются
-- ---------------------------------------------------------------------
INSERT INTO rentals (customer_id, unit_id, employee_id, start_date,
                     planned_end_date, actual_return_date, daily_rate, deposit)
SELECT x.customer_id, x.unit_id, x.employee_id, x.start_date,
       x.start_date + x.days,
       CASE WHEN x.start_date + x.days + x.delay <= DATE '2026-12-10'
            THEN x.start_date + x.days + x.delay END,   -- ещё не вернули
       round(x.rate * CASE WHEN x.start_date < '2026-01-01' THEN 0.9 ELSE 1 END, 2),
       x.deposit
FROM (
    SELECT u.unit_id,
           1 + floor(random() * 2000)::int                 AS customer_id,
           (ARRAY[5,6])[1 + floor(random() * 2)::int]      AS employee_id,
           DATE '2025-01-01' + k * 20 + (u.unit_id % 7)    AS start_date,
           3 + floor(random() * 12)::int                   AS days,
           CASE WHEN random() < 0.75 THEN floor(random() * 2)::int * -1
                ELSE 1 + floor(random() * 3)::int END      AS delay,
           i.rental_price_per_day                          AS rate,
           i.deposit_amount                                AS deposit,
           random()                                        AS r
    FROM rental_units u
    JOIN instruments i ON i.instrument_id = u.instrument_id
    CROSS JOIN generate_series(0, 36) AS k
) AS x
WHERE x.r < 0.75                                  -- часть времени экземпляр простаивает
  AND x.start_date <= DATE '2026-12-09';

-- Платежи по прокату: залог при выдаче
INSERT INTO payments (rental_id, amount, paid_at, method, payment_type)
SELECT rental_id, deposit, start_date + TIME '11:00', 'карта', 'залог'
FROM rentals;

-- Оплата аренды при возврате (минимум 1 сутки)
INSERT INTO payments (rental_id, amount, paid_at, method, payment_type)
SELECT rental_id,
       daily_rate * greatest(actual_return_date - start_date, 1),
       actual_return_date + TIME '12:00',
       (ARRAY['наличные','карта','перевод'])[1 + floor(random() * 3)::int],
       'оплата'
FROM rentals
WHERE actual_return_date IS NOT NULL;

-- Штраф за просрочку: 50% суточной ставки за каждый день
INSERT INTO payments (rental_id, amount, paid_at, method, payment_type)
SELECT rental_id,
       round(daily_rate * 0.5 * (actual_return_date - planned_end_date), 2),
       actual_return_date + TIME '12:05',
       'карта', 'штраф'
FROM rentals
WHERE actual_return_date > planned_end_date;

-- Возврат залога
INSERT INTO payments (rental_id, amount, paid_at, method, payment_type)
SELECT rental_id, deposit, actual_return_date + TIME '12:10', 'карта', 'возврат залога'
FROM rentals
WHERE actual_return_date IS NOT NULL;

-- ---------------------------------------------------------------------
-- Статусы экземпляров по факту договоров
-- ---------------------------------------------------------------------
UPDATE rental_units SET status = 'в прокате'
WHERE unit_id IN (SELECT unit_id FROM rentals WHERE actual_return_date IS NULL);

UPDATE rental_units SET status = 'в ремонте'
WHERE status = 'доступен' AND random() < 0.07;

-- Обновляем статистику для планировщика
ANALYZE;

-- Проверка: сколько строк получилось
SELECT 'customers' AS table_name, count(*) FROM customers
UNION ALL SELECT 'employees',     count(*) FROM employees
UNION ALL SELECT 'manufacturers', count(*) FROM manufacturers
UNION ALL SELECT 'categories',    count(*) FROM categories
UNION ALL SELECT 'instruments',   count(*) FROM instruments
UNION ALL SELECT 'rental_units',  count(*) FROM rental_units
UNION ALL SELECT 'sales',         count(*) FROM sales
UNION ALL SELECT 'sale_items',    count(*) FROM sale_items
UNION ALL SELECT 'rentals',       count(*) FROM rentals
UNION ALL SELECT 'payments',      count(*) FROM payments;
