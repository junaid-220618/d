use pubs
select name from sysobjects where xtype='U'
select * from titles
select * from titleauthor
select * from authors
select * from publishers
select * from sales

-- 1(a)
select title, "Name"=substring(au_fname,1,1)+'. '+ au_lname, pub_name 
from titles join titleauthor on titles.title_id = titleauthor.title_id 
join authors on titleauthor.au_id = authors.au_id 
join publishers on titles.pub_id = publishers.pub_id

-- 1(b)
select title, sum(qty) from titles 
join sales on titles.title_id = sales.title_id
group by title
having sum(qty) > 40
order by sum(qty) asc

-- 1(c)
create proc sp_1_c @category_name char(15), @desired_average_value float
as
begin
	declare @current_avg_price float
	select @current_avg_price = avg(price) from titles where type = @category_name

	while @current_avg_price < @desired_average_value
		begin
			update titles
			set price = price + 0.1 * price
			select @current_avg_price = avg(price) from titles where type = @category_name
		end

end

select * from titles
exec sp_1_c 'psychology', 20

-- 2
-- 2(a)
create database GoldenBasket
use GoldenBasket

create table Customers
(
Customer_id char(6) primary key check(Customer_id like '[C][U][0-9][0-9][0-9][0-9]'),
Name varchar(20),
Phone_Number varchar(15) check(Phone_Number like '[0][1][0-9]-[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
Gender char(1) check(Gender like '[MF]')
)
select * from Customers

create table Products 
(
Product_ID char(10) primary key check(Product_ID like '[P][R][0-9][0-9][0-9][0-9]'),
Product_Name varchar(20),
Price float,
Quantity_available int
)
select * from Products

create table Purchases 
(
Purchase_ID int primary key,
Customer_ID char(6) foreign key references Customers(Customer_ID),
Product_ID char(10) foreign key references Products(Product_ID),
Enrollment_date date default getdate()
)

-- Customers
INSERT INTO Customers (Customer_ID, Name, Phone_Number, Gender)
VALUES
('CU0001', 'Rahim', '017-12345678', 'M'),
('CU0002', 'Zorina', '018-87654321', 'F'),
('CU0003', 'Karim', '019-11112222', 'M');


-- Products
INSERT INTO Products (Product_ID, Product_Name, Price, Quantity_available)
VALUES
('PR0001', 'Laptop', 75000, 10),
('PR0002', 'Mobile', 25000, 50),
('PR0003', 'Chair', 3000, 100);


--Purchases
INSERT INTO Purchases (Purchase_ID,Customer_ID, Product_ID)
VALUES
(001,'CU0001', 'PR0001'),
(002,'CU0002', 'PR0002'),
(003,'CU0003', 'PR0003');

select * from Customers
select * from Products
select * from Purchases

-- 2(b)
update Customers
set Phone_Number = '017-11114444'
where Name = 'Zorina'


select * from Customers

--2(c)
CREATE TRIGGER trg_UpdateQuantity
ON Purchases
AFTER INSERT
AS
BEGIN
    UPDATE Products
    SET Quantity_available = Quantity_available - 1
    WHERE Product_ID = (SELECT Product_ID FROM inserted);
END;

drop trigger trg_UpdateQuantity

INSERT INTO Purchases (Purchase_ID,Customer_ID, Product_ID)
VALUES
(5,'CU0003', 'PR0003');

select * from Products;

select * from Purchases;

select * from Customers