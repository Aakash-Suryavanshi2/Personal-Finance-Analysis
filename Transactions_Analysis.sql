/*
	Creating table for the dataset
*/
Drop table if exists transactions_analysis;
Create table transactions_analysis (
	Transaction_date date,
	Description varchar(250),
	Category varchar(250),
	Amount decimal(10,2)
)

/*
	Splitting transactions into categories
*/
	Select 
		t.category, sum(t.amount) as total_spent
	From
		transactions_analysis t
	Group by
		t.category

/*
	Grouping transactions by month
*/

	drop table if exists monthly_costs;
	create temp table monthly_costs as
		select
			date_trunc('month', t.Transaction_date)  as month, sum(amount) as total_spent
		from
			transactions_analysis t
		group by
			date_trunc('month', t.Transaction_date)
		order by
			month

/*
	Find most amount of transactions in a single day
*/
	select
		t.Transaction_date, count(t.Transaction_date) as total_transactions_per_day , sum(t.amount) as total_amount_per_day
	from
		transactions_analysis t
	group by 
		t.Transaction_date
	order by
		count(t.Transaction_date) desc


/*
	Find most amount spend in a single day
*/
	select 
		t.Transaction_date, sum(t.amount) as total_per_day
	from
		transactions_analysis t
	group by
		t.Transaction_date
	order by
		sum(t.amount) desc


/*
	Creating temp table for month_data
*/
	drop table if exists monthly_data;
	create temp table monthly_data as (
    select
        date_trunc('month', t.Transaction_date) as month,
        case
            when extract(dow from Transaction_date) in (0, 6) then 'Weekend'
            else 'Weekday'
        end as day_type,
        t.amount
    from transactions_analysis t
	)


/*
	Splitting transactions into weekdays vs weekends per month
*/

	select
	    m.month,
	    m.day_type,
	    sum(m.amount) as total_spent
	from monthly_data m
	group by
	    m.month, m.day_type
	order by
	    m.month, m.day_type;


/*
	Finding avg of spent on weekends vs weekdays
*/


	select
	    m.day_type, count(*) as num_transactions, sum(m.amount) as total_spent, avg(m.amount) as avg_spent_per_transaction
	from monthly_data m
	group by m.day_type;


/*
	Find top 5 highest transactions
*/
	select
		*
	from
		transactions_analysis t
	order by
		t.amount desc
	limit 5

/*
	Finding the avg daily, weekly, and monthly averages
*/
	with daily as (
		select
			sum(t.amount) / count(distinct t.Transaction_date) as daily_average
		from
			transactions_analysis t
	),
	weekly as (
		select
			avg(total_weekly_spending) as weekly_average
		from(
				select 
					date_trunc('week', t.Transaction_date) as week,
					sum(amount) as total_weekly_spending
				from
					transactions_analysis t
				group by
					week
			) w
	),
	monthly as (
		select
			avg(total_monthly_spending) as monthly_average
		from(
				select 
					date_trunc('month', t.Transaction_date) as month,
					sum(amount) as total_monthly_spending
				from
					transactions_analysis t
				group by
					month
			) m
	)
	select
		d.daily_average, w.weekly_average, m.monthly_average
	from
		daily d, weekly w, monthly m


 
