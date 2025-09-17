select name from sysobjects where xtype='U'
select * from authors

select au_lname, city from authors
select * from authors where state = 'CA'
select * from authors where au_lname = 'White' and state = 'CA'

select * from titles

select title from titles where royalty >= 12 and royalty <= 24
SELECT TITLE FROM TITLES WHERE ROYALTY BETWEEN 12 AND 24

select * from titles order by price asc
select max(price) from titles
select avg(price) from titles

select type, avg(price) from titles group by type
select type, avg(price) from titles group by type having avg(price) > 15
select type, avg(price) as price , avg(ytd_sales) as yearly_sales from titles group by type


select "Name"=substring(au_fname,1,1)+'. '+ au_lname, phone from authors

select * from titles
select * from authors
select * from titleauthor

select au_lname, title, pub_name from titleauthor join authors on authors.au_id = titleauthor.au_id join titles on titleauthor.title_id = titles.title_id join publishers on titles.pub_id = publishers.pub_id

select * from publishers

select au_lname, pub_name from authors, publishers where authors.city = publishers.city

SELECT au_lname, authors.city, pub_name, publishers.city FROM authors, publishers WHERE authors.city=publishers.city

select * from titles where royalty = (select avg(royalty) from titles)

select title from titles where royalty = ( select avg(royalty) from titles)


