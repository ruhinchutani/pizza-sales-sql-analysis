USE pizzahut;

-- Query 1: Total Orders
SELECT COUNT(order_id) AS total_orders FROM orders;

-- Query 2: Total Revenue
SELECT ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id;

-- Query 3: Highest priced pizza
SELECT pt.name, p.price
FROM pizza_types pt
JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
ORDER BY p.price DESC
LIMIT 1;

-- Query 4: Most common pizza size
SELECT p.size, SUM(od.quantity) AS total_quantity
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY p.size
ORDER BY total_quantity DESC;

-- Query 5: Top 5 most ordered pizzas
SELECT pt.name, SUM(od.quantity) AS total_quantity
FROM pizza_types pt
JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY total_quantity DESC
LIMIT 5;

-- Query 6: Quantity ordered per category
SELECT pt.category, SUM(od.quantity) AS total_quantity
FROM pizza_types pt
JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od ON od.pizza_id = p.pizza_id
GROUP BY pt.category
ORDER BY total_quantity DESC;

-- Query 7: Orders by hour of the day
SELECT HOUR(`time`) AS order_hour, COUNT(order_id) AS total_orders
FROM orders
GROUP BY order_hour
ORDER BY order_hour;

-- Query 8: Number of pizza types in each category
SELECT category, COUNT(name) AS pizza_types_count
FROM pizza_types
GROUP BY category;

-- Query 9: Average pizzas ordered per day
SELECT ROUND(AVG(daily_quantity), 0) AS avg_pizzas_per_day
FROM (
    SELECT o.`date`, SUM(od.quantity) AS daily_quantity
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    GROUP BY o.`date`
) AS daily;

-- Query 10: Top 3 pizza types by revenue
SELECT pt.name, ROUND(SUM(od.quantity * p.price), 2) AS revenue
FROM pizza_types pt
JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY revenue DESC
LIMIT 3;

-- Query 11: Percentage contribution of each pizza type to revenue
SELECT pt.name,
       ROUND(SUM(od.quantity * p.price) * 100 /
             SUM(SUM(od.quantity * p.price)) OVER (), 2) AS revenue_pct
FROM pizza_types pt
JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY revenue_pct DESC;

-- Query 12: Cumulative revenue over time
SELECT `date`,
       ROUND(SUM(revenue) OVER (ORDER BY `date`), 2) AS cumulative_revenue
FROM (
    SELECT o.`date`, SUM(od.quantity * p.price) AS revenue
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    GROUP BY o.`date`
) AS daily;

-- Query 13: Top 3 pizza types by revenue in each category
SELECT category, name, ROUND(revenue, 2) AS revenue
FROM (
    SELECT category, name, revenue,
           RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk
    FROM (
        SELECT pt.category, pt.name, SUM(od.quantity * p.price) AS revenue
        FROM pizza_types pt
        JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
        JOIN order_details od ON od.pizza_id = p.pizza_id
        GROUP BY pt.category, pt.name
    ) AS a
) AS b
WHERE rnk <= 3;