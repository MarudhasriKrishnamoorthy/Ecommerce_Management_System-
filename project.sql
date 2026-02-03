create database project;
use project;

show tables;

SELECT * FROM order_table;
desc order_table;

alter table order_table modify order_date date;
alter table order_table add primary key (order_id);
desc order_table;

SELECT *FROM customer_table;
desc customer_table;
alter table customer_table modify account_created date;
alter table customer_table modify last_login DATE;

alter table customer_table add primary key (customer_id);

desc customer_table;

SELECT * FROM shipping_tab;
alter table shipping_tab add primary key (order_id);
desc shipping_tab;

SELECT * FROM product_table;
alter table product_table add primary key (product_id);
desc product_table;

SELECT * FROM payment_status;
alter table payment_status add primary key (order_id);
desc payment_status;

-- add foreign key
-- customer to orders 
alter table order_table add constraint ord_cus_fk 
foreign key (customer_id) references customer_table(customer_id);

-- order to payment_status
ALTER TABLE payment_status
ADD CONSTRAINT pay_ord_fk
FOREIGN KEY(order_id) REFERENCES order_table(order_id);


alter table order_table add constraint pr_or_fk
foreign key(product_id) references product_table(product_id);

alter table shipping_tab add constraint sh_ord_fk
foreign key(order_id) references order_table (order_id);

ALTER TABLE payment_status
DROP CONSTRAINT ord_pay_fk;

/* Project Task1 :
Update loyalty points for customers based on age.
•	Hint : age <25 then add 10 loyalty points
age between 25 and 40 then add 20  loyalty points
otherwise add 5 loyalty points
*/

SELECT * FROM customer_table;
 
UPDATE customer_table 
SET 
    loyalty_points = loyalty_points + 10
WHERE
    age < 25;
UPDATE customer_table 
SET 
    loyalty_points = loyalty_points + 20
WHERE
    age BETWEEN 25 AND 40;
UPDATE customer_table 
SET 
    loyalty_points = loyalty_points + 5
WHERE
    age > 40;
select * from customer_table;
/*
Project Task2:
Get total order value per country and classify sales category.
•	Hint: (Sales category Criteria)
sum(order_value) >100000 then "High"
sum(order_Value) between 50000 and 100000 then "medium"
other wise Low
*/

select * from customer_table;

SELECT 
    c.country,
    SUM(o.order_value) AS total_order_value,
   case 
        when SUM(o.order_value) > 100000 THEN 'High'
        when SUM(o.order_value) BETWEEN 50000 AND 100000 THEN 'Medium'
        else 'Low'
    END as sales_value
FROM order_table o
JOIN customer_table c
    ON o.customer_id = c.customer_id
GROUP BY c.country
ORDER BY total_order_value DESC;

/*
Project Task3:
Pivot total order quantity per payment method.
•	Hint:Payment_method = 'credit card" then add qty(Group) as Credit_card_qty
payment_method = 'paypal' then  add qty(Group) as pay_pal_qty
payment_method = 'cash' then add qty (group) as cash_qty
*/
select * from order_table;
select * from order_table where payment_method='cash';

SELECT 
    payment_method,
    SUM(CASE
        WHEN payment_method = 'credit card' THEN quantity
        ELSE 0
    END) AS credit_card_qty,
    SUM(CASE
        WHEN payment_method = 'paypal' THEN quantity
        ELSE 0
    END) AS paypal_qty,
    SUM(CASE
        WHEN payment_method = 'bank transfer' THEN quantity
        ELSE 0
    END) AS bank_qty,
    SUM(CASE
        WHEN payment_method = 'cash' THEN quantity
        ELSE 0
    END) AS cash_qty
FROM
    order_table
GROUP BY payment_method;
    
/*
Project Task4:
(Joins with Subquery) Find top 3 customers by total order value and Customer_id (using Rank).
•	Hint: Write an SQL query to retrieve the top 3 customers who have spent the highest total amount across all their orders.  
Hint: Write an SQL query to retrieve the top 3 customers who have spent the highest total amount across all their orders
*/

alter table customer_table add primary key (customer_id);
desc customer_table;

SELECT 
    c.customer_id,
    c.customer_name,
    t.total_order_value,
    t.ranks
FROM customer_table c
JOIN (
    SELECT 
        customer_id,
        SUM(order_value) AS total_order_value,
        RANK() OVER (ORDER BY SUM(order_value) DESC) AS ranks
    FROM order_table
    GROUP BY customer_id
) t
ON c.customer_id = t.customer_id
limit 3;

/*
Project Task5:
Task: Find products that have been ordered more than the average quantity.
•	Hint : Write an SQL query to identify products that are ordered in quantities higher than the average order quantity across all products.
*/

select * from product_table;
select * from order_table;

SELECT 
    p.product_id,
    p.product_name,
    SUM(o.quantity) AS total_quantity
FROM
    order_table o
        JOIN
    product_table p ON o.product_id = p.product_id
GROUP BY p.product_id , p.product_name
HAVING SUM(o.quantity) > (SELECT 
        AVG(quantity)
    FROM
        order_table)
ORDER BY total_quantity DESC;

select * from shipping_tab;
use project;

/* Project Task6:
Get all orders for a specific customer using customer_id
•	Hint : stored in procedures using In parameter
*/
select * from customer_table;
delimiter //
create procedure customers(in customer_id int)
begin 
select * from order_table as  o where o.customer_id=customer_id;
end//
delimiter ;  
call customers(5000);


/*
Project Task7:
Return the total spending of a customer.
•	Hint : stored in procedure using in out parameter and then return the spending customers
*/

delimiter $$
create procedure spending_customer1(in customer_id int , out spending_customers int)
begin
select sum(order_value) into spending_customers from order_table  o where 
o.customer_id = customer_id ;
end$$
delimiter ;
drop procedure spending_customer1;
DELIMITER $$

call spending_customer1(3,@spending_customers);
select(@spending_customers);

/*
Project Task8:
Automatically set loyalty points to 0 if NULL on insert.
•	Hint: apply triggers using before insert
*/

delimiter //
create trigger set_loyalty_points before insert on customer_table for each row
begin 
if new.loyalty_points is null then set new.loyalty_points =0;
end if;
end //
delimiter ;
INSERT INTO customer_table VALUES
(5001, 'Arjun Kumar', 'arjun@gmail.com', 'Male', 24, 'India', 'Chennai', '2023-01-15', '2024-12-20',null);
select * from customer_table;
select * from customer_table where customer_id = 5001;

/*
Project Task9:
After a new order is inserted, deduct quantity from product stock.
•	Hint1 : apply triggers using after insert(Insert event)
•	Hint2: In the concept of triggers, when an event is inserted using an AFTER INSERT trigger, the corresponding data should be updated in the secondary table.
*/

DELIMITER //

CREATE TRIGGER quantity_stock
AFTER INSERT ON order_table
FOR EACH ROW
BEGIN
    UPDATE product_table
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE product_id = NEW.product_id;
END
//
DELIMITER ;
select * from order_table;

INSERT INTO order_table VALUES
(5001, 1, 3, '2026-01-31', 'Delivered', 2, 10, 50, 'Credit Card', 1800);
INSERT INTO order_table
VALUES
(9001, 7, 20, '2026-01-31', 'Placed', 5, 50, 40, 'UPI', 3985);
select * from product_table;
select * from order_table where order_id=5001;
select * from product_table where product_id=3;
select * from order_table where order_id=9001;
select * from product_table where product_id=20;