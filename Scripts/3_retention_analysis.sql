-- How hasn't purchased recently? We want to classify the customer based on the date of his last 
-- purchase (more than six months ago ----> Churned customer; otherwise Active customer)
WITH customer_last_purchase AS(    
    SELECT 
        customerkey,
        cleaned_name,
        orderdate,
        ROW_NUMBER() OVER (PARTITION BY customerkey ORDER BY orderdate DESC) AS rn,
        first_purchase_date
    FROM 
        cohort_analysis
),
churned_customer AS(
    SELECT
        customerkey,
        cleaned_name,
        orderdate AS last_purchased_name,
        CASE
            WHEN orderdate < (SELECT MAX(orderdate) FROM sales) - INTERVAL '6 months' THEN 'Churned'
            ELSE 'Active'
        END AS customer_status
    FROM customer_last_purchase
    WHERE rn = 1
        AND first_purchase_date < (SELECT MAX(orderdate) FROM sales) - INTERVAL '6 months' -- we dont want customers that have recently buyed
                                                        -- cause we dont know if they are going to be churned in the next 6 monts
                                                        -- if we dont filter this customers our results could be strongly biased
)
SELECT
    customer_status,
    COUNT(customerkey) AS num_customers,
    SUM(COUNT(customerkey)) OVER() AS total_customers,
    ROUND(COUNT(customerkey) / SUM(COUNT(customerkey)) OVER(), 2) AS status_percentage
FROM churned_customer
GROUP BY customer_status