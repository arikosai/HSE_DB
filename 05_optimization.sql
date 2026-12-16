-- =====================================================================
-- П.7. Оптимизация запроса п.4 (CTE: топ-5 моделей за 2026 год)
-- =====================================================================


-- ---------------------------------------------------------------------
-- БЛОК 1. Попытка: индекс по дате продажи
-- ---------------------------------------------------------------------
CREATE INDEX idx_sales_sale_date ON sales (sale_date);
ANALYZE sales;

-- План запроса п.4 после создания индекса:
EXPLAIN (ANALYZE, BUFFERS)
WITH model_sales AS (
    SELECT si.instrument_id,
           sum(si.quantity)                                               AS units_sold,
           sum(si.quantity * si.unit_price * (1 - si.discount_pct / 100)) AS revenue
    FROM sale_items si
    JOIN sales s ON s.sale_id = si.sale_id
    WHERE s.sale_date >= DATE '2026-01-01'
      AND s.sale_date <  DATE '2027-01-01'
    GROUP BY si.instrument_id
),
total AS (SELECT sum(revenue) AS total_revenue FROM model_sales)
SELECT m.name, i.model_name, c.name, ms.units_sold,
       round(ms.revenue, 2), round(100 * ms.revenue / t.total_revenue, 1)
FROM model_sales ms
JOIN total t         ON true
JOIN instruments i   ON i.instrument_id   = ms.instrument_id
JOIN manufacturers m ON m.manufacturer_id = i.manufacturer_id
JOIN categories c    ON c.category_id     = i.category_id
ORDER BY ms.revenue DESC
LIMIT 5;


-- ---------------------------------------------------------------------
-- БЛОК 2. Пересмотр структуры: материализованное представление
-- (предварительно агрегированная выручка по месяцам и моделям)
-- ---------------------------------------------------------------------
CREATE MATERIALIZED VIEW mv_model_month_sales AS
SELECT date_trunc('month', s.sale_date)::date AS month,
       si.instrument_id,
       sum(si.quantity)                                               AS units_sold,
       sum(si.quantity * si.unit_price * (1 - si.discount_pct / 100)) AS revenue
FROM sales s
JOIN sale_items si ON si.sale_id = s.sale_id
GROUP BY 1, 2;

ANALYZE mv_model_month_sales;

-- Тот же отчёт, переписанный на представление:
EXPLAIN (ANALYZE, BUFFERS)
WITH model_sales AS (
    SELECT instrument_id,
           sum(units_sold) AS units_sold,
           sum(revenue)    AS revenue
    FROM mv_model_month_sales
    WHERE month >= DATE '2026-01-01'
      AND month <  DATE '2027-01-01'
    GROUP BY instrument_id
),
total AS (SELECT sum(revenue) AS total_revenue FROM model_sales)
SELECT m.name, i.model_name, c.name, ms.units_sold,
       round(ms.revenue, 2), round(100 * ms.revenue / t.total_revenue, 1)
FROM model_sales ms
JOIN total t         ON true
JOIN instruments i   ON i.instrument_id   = ms.instrument_id
JOIN manufacturers m ON m.manufacturer_id = i.manufacturer_id
JOIN categories c    ON c.category_id     = i.category_id
ORDER BY ms.revenue DESC
LIMIT 5;

-- Представление хранит снимок данных; после новых продаж его обновляют:
-- REFRESH MATERIALIZED VIEW mv_model_month_sales;


-- ---------------------------------------------------------------------
-- БЛОК 3. Где индекс действительно нужен: точечный поиск по внешнему ключу
-- Задача: история покупок одного клиента (customer_id нигде не индексирован)
-- ---------------------------------------------------------------------

-- 3а. До создания индекса:
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM sales WHERE customer_id = 777;

-- 3б. Создаём индекс на внешний ключ:
CREATE INDEX idx_sales_customer_id ON sales (customer_id);
ANALYZE sales;

-- 3в. После создания индекса:
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM sales WHERE customer_id = 777;
