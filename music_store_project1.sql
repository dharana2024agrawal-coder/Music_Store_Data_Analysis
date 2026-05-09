select * from album;

-- 1.senior most employee
select * from employee
order by levels desc
limit 1

-- 2.most billed invoice country name
select count(billing_country) as country_count, billing_country from invoice 
group by billing_country
order by country_count desc limit 1;

-- 3.top 3 values of total invoice
select * from invoice
order by total desc limit 3;

-- best customer city
select * from customer

select count(first_name)as customer_count, city from customer
group by city
order by customer_count desc limit 1;

select * from invoice;

-- city with max customers
select count(customer_id)as customer_count, billing_city from invoice
group by billing_city


-- 4.city with max invoice value
select sum(total) as total_invoice_value, billing_city
from invoice
group by billing_city
order by total_invoice_value desc limit 1;

-- 5.best customer who has spent the most monney
select * from customer;

select first_name from customer where customer_id = 
(select sum(total) as customer_sales_value
from invoice
group by customer_id
order by customer_sales_value desc limit 1)

select c.customer_id, c.first_name, c.last_name, sum(i.total) as customer_sales_value  
from customer as c
join invoice as i
on i.customer_id = c.customer_id
group by c.customer_id
order by customer_sales_value desc limit 1

select*from genre
select*from album
select*from track
select* from invoice
select * from invoice_line
select * from customer

-- top rock music listners
select distinct c.email, c.first_name, c.last_name
from customer as c 
join invoice as i on c.customer_id = i.customer_id
join invoice_line as il on i.invoice_id = il.invoice_id 
where track_id in
(select track_id from track join genre  
on track.genre_id = genre.genre_id 
where genre.name like'Rock')
order by email

-- select * from track
select * from track

-- top rock music composers
select a.artist_id, a.name, count(a.artist_id) as rock_track_count
from track as t
join album as al on al.album_id=t.album_id
join artist as a on a.artist_id = al.artist_id
join genre as g on g.genre_id=t.genre_id
where g.name = 'Rock'
group by a.artist_id
order by rock_track_count desc limit 10

-- song length more than avg
select t.milliseconds, t.name 
from track as t
where t.milliseconds> (select avg(t.milliseconds) from track as t)
order by t.milliseconds desc

-- set 3 q1 

with  highest_selling_artist as (
      select a.artist_id as artist_id, a.name as artist_name,
	  sum(il.quantity*il.unit_price) as amount_spend
      from invoice_line as il
      join track as t on t.track_id = il.track_id
      join album as al on al.album_id = t.album_id
      join artist as a on a.artist_id = al.artist_id
      group by 1
      order by 3 desc
	  limit 1
)
select c.customer_id, c.first_name, c.last_name,
sum (il.quantity*il.unit_price) as amount_spend,hsa.artist_name
from invoice as i
join customer as c on i.customer_id = c.customer_id
join invoice_line as il on i.invoice_id = il.invoice_id
join track as t on t.track_id = il.track_id
join album as al on al.album_id = t.album_id
join artist as a on a.artist_id = al.artist_id
join highest_selling_artist as hsa on hsa.artist_id = al.artist_id
group by 1,2,3,5
order by 4 desc

-- set 3 q2

with sample_table as 
(
     select count(il.quantity) as purchase, c.country, g.name as genre_name, g.genre_id,
	 row_number() over(partition by c.country order by count(il.quantity) desc) as rowno
     from invoice_line as il
     join invoice as i on il.invoice_id = i.invoice_id
     join customer as c on c.customer_id = i.customer_id
     join track as t on t.track_id = il.track_id
     join genre as g on g.genre_id=t.genre_id
	 group by 2,3,4
	 order by 2 asc, 1 desc
)
select rowno, country,genre_id, genre_name, purchase 
from sample_table where rowno=1

-- s3 q3
with recursive 
sample_table1 as
(
select sum(i.total) as purchase, c.country, c.first_name, c.last_name, i.customer_id
from customer as c
join invoice as i on c.customer_id = i.customer_id
group by 2,3,4,5
order by 1 desc
),
sample_table2 as
(
select max(purchase) as max_purchase, country
from sample_table1
group by country
)
select st1.country, st1.first_name, st1.last_name, st1.customer_id, st1.purchase
from sample_table1 as st1
join sample_table2 as st2 on st1.country = st2.country
where st1.purchase = st2.max_purchase
order by 1 asc