CREATE TABLE sales (
    row_id        INT PRIMARY KEY,
    order_id      VARCHAR(25),
    order_date    DATE,
    ship_date     DATE,
    ship_mode     VARCHAR(30),
    customer_id   VARCHAR(25),
    customer_name VARCHAR(100),
    segment       VARCHAR(30),
    country       VARCHAR(50),
    city          VARCHAR(100),
    state         VARCHAR(50),
    postal_code   VARCHAR(20),
    region        VARCHAR(30),
    product_id    VARCHAR(30),
    category      VARCHAR(30),
    sub_category  VARCHAR(50),
    product_name  TEXT,
    sales         NUMERIC(12, 2),
    quantity      INT,
    discount      NUMERIC(5, 2),
    profit        NUMERIC(12, 2)
);


select * from sales



-- EDA
--1
SELECT DISTINCT
	COUNT(*)
FROM
	sales;


--2
SELECT
	segment,
	MAX(profit),
	MIN(profit)
FROM
	sales
GROUP BY
	segment




SELECT
	customer_id,
	customer_name,
	RANK() OVER (
		ORDER BY
			SUM(sales) DESC
	) AS customer_rank
FROM
	sales
GROUP BY
	1,
	2;

--yoy
 
with Yearly_sales as  (SELECT
	DATE_PART('YEAR', order_date) AS YEAR,
	SUM(sales) AS total_sales
	
FROM
	sales
group by year
)
SELECT
	*,
	LAG(total_sales, 1) OVER (
		ORDER BY
			year
	) AS lag_sales , 
	round(( total_sales - LAG(total_sales, 1) OVER ( ORDER BY year) ) /  LAG(total_sales, 1) OVER ( ORDER BY year) * 100,2) as yoy_pct
FROM
	Yearly_sales ;



--mom



with monthly_sales as  (SELECT
	DATE_PART('month', order_date) AS month, DATE_PART('YEAR', order_date) AS YEAR ,
	SUM(sales) AS total_sales
FROM
	sales
group by month , 2
order by  Year desc
) 

SELECT * ,
	lag(total_sales,1) over (order by year ,month ) as prevs_m ,
	(total_sales - lag(total_sales,1) over (order by year ,month ) )/ lag(total_sales,1) over (order by year ,month ) *100
	
FROM 
	monthly_sales ;




-- 3-Month & 6-Month Moving Averages


with monthly_sales as  (SELECT
	DATE_PART('month', order_date) AS month, DATE_PART('YEAR', order_date) AS YEAR ,
	SUM(sales) AS total_sales
FROM
	sales
group by month , Year
order by  Year , month
) 

select * , 
		round(avg(total_sales) over (order by year , month   					--3month moving avg
		rows between 2 PRECEDING and current row ),2) as ma_3m ,
		round(avg(total_sales) over (order by year , month						--6month moving avg
		rows between 5 PRECEDING and current row ),2) as ma_6m ,
		
FROM 
	monthly_sales ;





with monthly_sales as  (SELECT
	DATE_PART('month', order_date) AS month, DATE_PART('YEAR', order_date) AS YEAR ,
	SUM(sales) AS total_sales
FROM
	sales
group by month , Year
order by  Year , month
) 
select * , 
		avg(total_sales) over (partition by year) 
from monthly_sales







-- mothly spikes


with month_s as  (SELECT
	DATE_PART('month', order_date) AS month,
	SUM(sales) AS total_sales
FROM
	sales
	group by month)
SELECT
    month,
    total_sales,
    ROUND(AVG(total_sales) OVER (), 2)                      AS overall_monthly_avg,
    ROUND(total_sales/ AVG(total_sales) OVER (), 2)     AS seasonality_index
FROM month_s
ORDER BY seasonality_index DESC;



-- master query



with monthly_sales as  (SELECT
	DATE_trunc('month', order_date)::DATE AS sales_month, DATE_trunc('year', order_date)::DATE AS sales_year ,
	SUM(sales) AS total_sales
FROM
	sales
group by sales_month , sales_year
order by  sales_year , sales_month
) 
select
	sales_month , 
	total_sales ,
	round(avg(total_sales) over (order by sales_year , sales_month   					--3month moving avg
	rows between 2 PRECEDING and current row ),2) as ma_3m ,
	round(avg(total_sales) over (order by sales_year , sales_month						--6month moving avg
	rows between 5 PRECEDING and current row ),2) as ma_6m ,
	round((total_sales - lag(total_sales,12) over (order by sales_month))/lag(total_sales,12) over (order by sales_month ) ,2) as yoy_pct , -- yoy 
	sum(total_sales) over ( partition by sales_year order by sales_month) as ytd_sales  ---- ytd sales 
from monthly_sales

