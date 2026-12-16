-- =====================================================================
-- П.7. Анализ производительности — запрос п.4 (CTE), состояние ДО оптимизации
-- =====================================================================
EXPLAIN (ANALYZE, BUFFERS)
WITH model_sales AS (                       -- CTE 1: выручка по моделям
    SELECT si.instrument_id,
           sum(si.quantity)                                              AS units_sold,
           sum(si.quantity * si.unit_price * (1 - si.discount_pct / 100)) AS revenue
    FROM sale_items si
    JOIN sales s ON s.sale_id = si.sale_id
    WHERE s.sale_date >= DATE '2026-01-01'
      AND s.sale_date <  DATE '2027-01-01'
    GROUP BY si.instrument_id
),
total AS (                                  -- CTE 2: общая выручка за год
    SELECT sum(revenue) AS total_revenue
    FROM model_sales
)
SELECT m.name                          AS manufacturer,
       i.model_name,
       c.name                          AS category,
       ms.units_sold,
       round(ms.revenue, 2)            AS revenue,
       round(100 * ms.revenue / t.total_revenue, 1) AS share_pct
FROM model_sales ms
JOIN total t         ON true
JOIN instruments i   ON i.instrument_id   = ms.instrument_id
JOIN manufacturers m ON m.manufacturer_id = i.manufacturer_id
JOIN categories c    ON c.category_id     = i.category_id
ORDER BY ms.revenue DESC
LIMIT 5;
