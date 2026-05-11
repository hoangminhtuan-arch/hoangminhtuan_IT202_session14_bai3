
create database bai3_ss14;
use bai3_ss14;

create table patients (
    patient_id int primary key auto_increment,
    full_name varchar(100) not null,
    total_debt decimal(18,2) not null default 0
);

create table medicines (
    medicine_id int primary key auto_increment,
    medicine_name varchar(100) not null,
    price decimal(18,2) not null,
    stock_quantity int not null
);

insert into patients(full_name, total_debt)
values
('nguyen van a', 0),
('tran thi b', 50000);

insert into medicines(medicine_name, price, stock_quantity)
values
('paracetamol', 10000, 50),
('amoxicillin', 20000, 5);

delimiter //
create procedure dispensemedicine(
    in p_patient_id int,
    in p_medicine_id int,
    in p_quantity int,
    out p_message varchar(255)
)
begin

    declare v_stock int;
    declare v_price decimal(18,2);

    -- có lỗi thì rolback lại
    declare exit handler for sqlexception
    begin
        rollback;
        set p_message = 'loi he thong khi cap phat thuoc';
    end;
    
    start transaction;
    
    select stock_quantity, price
    into v_stock, v_price
    from medicines
    where medicine_id = p_medicine_id;
    
    if p_quantity > v_stock then
    
        rollback;
        set p_message = 'loi: so luong ton kho khong du';

    else

        update medicines set stock_quantity = stock_quantity - p_quantity where medicine_id = p_medicine_id;

        update patients set total_debt = total_debt + (p_quantity * v_price) where patient_id = p_patient_id;

        commit;
        set p_message = 'da cap phat thanh cong';
    end if;

end //
delimiter ;

call dispensemedicine(1,1,4,@msg);
select @msg;

call dispensemedicine(1,3,10,@msg);
select @msg;

