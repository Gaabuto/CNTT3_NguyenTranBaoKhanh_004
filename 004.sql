create database project004;
use project004;


-- table



create table Readers(
reader_id int primary key auto_increment,
full_name varchar(100) not null,
email varchar(100) unique not null,
phone_number char(9) not null,
created_at date not null default(now())
);

create table Membership_Details(
card_number varchar(255),
reader_id int,
ranks enum('Standard', 'VIP'),
expiry_date date not null,
citizen_id char(9) not null unique,
foreign key (reader_id) references Readers(reader_id),
primary key(card_number,reader_id)
);

create table categories(
category_id int primary key auto_increment,
category_name varchar(50) not null ,
descriptions varchar(250) not null
);

create table Books(
book_id int auto_increment,
title varchar(150) not null,
author varchar(150) not null,
category_id int,
price int not null check(price > 0),
stock_quantity int not null check(stock_quantity >= 0),
foreign key (category_id) references categories(category_id),
primary key(book_id,category_id)
);

create table Loan_Records(
loan_id int auto_increment,
reader_id int,
book_id int,
borrow_date date not null,
due_date date not null check(due_date > borrow_date ),
return_date date default (null),
foreign key(reader_id) references Readers(reader_id),
foreign key(book_id) references Books(book_id),
primary key (loan_id,reader_id,book_id)
);


-- data




insert into Readers(reader_id,full_name,email ,phone_number,created_at)
values
(1,'Nguyen Van A','anv@gmail.com',	901234567,1/15/2022),
(2	,'Tran Thi B','btt@gmail.com',912345678, 5/20/2022),
(3,'Le Van C','cle@yahoo.com',922334455,2/10/2023),
(4,'Pham Minh D','dpham@hotmail.com',933445566, 11/5/2023),
(5,'Hoang Anh E','ehoang@gmail.com',944556677, 1/12/2024);

insert into Membership_Details(card_number,reader_id,ranks,citizen_id)
values
('CARD-001',1,'Standard', 123456789),
('CARD-002',2,'VIP', 234567890),
('CARD-003',3,'Standard', 345678901),
('CARD-004',4,'VIP', 456789012),
('CARD-005',5,'Standard', 567890123);

insert into Categories(category_id,category_name,descriptions)
values
(1,'IT','Sách về công nghệ thông tin và lập trình'),
(2,'Kinh Te','Sách kinh doanh, tài chính, khởi nghiệp'),
(3,'Van Hoc','Tiểu thuyết, truyện ngắn, thơ'),
(4,'Ngoai Ngu','Sách học tiếng Anh, Nhật, Hàn'),
(5,'Lich Su','Sách nghiên cứu lịch sử, văn hóa');

insert into Books(book_id,title,author,category_id,price,stock_quantity)
values
(1,'Clean Code','Robert C. Martin' ,1,450000,10),
(2,'Dac Nhan Tam','Dale Carnegie' ,2,150000,50),
(3,'Harry Potter 1','J.K. Rowling' ,3,250000,5),
(4,'IELTS Reading','Cambridge' ,4,180000,0),
(5,'Dai Viet Su Ky','Le Van Huu' ,5,300000,20);


insert into Loan_Records(loan_id,reader_id,book_id,borrow_date,due_date,return_date)
values
(101,1,1,11/15/2023,11/22/2023, 11/20/2023),
(102,2,2,12/1/2023,12/8/2023, 12/5/2023),
(103,1,3,1/10/2024,1/17/2024, null),
(104,3,4,5/20/2023,5/27/2023, null),
(105,4,1,1/18/2024,1/25/2024, null);


-- phan 1

update Loan_Records l join books b on l.book_id = b.book_id
set l.due_date = l.due_date + 7
where l.return_date = null and b.category = 3;


delete loan_id, reader_id, book_id, borrow_date, due_date, return_date
from Loan_Records
where return_date < 10/1/2023;



-- phan 2

-- cau 1


select book_id, title, price
from books
where category_id = 1 and price > '200000';


-- cau 2


select reader_id,full_name,email 
from readers
where email like '%@gmail.com' and year(created_at) = 2022;


-- cau 3

select book_id,title 
from books
order by price desc
limit 5
offset 2;





-- phan 3


-- cau 1

select l.loan_id, r.full_name,b.title,l.borrow_date,l.due_date
from Loan_Records l join Books b on l.book_id = b.book_id
					join readers r on l.reader_id = r.reader_id
where return_date = null;



-- cau 2


select sum(b.stock_quantity) as 'sum_stock'
from categories c join books b on c.category_id = b.category_id
group by b.category_id
having sum_stock > 10;



-- cau 3 chua xong


select r.full_name
from Loan_Records l join Books b on l.book_id = b.book_id
					join readers r on l.reader_id= r.reader_id
					join Membership_Details m on l.reader_id = m.reader_id
where m.rank = 'VIP' ;


-- phan 4


-- cau 1

create index idx_loan_dates
on Loan_Records (borrow_date ,return_date );



-- cau 2

create view vw_overdue_loans as
select l.loan_id, r.full_name,b.title,l.borrow_date,l.due_date
from Loan_Records l join Books b on l.book_id = b.book_id
					join readers r on l.reader_id = r.reader_id
where due_date < now() and return_date = null;





-- phan 5




delimiter //

-- cau 1

create trigger trg_after_loan_insert
before insert
on Loan_Records for each row
begin
update books b
set b.stock_quantity = b.stock_quantity - 1
where new.book_id = b.book.id;
end //

-- cau 2


create trigger trg_prevent_delete_active_reader
before delete 
on Readers for each row
begin
if old.reader_id in (select reader_id from Loan_Records ) then
signal sqlstate '45000'
set message_text = 'khong the xoa vi van dang muon sach';
end if;
end //
delimiter ;




-- phan 6



-- bai 1



DELIMITER //
Create procedure sp_check_availability(
	p_book_id int,
    out p_message enum('Hết hàng','Sắp hết','Còn hàng')
)
BEGIN
	select stock_quantity quantity
    from Books
    where book_id = p_book_id;
    if quantity > 5 then
    set p_message = 'Còn hàng';
    elseif quantity between 1 and 5 then
    set p_message = 'Sắp hết';
    elseif quantity = 0 then
    set p_message = 'Hết hàng';
    end if;
END //
DELIMITER ;

-- bai 2

DELIMITER //
Create procedure sp_return_book_transaction (
	p_loan_id int
)
BEGIN
	START TRANSACTION;
    if return_date <> null then
    signal sqlstate '45000'
	set message_text = 'da tra sach';
    Rollback ;
    end if;
    
    update Loan_Records
    set return_date = now()
    where loan_id = p_loan_id;
    
    update Books 
    set stock_quantity = stock_quantity +1
    where book_id = new.book_id;
END //
DELIMITER ;

