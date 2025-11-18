SELECT * FROM customer_shopping.cust_shop;

#question 1 : total revenue genrated by male vs female

create view q01 as
select gender,sum(purschase_amount) as revenue
from cust_shop
group by gender;

select * from q01;

#question 2 : customer used discount but still spent more than avg purchase amount

create view q02 as
select customer_id,purschase_amount 
from cust_shop
where discount_applied ='Yes' and purschase_amount >= (select avg(purschase_amount) from cust_shop);

select * from q02;

#question 3: top 5 products with highest avg review rating

create view q03 as
select item_purchased, ROUND(AVG(CAST(review_rating AS DECIMAL(10,2))), 2) as 'avg_prod_rating' 
from cust_shop
group by item_purchased
order by avg(review_rating) desc limit 5;

select * from q03;

#question 4 : compare avg purchase amount of standard and express shipping

create view q04 as
select shipping_type,round(avg(purschase_amount),2)as 'avg_purchase_amount'
from cust_shop
where shipping_type in ('Standard','Express')
group by shipping_type;

select * from q04;

#question 5 : do sub customer spend more? compare avg spend and tot revenue bw sub and non-sub

create view q5 as
select count(customer_id),subscription_status,avg(purschase_amount),sum(purschase_amount) from cust_shop
group by subscription_status
;

select * from q5;

#question 6 : which product have highest % of purchase with discounts

create view q6 as
select item_purchased , round(sum(case when discount_applied ='Yes' then 1 else 0 end)/count(item_purchased)*100,2)as discount_rate from cust_shop
group by item_purchased
order by discount_rate desc limit 5;

select * from q6;

#question 7 : segmnt customer to new,returning and loyal based on total no of previous purchase . also show count of each

with customer_type as(
select customer_id,previous_purchases,
case when previous_purchases =1 then 'New'
	when previous_purchases between 2 and 10 then 'Returning'
	else 'Loyal'
	end as customer_segment
from cust_shop
)
select customer_segment,count(customer_id)as 'No of customer'
from customer_type
group by customer_segment;

#question 8 : top 3 most purchased within each category

with item_counts as(
select category,item_purchased,count(customer_id) as total_orders,
row_number()over(partition by category 
	order by count(customer_id)desc) as item_rank
from cust_shop
group by category,item_purchased
)
select item_rank,category,item_purchased,total_orders 
from item_counts
where item_rank<=3;

#question 9 : are cust with more than 5 prev purchases likely to sub

create view q09 as
select subscription_status,count(customer_id) as repeated_buyer 
from cust_shop
where previous_purchases >5
group by subscription_status;

select * from q09;

#question 10 : what is revenue contribution of each age group

create view q10 as
select age_group,sum(purschase_amount) as total_revenue from cust_shop
group by age_group
order by total_revenue desc;

select * from q10;






