-- =====================================================================
-- Пункты 4–6: аналитические запросы
-- =====================================================================


-- =====================================================================
-- П.4. Запрос с CTE
-- Задача: топ-5 моделей по выручке за 2026 год и доля каждой модели
-- в общей выручке магазина за этот год.
-- =====================================================================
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


-- =====================================================================
-- П.5. Запрос с INNER JOIN и LEFT JOIN
-- Задача: контроль оплат. Неоплаченные чеки: кто покупал, кто продавал,
-- на какую сумму. Анонимные покупатели (customer_id IS NULL) тоже
-- попадают в отчёт благодаря LEFT JOIN.
--   INNER JOIN: чек -> сотрудник, чек -> позиции (у каждого чека они есть)
--   LEFT JOIN : чек -> клиент (может отсутствовать),
--               чек -> платежи (может отсутствовать — это и ищем)
-- =====================================================================
SELECT s.sale_id,
       s.sale_date::date                                   AS sale_date,
       COALESCE(c.last_name || ' ' || c.first_name,
                'Анонимный покупатель')                    AS customer,
       c.phone,
       e.last_name                                         AS seller,
       round(t.total_amount, 2)                            AS total_amount,
       COALESCE(p.paid_amount, 0)                          AS paid_amount,
       CASE
           WHEN p.paid_amount IS NULL             THEN 'не оплачен'
           WHEN p.paid_amount < t.total_amount    THEN 'оплачен частично'
           ELSE 'оплачен'
       END                                                 AS payment_status
FROM sales s
INNER JOIN employees e ON e.employee_id = s.employee_id
INNER JOIN (
        SELECT sale_id,
               sum(quantity * unit_price * (1 - discount_pct / 100)) AS total_amount
        FROM sale_items
        GROUP BY sale_id
    ) t ON t.sale_id = s.sale_id
LEFT JOIN customers c ON c.customer_id = s.customer_id
LEFT JOIN (
        SELECT sale_id, sum(amount) AS paid_amount
        FROM payments
        WHERE sale_id IS NOT NULL
        GROUP BY sale_id
    ) p ON p.sale_id = s.sale_id
WHERE p.paid_amount IS NULL OR p.paid_amount < t.total_amount
ORDER BY t.total_amount DESC
LIMIT 20;


-- =====================================================================
-- П.6а. Оконные функции: динамика выручки по месяцам
-- Функции: LAG, SUM() OVER, RANK
--   LAG        — выручка предыдущего месяца и прирост к нему
--   SUM() OVER — накопленная выручка с начала года (PARTITION BY год)
--   RANK       — место месяца среди месяцев своего года
-- =====================================================================
WITH monthly AS (
    SELECT date_trunc('month', s.sale_date)::date AS month,
           sum(si.quantity * si.unit_price * (1 - si.discount_pct / 100)) AS revenue
    FROM sales s
    JOIN sale_items si ON si.sale_id = s.sale_id
    GROUP BY 1
)
SELECT month,
       round(revenue, 0)                                              AS revenue,
       round(LAG(revenue) OVER (ORDER BY month), 0)                   AS prev_month_revenue,
       round(100 * (revenue - LAG(revenue) OVER (ORDER BY month))
                 / LAG(revenue) OVER (ORDER BY month), 1)             AS growth_pct,
       round(SUM(revenue) OVER (PARTITION BY EXTRACT(year FROM month)
                                ORDER BY month), 0)                   AS ytd_revenue,
       RANK() OVER (PARTITION BY EXTRACT(year FROM month)
                    ORDER BY revenue DESC)                            AS rank_in_year
FROM monthly
ORDER BY month;


-- =====================================================================
-- П.6б. Оконные функции: лучшие модели внутри каждой категории
-- Функции: ROW_NUMBER, AVG() OVER
--   ROW_NUMBER — номер модели по выручке внутри категории
--   AVG() OVER — средняя выручка по моделям категории (для сравнения)
-- =====================================================================
WITH model_revenue AS (
    SELECT i.instrument_id, i.model_name, c.name AS category,
           sum(si.quantity * si.unit_price * (1 - si.discount_pct / 100)) AS revenue
    FROM sale_items si
    JOIN instruments i ON i.instrument_id = si.instrument_id
    JOIN categories  c ON c.category_id   = i.category_id
    GROUP BY i.instrument_id, i.model_name, c.name
),
ranked AS (
    SELECT category, model_name, revenue,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY revenue DESC) AS rn,
           AVG(revenue) OVER (PARTITION BY category)                       AS category_avg
    FROM model_revenue
)
SELECT category, rn AS place, model_name,
       round(revenue, 0)      AS revenue,
       round(category_avg, 0) AS category_avg,
       round(100 * (revenue - category_avg) / category_avg, 0) AS vs_avg_pct
FROM ranked
WHERE rn <= 2
ORDER BY category, rn;
