SELECT * FROM customer_behavior.customer;

ALTER TABLE 
customer_behavior.customer
RENAME COLUMN 
`Purchase_Amount_(USD)`
TO purchase_amount;

show columns from
customer_behavior.customer;

SELECT
    Gender,
    SUM(purchase_amount) AS Revenue
FROM customer_behavior.customer
GROUP BY Gender;


SELECT
    customer_id,
    purchase_amount
FROM customer_behavior.customer
WHERE discount_applied = 'Yes'
AND purchase_amount >= (
    SELECT AVG(purchase_amount)
    FROM customer_behavior.customer
);



select item_purchased, round(avg(review_rating),2) as "Average Product Rating"
from customer_behavior.customer
group by Item_Purchased
order by avg(Review_Rating) desc
limit 10;


select shipping_type,
round(avg(purchase_amount),2)
from customer_behavior.customer
where Shipping_Type in ('standard','express')
group by Shipping_Type;


select subscription_status,
COUNT(customer_id) as total_customer,
round(avg(purchase_amount),2) as avg_spend,
round(sum(purchase_amount),2) as total_revenue
from customer_behavior.customer
group by Subscription_Status
order by total_revenue, avg_spend desc;



SELECT
    item_purchased,
    ROUND(
        100 * SUM(
            CASE
                WHEN discount_applied = 'yes' THEN 1
                ELSE 0
            END
        ) / COUNT(*), 2
    ) AS discount_rate
FROM customer_behavior.customer
GROUP BY item_purchased
ORDER BY discount_rate DESC
LIMIT 5;


with customer_type as (
select customer_id,previous_purchases,
case
when previous_purchases = 1 then 'new'
when previous_purchases between 2 and 10 then 'Returning'
else 'loyal'
end as customer_segment
from customer_behavior.customer
)

select customer_segment, count(*) as "Number of Customers"
from customer_type
group by customer_segment;


with item_counts as (
select category,
item_purchased,
count(customer_id) as total_orders,
ROW_NUMBER() over(partition by category order by count(customer_id) desc) as item_rank
from customer_behavior.customer
group by Category, Item_Purchased
)

select item_rank, category, item_purchased, total_orders
from item_counts
where item_rank <= 3;



select subscription_status,
count(customer_id) as repeat_buyers
from customer_behavior.customer
where Previous_Purchases > 5
group by Subscription_Status;





WITH age_categories AS (
    SELECT
        customer_id,
        purchase_amount,
        NTILE(4) OVER (ORDER BY Age) AS age_rank
    FROM customer_behavior.customer
)

SELECT
    CASE
        WHEN age_rank = 1 THEN 'Young Adult'
        WHEN age_rank = 2 THEN 'Adult'
        WHEN age_rank = 3 THEN 'Middle-aged'
        WHEN age_rank = 4 THEN 'Senior'
    END AS age_group,

    SUM(purchase_amount) AS total_revenue

FROM age_categories

GROUP BY age_rank

ORDER BY age_rank;