use akif
create table customerandsupplier
(
 cusl_id char(6) primary key check(cusl_id like '[cs][0-9][0-9][0-9][0-9][0-9]'),
 cusl_fname varchar(15) not null,
 cusl_lname varchar(15),
 cusl_address text,
 cusl_telno char(12) check(cusl_telno like '[0][1][0-9]-[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
 cusl_city varchar(12) default 'Rajshahi',
 sales_amnt money check(sales_amnt >=0),
 proc_amnt money check(proc_amnt >=0)
 
)

create table Item
(
item_id char(6) primary key check(item_id like '[p][0-9][0-9][0-9][0-9][0-9]'),
item_name char(12),
item_category char(10),
item_price float(12) check (item_price >=0),
item_qoh int check(item_qoh >=0),
item_last_sold date default current_timestamp
)

create table Transactions
(
tran_id char(10) primary key check(tran_id like '[T][][][][][][][][][]'),
item_id char(6) foreign key references Item(item_id),
cusl_id char(6) foreign key references customerandsupplier(cusl_id),
tran_type char(1) check(tran_type like '[SO]'),
tran_quantity int check(tran_quantity >=0),
tran_date date default current_timestamp
)
alter table Transactions
drop constraint CK__Transacti__tran___02084FDA
alter table Transactions 
add constraint chk_tran_id
check(tran_id like '[T][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')

EXEC sp_helpconstraint 'Transactions';

drop table customerandsupplier


select name from sysobjects where xtype='U'

INSERT into customerandsupplier
(cusl_id, cusl_fname, cusl_lname, cusl_address, cusl_telno, cusl_city, sales_amnt, proc_amnt)
VALUES
('c00001', 'Rahim', 'Uddin', 'Dhaka, Bangladesh', '017-12345678', 'Dhaka', 15000, 5000),
('s00002', 'Karim', 'Ahmed', 'Rajshahi, Bangladesh', '018-87654321', 'Rajshahi', 0, 30000),
('c00003', 'Nusrat', 'Jahan', 'Chittagong, Bangladesh', '019-11112222', 'Chittagong', 22000, 0),
('s00004', 'Akash', 'Hossain', 'Khulna, Bangladesh', '016-99998888', 'Khulna', 0, 18000),
('c00005', 'Mehedi', 'Hasan', 'Sylhet, Bangladesh', '015-55556666', 'Sylhet', 12000, 0);

INSERT INTO Item
(item_id, item_name, item_category, item_price, item_qoh, item_last_sold)
VALUES
('p00001', 'Laptop', 'Electronic', 75000, 10, '2025-09-01'),
('p00002', 'Mobile', 'Electronic', 25000, 50, '2025-09-10'),
('p00003', 'Chair', 'Furniture', 3000, 100, '2025-08-20'),
('p00004', 'Table', 'Furniture', 7000, 40, '2025-09-05'),
('p00005', 'Pen', 'Stationary', 20, 500, '2025-09-15');



INSERT INTO Transactions
(tran_id, item_id, cusl_id, tran_type, tran_quantity, tran_date)
VALUES
('T000000001', 'p00001', 'c00001', 'S', 1, '2025-09-12'), -- Rahim bought Laptop
('T000000002', 'p00002', 'c00003', 'S', 2, '2025-09-14'), -- Nusrat bought 2 Mobiles
('T000000003', 'p00003', 'c00005', 'S', 5, '2025-09-15'), -- Mehedi bought 5 Chairs
('T000000004', 'p00004', 's00002', 'O', 10, '2025-09-10'),-- Ordered 10 Tables from Karim (supplier)
('T000000005', 'p00005', 's00004', 'O', 200, '2025-09-13');-- Ordered 200 Pens from Akash (supplier)

select * from customerandsupplier
select * from Item
select * from Transactions

select cusl_fname, item_name from customerandsupplier join Transactions on customerandsupplier.cusl_id = Transactions.cusl_id join Item on Transactions.item_id = Item.item_id



-- Discussion 3
-- Stored procedure

use pubs
select * from authors
select * from titleauthor

--1
--creating a stored procedure
create proc sp_showTitleandAuthor
as
begin
select au_lname from authors where au_id in  (select au_id from titleauthor where title_id='BU1032')
end

--Modifying exiting stored procedure
alter proc sp_showTitleandAuthor
as
begin
select au_lname from authors
end

exec sp_showTitleandAuthor

drop proc sp_showTitleandAuthor

--2
-- Parametarized procedure
create proc sp_TitleandAuthor @titleid char(15)
as 
begin
select au_lname from authors where au_id in (select au_id from titleauthor where title_id = @titleid)
end

exec sp_TitleandAuthor 'BU1032'

--3
-- Updating price
create proc sp_updateprice @titleid char(15)
as 
begin
	declare @price money
	select @price = price from titles where title_id = @titleid
	set @price = @price + 0.1 * @price
	if @price <= 20
	update titles set price = @price where title_id = @titleid
end

exec sp_updateprice'BU1032'
select * from titles

-- task 1

alter proc sp_cip
as 
begin
select 'Category'=item_category, 'Total number of items'=sum(item_qoh), 'Average Price'=avg(item_price) from Item group by item_category
end

exec sp_cip

--task 2
select * from Item
create proc sp_task2 @categoryname char(15), @pricevalue float
as
begin
select * from Item where item_category = @categoryname and item_price < @pricevalue
end

exec sp_task2 'Electronic', 100000

--task 3
select * from Item
create proc sp_task3 @categoryname char(15), @averagevalue float
as
begin
	declare @present_avg_price float
	select @present_avg_price = avg(item_price) from Item where item_category = @categoryname
	while @present_avg_price <= @averagevalue
		begin
			update Item set item_price = item_price + 0.1*item_price where item_category = @categoryname
			select @present_avg_price = avg(item_price) from Item where item_category = @categoryname
		end
end

exec sp_task3 'Furniture', 75000

select * from Item

-- Discusion 4
-- 1
-- Creating a Trigger
use akif

create trigger trg_show on Item for insert
as
begin
print 'Data Inserted in Item Table'
end


insert into Item(item_id, item_name, item_category, item_price, item_qoh, item_last_sold)
values ('p00006','Fan','Electronic',1000,5, '2025-09-17')


select * from Item
select * from Transactions


-- 2
create trigger trg_update_item on Transactions for insert
as
begin
	declare @itemid char(6), @trantype char(1), @tranquantity int
	select @itemid=item_id, @trantype=tran_type, @tranquantity=tran_quantity from inserted
	if(@trantype = 'S')
		update Item set item_qoh = item_qoh - @tranquantity where item_id = @itemid
		else
		update Item set item_qoh = item_qoh + @tranquantity where item_id = @itemid
end

insert into Transactions(tran_id, item_id, cusl_id, tran_type, tran_quantity, tran_date)
values('T000000007', 'p00003', 'c00003', 'S', 25, '2025-09-17')

select * from Item
select * from Transactions

-- Assignment
select * from customerandsupplier
select * from Transactions
select * from Item
create trigger trg_update_sold_proc_amount on Transactions for insert
as
begin

