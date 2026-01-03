-- SELECT * FROM CUSTOMER LIMIT 20

-- 1.what is the total revenune created by male and female customers
select gender,sum(purchase_amount) as revenue
from customer
group by gender

-- 2.which customers used discount but still sepnt more than average purchase amount
select customer_id,purchase_amount
from customer
where discount_applied='Yes' and purchase_amount>=(select avg(purchase_amount) from customer)

-- 3.which are top5 products with highest avg review rating?
select item_purchased,round(avg(review_rating::numeric),2) as "Avergae product rating"
from customer
group by item_purchased
order by avg(review_rating) desc
limit 5;

-- 4.compare the average purchase amounts between standard and express shipping
select shipping_type,avg(purchase_amount)
from customer
where shipping_type in('Standard','Express')
group by shipping_type

-- 5.do subscribed customers spent more?compare avg spend and total revenue between suvscribers and non subscribbers
select subscription_status,count(customer_id) as total_customer,round(avg(purchase_amount),2) as avg_spend,round(sum(purchase_amount),2) as total_revenue
from customer
group by subscription_status
order by total_revenue,avg_spend

-- 6.which 5 products have the highest percentage of purchases with discounts applied
select item_purchased,100*sum(case when discount_applied='Yes' then 1 else 0 end)/count(*) as discount_rate
from customer
group by item_purchased
order by discount_rate desc 
limit 5

-- 7.segment customers into new,returning and loyal based
-- on their total number of previos purchases and show the count of each segment.

with customer_type as(
select customer_id,previous_purchases,
case
	when previous_purchases=1 then 'New'
	when previous_purchases between 2 and 10 then 'Returning'
	else 'Loyal'
	end as customer_segment
from customer	
)
    select customer_segment,count(*) as "Number of customers"
	from customer_type
	group by customer_segment


-- 8.what are the top3 most puchased products within each cateogory
with item_counts as(
	select category,item_purchased,count(customer_id) as total_orders,
	ROW_NUMBER() over(partition by category order by count(customer_id) desc) as item_rank
	from customer
	group by category,item_purchased
)

select item_rank,category,item_purchased,total_orders
from item_counts
where item_rank<=3;

-- 9.Are customers who are repeat buyers(more than 5 previous purchases) also likely to subscribe.
select subscription_status,count(customer_id) as repeat_buyers
from customer
where previous_purchases>5
group by subscription_status

-- 10.what is revenue contribution of each age group
select age_group,sum(purchase_amount) as revenue
from customer
group by age_group
order by revenue desc