--1
create user bank
identified by bank123
default tablespace users
temporary tablespace temp
quota 200m on users;

select * from all_users;

grant create session to bank;
grant create table to bank;
grant create view to bank;
grant create sequence to bank;
grant create procedure to bank;
grant create trigger to bank;
grant create synonym to bank;


--2
create table branches  (
    branch_code number primary key,
    branch_name varchar2(100) not null,
    city varchar2(100) not null,
    opened_date date default sysdate,
    status varchar2(6) check (lower(status) in ('active','closed')),
    director varchar2(100)
    );

--3
create table customers (
    cif number primary key,
    full_name varchar2(100) not null,
    customer_type varchar2(1) check (lower(customer_type) in ('i','c')), 
    pin varchar2(7),
    voen varchar2(20) unique,
    phone varchar2(20),
    email varchar2(100)unique,
    birth_date date,
    created_at date default sysdate,
    status varchar2(8) check(lower(status)in ('active', 'closed','blocked'))
    );
    
--4
create table accounts(
    account_no number primary key,
    cif number,
    branch_code number,
    currency varchar2(3) check(lower(currency) in ('azn','usd','eur')),
    balance number default 0 check(balance >= 0),
    opened_date date default sysdate,
    status varchar2(8) check(lower(status)in ('active', 'closed','blocked')),
    
    constraint accounts_cif foreign key(cif) references customers(cif),
    constraint accounts_branch_code foreign key(branch_code) references branches(branch_code)
    );


--5
create table transactions(
    txn_id number  primary key,
    account_no number,
    txn_type varchar2(6) check(lower(txn_type) in ('debit','credit')),
    amount number check(amount > 0),
    currency varchar2(3) check(lower(currency) in ('azn','usd','eur')),
    txn_date date default sysdate,
    description varchar2(200),
    
    constraint account_no_transactions foreign key(account_no) references  accounts(account_no)    
    );

--6
create table loans(
    loan_id number  primary key,
    cif number,
    account_no number,
    loan_amount number check(loan_amount > 0),
    interest_rate number check(interest_rate > 0),
    principal_debt number,
    interest_debt number ,
    penalty_debt number,
    start_date date,
    end_date date,
    status varchar2(10) check(lower(status) in ('active','closed','overdue')),
    
    constraint cif_loans foreign key(cif) references customers(cif),
    constraint account_no_loans foreign key(account_no) references  accounts(account_no),
    constraint check_dates_loans check (end_date>start_date)
    
    );

--7
create table cards (
   card_no number primary key ,
   account_no number not null,
   card_type varchar2(6) check (lower(card_type) in ('debit','credit')),
   expire_date date not null,
   status varchar2(10) check(lower(status) in ('active','blocked','expired')),
   
   constraint account_no_cards foreign key(account_no) references  accounts(account_no)

   );
   
   
--8
create sequence seq_txn_id 
start with 1
increment by 1
nocache;


create sequence seq_loan_id
start with 1
increment by 1
nocache;

--9
create or replace trigger trg_transactions_bi
before insert on transactions
for each row
begin
    if :new.txn_id is null then
        :new.txn_id := seq_txn_id.nextval;
    end if;
end;
/

create or replace trigger trg_loans_bi
before insert on loans
for each row
begin
    if :new.loan_id is null then
        :new.loan_id := seq_loan_id.nextval;
    end if;
end;
/

--10
create index idx_accounts_cif on accounts(cif);
create index idx_accounts_branch_code on accounts(branch_code);
create index idx_transactions_account_no on transactions(account_no);
create index idx_transactions_txn_date on transactions(txn_date);
create index idx_loans_cif on loans(cif);
create index idx_loans_account_no on loans(account_no);
create index idx_cards_account_no on cards(account_no);



--11
insert all
    into branches values (101, 'nizami filialı', 'baku', date '2018-03-15', 'active', 'elvin aliyev')
    into branches values (102, '28 may filialı', 'baku', date '2017-06-20', 'active', 'rauf hasanov')
    into branches values (103, 'gənclik filialı', 'baku', date '2019-01-10', 'active', 'kamran mammadov')
    into branches values (104, 'yasamal filialı', 'baku', date '2016-09-05', 'active', 'orxan karimov')
    into branches values (105, 'nərimanov filialı', 'baku', date '2020-02-18', 'active', 'tural ibrahimov')
    into branches values (106, 'sumqayıt filialı', 'sumqayıt', date '2015-11-12', 'active', 'murad səfərov')
    into branches values (107, 'gəncə filialı', 'gəncə', date '2014-07-25', 'active', 'nihad hüseynov')
    into branches values (108, 'şəki filialı', 'şəki', date '2026-04-08', 'active', 'fərid abbasov')
    into branches values (109, 'mingəçevir filialı', 'mingəçevir', date '2018-12-01', 'active', 'emin rustamov')
    into branches values (110, 'xırdalan filialı', 'xırdalan', date '2025-05-16', 'closed', 'samir ismayılov')
select 1 from dual;






select * from branches;



insert all
into customers (cif,full_name,customer_type,pin,voen,phone,email,birth_date,created_at,status) 
values (1000,'əli məmmədov','i','aa12345','1000001000','+994501111111','ali.mammadov@gmail.com',date '1995-02-14',sysdate,'active')
into customers values (1001,'caspian technology llc','c',null,'1000001001','+994501234001','info@caspiantech.az',null,sysdate,'active')
into customers values (1002,'leyla həsənli','i','bb23456','1000001002','+994502222222','leyla.hasanli@gmail.com',date '1998-07-21',sysdate,'active')
into customers values (1003,'murad əliyev','i','cc34567','1000001003','+994503333333','murad.aliyev@gmail.com',date '1992-11-10',sysdate,'active')
into customers values (1004,'azerbaijan logistics llc','c',null,'1000001004','+994501234002','info@azlogistics.az',null,sysdate,'active')
into customers values (1005,'aysel kərimova','i','dd45678','1000001005','+994504444444','aysel.karimova@gmail.com',date '1997-03-18',sysdate,'active')
into customers values (1006,'tural həsənov','i','ee56789','1000001006','+994505555555','tural.hasanov@gmail.com',date '1990-06-25',sysdate,'active')
into customers values (1007,'niqər məmmədli','i','ff67890','1000001007','+994506666666','nigar.mammadli@gmail.com',date '1999-01-30',sysdate,'active')
into customers values (1008,'baku construction cjsc','c',null,'1000001008','+994501234003','info@bakuconstruction.az',null,sysdate,'active')
into customers values (1009,'kamran hüseynov','i','gg78901','1000001009','+994507777777','kamran.huseynov@gmail.com',date '1993-09-12',sysdate,'active')
into customers values (1010,'səbinə rustamova','i','hh89012','1000001010','+994508888888','sabina.rustamova@gmail.com',date '1996-12-05',sysdate,'active')
into customers values (1011,'orxan səfərov','i','ii90123','1000001011','+994509999999','orkhan.safarov@gmail.com',date '1989-04-17',sysdate,'active')
into customers values (1012,'caspian foods llc','c',null,'1000001012','+994501234004','info@caspianfoods.az',null,sysdate,'active')
into customers values (1013,'günel abbasova','i','jj01234','1000001013','+994510101010','gunel.abbasova@gmail.com',date '2000-08-23',sysdate,'active')
into customers values (1014,'emin ibrahimov','i','kk12345','1000001014','+994511111112','emin.ibrahimov@gmail.com',date '1994-05-11',sysdate,'active')
into customers values (1015,'zəhra ismayılova','i','ll23456','1000001015','+994512222223','zahra.ismayilova@gmail.com',date '1998-10-19',sysdate,'active')
into customers values (1016,'silk road trading llc','c',null,'1000001016','+994501234005','info@silkroad.az',null,sysdate,'active')
into customers values (1017,'rəşad əhmədov','i','mm34567','1000001017','+994513333334','rashad.ahmadov@gmail.com',date '1991-02-08',sysdate,'active')
into customers values (1018,'nərmin quliyeva','i','nn45678','1000001018','+994514444445','narmin.quliyeva@gmail.com',date '1997-06-14',sysdate,'active')
into customers values (1019,'fərid mehdiyev','i','oo56789','1000001019','+994515555556','farid.mehdiyev@gmail.com',date '1990-12-20',sysdate,'active')
into customers values (1020,'əminə süleymanova','i','pp67890','1000001020','+994516666667','amina.suleymanova@gmail.com',date '1999-04-02',sysdate,'active')
into customers values (1021,'nurlan valiyev','i','qq78901','1000001021','+994517777778','nurlan.valiyev@gmail.com',date '1993-07-09',sysdate,'active')
into customers values (1022,'sevinç rəhimova','i','rr89012','1000001022','+994518888889','sevinc.rahimova@gmail.com',date '1995-11-28',sysdate,'active')
into customers values (1023,'adil mustafayev','i','ss90123','1000001023','+994519999990','adil.mustafayev@gmail.com',date '1988-03-16',sysdate,'blocked')
into customers values (1024,'laman əsədova','i','tt01234','1000001024','+994520101011','laman.asadova@gmail.com',date '2001-09-07',sysdate,'active')
into customers values (1025,'rasim quliyev','i','uu12345','1000001025','+994521111111','rasim.quliyev@gmail.com',date '1992-05-17',sysdate,'active')
into customers values (1026,'nigar abdullayeva','i','vv23456','1000001026','+994522222222','nigar.abdullayeva@gmail.com',date '1996-08-11',sysdate,'active')
into customers values (1027,'elvin orucov','i','ww34567','1000001027','+994523333333','elvin.orucov@gmail.com',date '1994-01-25',sysdate,'active')
into customers values (1028,'samir ismayılov','i','xx45678','1000001028','+994524444444','samir.ismayilov@gmail.com',date '1990-10-03',sysdate,'active')
into customers values (1029,'aysun babayeva','i','yy56789','1000001029','+994525555555','aysun.babayeva@gmail.com',date '1998-03-22',sysdate,'active')
into customers values (1030,'turan electronics llc','c',null,'1000001030','+994501234006','info@turanelectronics.az',null,sysdate,'active')
into customers values (1031,'kamal rüstəmov','i','zz67890','1000001031','+994527777777','kamal.rustamov@gmail.com',date '1993-12-15',sysdate,'active')
into customers values (1032,'nərmin əliyeva','i','ab78901','1000001032','+994528888888','narmin.aliyeva@gmail.com',date '1997-04-19',sysdate,'active')
into customers values (1033,'vüsal hacıyev','i','bc89012','1000001033','+994529999999','vusալ.haciyev@gmail.com',date '1991-09-27',sysdate,'active')
into customers values (1034,'sevil mammadova','i','cd90123','1000001034','+994530101010','sevil.mammadova@gmail.com',date '1995-06-08',sysdate,'active')
into customers values (1035,'orxan abdullayev','i','de01234','1000001035','+994531111111','orxan.abdullayev@gmail.com',date '1989-11-14',sysdate,'active')
into customers values (1036,'emin həsənov','i','ef12345','1000001036','+994532222222','emin.hasanov@gmail.com',date '1994-02-28',sysdate,'active')
into customers values (1037,'leyla məmmədova','i','fg23456','1000001037','+994533333333','leyla.mammadova@gmail.com',date '1999-07-06',sysdate,'active')
into customers values (1038,'tural əhmədov','i','gh34567','1000001038','+994534444444','tural.ahmadov@gmail.com',date '1992-12-09',sysdate,'active')
into customers values (1039,'günay ismayılova','i','hi45678','1000001039','+994535555555','gunay.ismayilova@gmail.com',date '2000-01-18',sysdate,'active')
select 1 from dual;

select * from customers;

insert all
into accounts (account_no,cif,branch_code,currency,balance,opened_date,status)
values (100001,1000,101,'azn',3250,date '2023-02-15','active')
into accounts values (100002,1001,102,'usd',1850,date '2022-06-20','active')
into accounts values (100003,1002,103,'eur',4200,date '2024-01-12','active')
into accounts values (100004,1003,104,'azn',0,sysdate,'active')
into accounts values (100005,1004,105,'usd',12300,date '2020-11-18','blocked')
into accounts values (100006,1005,106,'azn',950,date '2024-03-22','active')
into accounts values (100007,1006,107,'eur',3150,date '2026-08-14','active')
into accounts values (100008,1007,108,'azn',6420,date '2023-05-09','active')
into accounts values (100009,1008,109,'usd',8750,date '2021-12-03','active')
into accounts values (100010,1009,110,'eur',2150,date '2024-02-17','active')
into accounts values (100011,1010,101,'azn',5320,date '2022-04-11','active')
into accounts values (100012,1011,102,'usd',2980,date '2023-07-25','active')
into accounts values (100013,1012,103,'eur',7650,date '2020-09-16','active')
into accounts values (100014,1013,104,'azn',11400,date '2021-05-28','active')
into accounts values (100015,1014,105,'usd',3650,date '2024-04-08','active')
into accounts values (100016,1015,106,'azn',2180,date '2023-10-19','active')
into accounts values (100017,1016,107,'eur',9250,date '2022-02-14','active')
into accounts values (100018,1017,108,'azn',4780,date '2021-08-30','active')
into accounts values (100019,1018,109,'usd',6820,date '2023-01-21','active')
into accounts values (100020,1019,110,'eur',1540,date '2024-05-13','blocked')
into accounts values (100021,1020,101,'azn',8360,date '2022-11-07','active')
into accounts values (100022,1021,102,'usd',4150,date '2023-03-18','active')
into accounts values (100023,1022,103,'eur',5900,date '2021-10-25','active')
into accounts values (100024,1023,104,'azn',0,sysdate,'active')
into accounts values (100025,1024,105,'usd',7300,date '2022-07-12','active')
into accounts values (100026,1025,106,'eur',3480,date '2023-09-04','active')
into accounts values (100027,1026,107,'azn',9150,date '2020-12-17','active')
into accounts values (100028,1027,108,'usd',5260,date '2021-06-09','active')
into accounts values (100029,1028,109,'eur',8120,date '2023-11-23','active')
into accounts values (100030,1029,110,'azn',4630,date '2022-05-16','active')
into accounts values (100031,1030,101,'usd',15800,date '2021-03-11','active')
into accounts values (100032,1031,102,'azn',6740,date '2024-02-05','active')
into accounts values (100033,1032,103,'eur',2890,date '2023-06-27','active')
into accounts values (100034,1033,104,'azn',10250,date '2020-08-19','active')
into accounts values (100035,1034,105,'usd',3750,date '2022-10-31','active')
into accounts values (100036,1035,106,'eur',6150,date '2021-01-14','active')
into accounts values (100037,1036,107,'azn',4280,date '2023-04-22','active')
into accounts values (100038,1037,108,'usd',8900,date '2024-03-06','active')
into accounts values (100039,1038,109,'eur',3350,date '2022-09-15','active')
into accounts values (100040,1039,110,'azn',7450,date '2021-11-28','active')
into accounts values (100041,1000,102,'usd',2100,date '2024-01-08','active')
into accounts values (100042,1002,104,'azn',5600,date '2023-02-26','blocked')
into accounts values (100043,1004,106,'eur',4800,date '2022-06-14','active')
into accounts values (100044,1006,108,'usd',7250,date '2021-09-29','active')
into accounts values (100045,1008,110,'azn',3450,date '2024-04-17','active')
into accounts values (100046,1010,101,'eur',9100,date '2026-08-05','active')
into accounts values (100047,1012,103,'usd',6350,date '2022-12-19','active')
into accounts values (100048,1014,105,'azn',2850,date '2021-04-07','active')
into accounts values (100049,1016,107,'usd',11700,date '2023-10-12','active')
into accounts values (100050,1018,109,'eur',3950,date '2024-02-28','active')
into accounts values (100051,1020,102,'azn',6200,date '2022-03-15','active')
into accounts values (100052,1022,104,'usd',4550,date '2023-05-21','active')
into accounts values (100053,1024,106,'eur',7800,date '2021-07-18','active')
into accounts values (100054,1026,108,'azn',3400,date '2024-01-25','active')
into accounts values (100055,1028,110,'usd',9650,date '2022-11-11','active')
into accounts values (100056,1030,101,'eur',5400,date '2023-09-28','active')
into accounts values (100057,1032,103,'azn',8250,date '2020-10-06','active')
into accounts values (100058,1034,105,'usd',3120,date '2021-12-22','active')
into accounts values (100059,1036,107,'eur',6950,date '2023-03-09','active')
into accounts values (100060,1038,109,'azn',4380,date '2024-05-02','active')
into accounts values (100061,1001,103,'eur',2500,date '2022-08-08','active')
into accounts values (100062,1003,105,'usd',6800,date '2023-01-17','active')
into accounts values (100063,1005,107,'azn',3950,date '2021-06-24','active')
into accounts values (100064,1007,109,'eur',8200,date '2024-03-14','active')
into accounts values (100065,1009,101,'usd',4750,date '2022-10-09','active')
into accounts values (100066,1011,104,'azn',7350,date '2026-07-03','active')
into accounts values (100067,1013,106,'eur',0,sysdate,'active')
into accounts values (100068,1015,108,'usd',9250,date '2024-04-23','active')
into accounts values (100069,1017,110,'azn',2850,date '2022-12-05','closed')
into accounts values (100070,1019,102,'eur',1650,date '2026-06-11','blocked')
select 1 from dual;

select * from accounts;

insert all
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100001,'debit',125.50,'azn',date '2025-01-08','market alış-verişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100002,'credit',2500,'usd',date '2025-01-19','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100003,'debit',450.75,'eur',date '2025-02-03','onlayn alış-veriş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100004,'credit',1800,'azn',date '2025-02-21','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100005,'debit',320.40,'usd',date '2025-03-07','kartla ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100006,'credit',950,'azn',date '2025-03-18','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100007,'debit',125.80,'eur',date '2025-04-02','restoran ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100008,'credit',3200,'azn',date '2025-04-16','hesaba köçürmə')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100009,'debit',780.25,'usd',date '2025-05-04','onlayn alış-veriş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100010,'credit',1500,'eur',date '2025-05-22','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100011,'debit',95.50,'azn',date '2025-06-09','kommunal ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100012,'credit',2100,'usd',date '2025-06-27','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100013,'debit',640.30,'eur',date '2025-07-11','kartla ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100014,'credit',3500,'azn',date '2025-07-29','bank köçürməsi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100015,'debit',220.75,'usd',date '2025-08-14','yanacaq ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100016,'credit',1200,'azn',date '2025-09-03','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100017,'debit',310.50,'eur',date '2025-09-25','alış-veriş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100018,'credit',2800,'usd',date '2025-10-12','hesaba köçürmə')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100019,'debit',145.20,'azn',date '2025-10-30','restoran ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100020,'credit',1700,'eur',date '2025-11-17','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100021,'debit',560.80,'azn',date '2025-12-05','kartla ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100022,'credit',2300,'usd',date '2025-12-23','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100023,'debit',125.40,'eur',date '2026-01-09','onlayn alış-veriş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100024,'credit',4100,'azn',date '2026-01-27','biznes ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100025,'debit',350.60,'usd',date '2026-02-13','kartla ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100026,'credit',900,'eur',date '2026-02-28','hesaba köçürmə')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100027,'debit',85.75,'azn',date '2026-03-08','kommunal ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100028,'credit',2750,'usd',date '2026-03-24','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100029,'debit',490.30,'eur',date '2026-04-11','alış-veriş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100030,'credit',1600,'azn',date '2026-04-29','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100031,'debit',720.50,'usd',date '2026-05-16','onlayn ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100032,'credit',3300,'azn',date '2026-05-31','biznes gəliri')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100033,'debit',210.90,'eur',date '2026-06-14','restoran ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100034,'credit',1950,'usd',date '2026-06-29','hesaba köçürmə')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100035,'debit',670.25,'azn',date '2026-07-08','kartla ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100036,'credit',1400,'eur',date '2026-07-23','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100037,'debit',320.40,'usd',date '2025-02-05','yanacaq ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100038,'credit',2900,'azn',date '2025-03-15','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100039,'debit',115.75,'eur',date '2025-04-29','onlayn alış-veriş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100040,'credit',3700,'azn',date '2025-05-20','biznes ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100041,'debit',430.20,'usd',date '2025-06-18','alış-veriş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100042,'credit',1100,'eur',date '2025-07-06','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100043,'debit',275.60,'azn',date '2025-08-17','kommunal ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100044,'credit',2600,'usd',date '2025-09-28','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100045,'debit',540.90,'eur',date '2025-10-19','kartla ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100046,'credit',1850,'azn',date '2025-11-07','hesaba köçürmə')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100047,'debit',155.25,'usd',date '2025-12-26','restoran ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100048,'credit',3200,'eur',date '2026-01-14','biznes gəliri')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100049,'debit',680.40,'azn',date '2026-02-06','onlayn alış-veriş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100050,'credit',1250,'usd',date '2026-03-19','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100051,'debit',95.80,'eur',date '2026-04-08','kommunal ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100052,'credit',2450,'azn',date '2026-05-21','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100053,'debit',390.50,'usd',date '2026-06-17','kartla ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100054,'credit',1750,'eur',date '2026-07-02','hesaba köçürmə')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100055,'debit',820.75,'azn',date '2026-08-05','alış-veriş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100056,'credit',3100,'usd',date '2025-03-09','biznes ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100057,'debit',240.30,'eur',date '2025-05-27','restoran ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100058,'credit',1350,'azn',date '2025-08-12','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100059,'debit',510.60,'usd',date '2025-10-05','onlayn ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100060,'credit',2200,'eur',date '2025-12-18','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100061,'debit',145.90,'azn',date '2026-02-22','yanacaq ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100062,'credit',3600,'usd',date '2026-04-11','hesaba köçürmə')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100063,'debit',275.40,'eur',date '2026-06-03','kartla ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100064,'credit',1900,'azn',date '2026-07-19','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100065,'debit',625.80,'usd',date '2026-08-09','alış-veriş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100066,'credit',2800,'eur',date '2025-04-17','biznes gəliri')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100067,'debit',180.50,'azn',date '2025-07-25','kommunal ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100068,'credit',1550,'usd',date '2025-10-28','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100069,'debit',410.25,'eur',date '2026-01-23','onlayn alış-veriş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100070,'credit',4200,'azn',date '2026-05-14','biznes ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100001,'debit',225.60,'azn',date '2025-06-08','kartla ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100002,'credit',1800,'usd',date '2025-09-21','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100003,'debit',390.75,'eur',date '2026-02-14','alış-veriş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100004,'credit',2750,'azn',date '2026-06-27','hesaba köçürmə')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100005,'debit',145.30,'usd',date '2026-08-02','restoran ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100006,'credit',1150,'azn',date '2025-01-31','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100007,'debit',520.80,'eur',date '2025-04-05','onlayn ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100008,'credit',3400,'azn',date '2025-08-14','biznes gəliri')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100009,'debit',275.45,'usd',date '2025-11-19','kartla ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100010,'credit',1650,'eur',date '2026-01-12','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100011,'debit',105.90,'azn',date '2026-03-28','kommunal ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100012,'credit',2250,'usd',date '2026-05-06','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100013,'debit',680.35,'eur',date '2026-07-16','alış-veriş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100014,'credit',3900,'azn',date '2026-08-13','biznes ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100015,'debit',315.70,'usd',sysdate,'yanacaq ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100016,'credit',1300,'azn',date '2025-02-26','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100017,'debit',240.50,'eur',date '2025-05-11','restoran ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100018,'credit',2900,'usd',date '2025-08-30','hesaba köçürmə')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100019,'debit',175.25,'azn',date '2025-11-03','kartla ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100020,'credit',1850,'eur',date '2026-02-08','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100021,'debit',460.80,'azn',date '2026-04-23','onlayn alış-veriş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100022,'credit',2400,'usd',date '2026-07-10','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100023,'debit',135.40,'eur',date '2026-08-09','kommunal ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100024,'credit',4300,'azn',date '2025-03-22','biznes gəliri')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100025,'debit',375.60,'usd',date '2025-06-15','kartla ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100026,'credit',950,'eur',date '2025-09-08','hesaba köçürmə')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100027,'debit',110.75,'azn',date '2025-12-02','kommunal ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100028,'credit',2850,'usd',date '2026-03-17','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100029,'debit',510.30,'eur',date '2026-05-28','alış-veriş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100030,'credit',1750,'azn',date '2026-07-31','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100031,'debit',690.50,'usd',date '2025-04-12','onlayn ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100032,'credit',3450,'azn',date '2025-10-16','biznes ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100033,'debit',225.90,'eur',date '2026-01-29','restoran ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100034,'credit',2050,'usd',date '2026-06-18','hesaba köçürmə')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100035,'debit',715.25,'azn',sysdate,'kartla ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100036,'credit',1450,'eur',date '2025-07-21','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100037,'debit',340.40,'usd',date '2025-11-12','yanacaq ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100038,'credit',3100,'azn',date '2026-02-25','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100039,'debit',125.75,'eur',date '2026-05-09','onlayn alış-veriş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100040,'credit',3800,'azn',date '2026-07-22','biznes gəliri')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100041,'debit',445.20,'usd',date '2025-02-17','alış-veriş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100042,'credit',1200,'eur',date '2025-06-29','nağd mədaxil')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100043,'debit',290.60,'azn',date '2025-10-09','kommunal ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100044,'credit',2700,'usd',date '2026-01-18','maaş ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100045,'debit',575.90,'eur',date '2026-04-07','kartla ödəniş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100046,'credit',1950,'azn',date '2026-07-14','hesaba köçürmə')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100047,'debit',165.25,'usd',date '2025-09-25','restoran ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100048,'credit',3300,'eur',date '2026-03-05','biznes ödənişi')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100049,'debit',705.40,'azn',date '2026-06-21','onlayn alış-veriş')
into transactions (account_no,txn_type,amount,currency,txn_date,description)
values (100050,'credit',1350,'usd',sysdate,'nağd mədaxil')
select 1 from dual;


select * from transactions;

insert all
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status)
values(1000,100001,15000,12.5,12000,850,0,date '2025-01-15',date '2028-01-15','active')
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status)
values(1001,100002,25000,14.2,21000,1200,0,date '2025-02-10',date '2029-02-10','active')
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status) 
values(1002,100003,8000,11.8,5000,450,0,date '2025-03-05',date '2027-03-05','active')
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status) 
values(1003,100004,30000,15.5,27000,1800,250,date '2025-04-20',date '2030-04-20','overdue')
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status) 
values(1004,100005,12000,13.0,9000,700,0,date '2025-05-12',date '2028-05-12','active')
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status) 
values(1005,100006,18000,12.9,15000,900,100,date '2025-06-08',date '2029-06-08','overdue')
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status) 
values(1006,100007,10000,10.5,6000,300,0,date '2025-07-18',date '2027-07-18','active')
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status) 
values(1007,100008,40000,16.0,35000,2500,500,date '2025-08-25',date '2030-08-25','overdue')
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status)
values(1008,100009,7500,11.2,4000,250,0,date '2025-09-14',date '2027-09-14','active')
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status) 
values(1009,100010,22000,13.7,18000,1100,0,date '2025-10-06',date '2029-10-06','active')
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status) 
values(1010,100011,35000,15.0,30000,2200,350,date '2025-11-22',date '2030-11-22','overdue')
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status) 
values(1011,100012,9000,10.9,5000,350,0,date '2026-01-10',date '2028-01-10','active')
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status) 
values(1012,100013,28000,14.5,24000,1500,200,date '2026-02-15',date '2030-02-15','overdue')
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status) 
values(1013,100014,16000,12.0,11000,650,0,date '2026-03-20',date '2029-03-20','active')
into loans(cif,account_no,loan_amount,interest_rate,principal_debt,interest_debt,penalty_debt,start_date,end_date,status) 
values(1014,100015,20000,13.5,16000,950,0,date '2026-04-18',date '2029-04-18','closed')
select 1 from dual;

select * from loans;


insert all
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100001,100001,'debit',date '2028-05-31','active')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100002,100002,'credit',date '2027-11-30','active')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100003,100003,'debit',date '2029-02-28','blocked')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100004,100004,'credit',date '2028-08-31','active')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100005,100005,'debit',date '2027-06-30','active')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100006,100006,'credit',date '2028-12-31','blocked')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100007,100007,'debit',date '2029-04-30','active')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100008,100008,'credit',date '2027-09-30','active')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100009,100009,'debit',date '2028-03-31','blocked')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100010,100010,'credit',date '2029-01-31','active')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100011,100011,'debit',date '2026-12-31','expired')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100012,100012,'credit',date '2028-06-30','active')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100013,100013,'debit',date '2027-10-31','blocked')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100014,100014,'credit',date '2029-03-31','active')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100015,100015,'debit',date '2028-01-31','active')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100016,100016,'credit',date '2027-05-31','blocked')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100017,100017,'debit',date '2026-08-31','expired')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100018,100018,'credit',date '2029-06-30','active')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100019,100019,'debit',date '2028-10-31','blocked')
into cards(card_no,account_no,card_type,expire_date,status)
values(416500100020,100020,'credit',date '2029-08-31','active')
select 1 from dual;


select * from cards;


--12

select * from customers where lower(status) = 'active';
select * from branches where lower(status)= 'closed';
select * from accounts where balance >1000;
select  full_name,currency from customers c join accounts a on c.cif = a.cif where lower(a.currency) = 'usd';
select * from transactions where txn_date between sysdate-7 and sysdate;
select * from loans where lower(status) ='overdue';
select * from cards where lower(status) ='blocked';
select * from customers where email is null;
select * from accounts where balance =0;
select *from accounts where opened_date >= trunc(sysdate, 'MM');

--13
--1
select full_name,
       a.*
from customers c left join accounts a
on a.cif=c.cif;

--2
select a.account_no,
       a.branch_code,
       b.branch_name,
       b.city
from accounts a left join branches b
on a.branch_code=b.branch_code;


--3
select c.cif,
       c.full_name,
       l.loan_id,
       l.loan_amount,
       l.status
from customers c left join loans l
on c.cif=l.cif;

--4
select a.account_no,
       t.txn_id,
       t.txn_type,
       t.amount,
       t.txn_date
from accounts a left join transactions t
on a.account_no=t.account_no;

--5
select crd.card_no,
       crd.card_type,
       cus.full_name
from cards crd left join accounts a
on crd.account_no=a.account_no
left join customers cus
on a.cif=cus.cif;

--6
select b.branch_name,
      count(*)
from branches b
join accounts a
on b.branch_code=a.branch_code
join customers c
on a.cif=c.cif
group by b.branch_name;

--7
select b.branch_name,
       count(*) say
from branches b
join accounts a
on b.branch_code=a.branch_code
group by b.branch_name;

--8
select c.full_name,
       sum(a.balance) umumi_balans
from customers c
join accounts a
on c.cif=a.cif
group by c.full_name;

--9
select c.cif,
       c.full_name,
       l.loan_amount
from customers c join loans l
on c.cif=l.cif;

--10
select distinct c.cif,c.full_name
from customers c
join accounts a on c.cif = a.cif
join cards ca on a.account_no = ca.account_no
where not exists (
    select 1
    from loans l
    where l.cif = c.cif
);



--14
--1
select currency,
       sum(balance) toplam_balans
from accounts 
group by currency;

--2
select branch_name,
       sum(balance) toplam_balans
from branches b
join accounts a
on b.branch_code=a.branch_code
group by branch_name;

--3
select customer_type,
       count (*) musteri_sayi
from customers 
group by customer_type;
       
--4
select account_no,
       count(txn_id) transaction_sayi
from  transactions 
group by account_no;

--5
select account_no,
      sum(case
            when txn_type='debit' then amount
            else 0
            end) debit_cem,
      sum(case
            when txn_type='credit' then amount
            else 0
            end) credit_cem
from transactions 
group by account_no;

--6
select account_no,
       count(txn_id) transaction_sayi
from  transactions 
group by account_no
having count(txn_id)>3;

--7
select cif,
       sum(balance) toplam_balans
from accounts 
group by cif
having  sum(balance)>5000;

--8
select status,
       count(account_no) account_sayi
from accounts 
group by status;

--9
select status,
      sum(loan_amount)   cem_kredit
from loans 
group by status;

--10
select distinct(to_char(txn_date,'mm')) ay,
      count(txn_id) transaction_sayi,
      sum(amount) transaction_meblegi
from transactions
group by to_char(txn_date,'mm')
order by ay;



--15
--1
select * from(

select t.*,
row_number() over (partition  by account_no order by  txn_date desc) rn
from transactions t

)
where rn=1;

--2
select * from (

select a.*,
 row_number() over(partition by branch_code order by balance desc) rn
 from accounts a

)
where rn <=3;

--3
select account_no,
       currency,
       balance,
rank() over(partition by currency order by balance desc) balans_rank
from accounts;


--4
select cif,
       account_no,
        balance,
       row_number() over(partition by cif order by balance desc)
from accounts;

--5
select account_no,
       amount,
        sum(amount) over(partition by account_no order by txn_date
        rows between unbounded preceding and current row) runnung_total
from transactions;
       
--6

select ay,
       lag(cem_mebleg) over(order by ay) evvelki_ay,
       cem_mebleg cari_ay_cem,
       cem_mebleg-lag(cem_mebleg) over(order by ay) ferq
from (

select to_char(txn_date,'yyyy-mm') ay,
       sum(amount) cem_mebleg
from transactions 
group by to_char(txn_date,'yyyy-mm')
order by ay

);

--7
select * from (

select cif,
       account_no,
       balance,
       currency,
       row_number() over(partition by cif order by balance desc)rn
from accounts

) where rn=1;
       
--8
select   loan_id,
         cif,
         interest_rate,
         dense_rank() over(order by interest_rate desc) 
from loans;

--9
select cif,
       branch_code,
       cem_balans,
       rank() over(partition by branch_code order by cem_balans desc)
from(      
select cif,
        branch_code,
        sum(balance) cem_balans
from accounts
group by cif,branch_code

);

--10
select txn_date son_transacsiya,
        trunc(sysdate - txn_date ) son_transactiondan_nece_gun_kecib
        
from(

select txn_date,
       row_number() over(order by txn_date desc) rn
from transactions

) where rn=1;


--16
--1
select c.*
from customers c 
where not exists (
select 1
from accounts a
where a.cif=c.cif);
 

--2
select a.*
from accounts a
where not exists (
select 1
from transactions t
where t.account_no=a.account_no
);

--3
select c.*
from customers c
where  exists(
select 1
from loans l
where c.cif=l.cif);

--4
select a.*
from accounts a
where not exists (
select 1
from cards c
where a.account_no=c.account_no);

--5
select a.*
from accounts a
where balance> (select avg(balance) ort_balans from accounts);

--6
select c.* from customers c
join loans l
on c.cif=l.cif
where loan_amount in(select max(loan_amount) from loans);

--7
select a.*
from accounts a
where balance in (
select max(balance) from accounts
group by branch_code);

--8
select *
from accounts a
where a.status='active'
and exists(
select 1
 from loans l
where l.cif=a.cif
and l.status='overdue'
);

--9
select * from cards c
where status='blocked'
and exists (
select 1
from accounts a
where a.account_no=c.account_no
and a.status='active');

--10
select * from customers c
where not exists (
select 1 from loans l
where c.cif=l.cif)
and exists (
select 1 from cards cr
join accounts a
on a.account_no=cr.account_no
where a.cif=c.cif);

--17
--1
create view v_customer_accounts as(
select c.full_name,
       c.cif,
       a.account_no,
       a.currency,
       a.balance,
       b.branch_name
from customers c join accounts a
on c.cif=a.cif
join branches b
on b.branch_code=a.branch_code);

--2
create view v_customer_total_balance as(
select c.full_name,
       c.cif,
       sum(a.balance) cem_balans
from customers c
join accounts a
on c.cif=a.cif
group by c.full_name,c.cif);

--3
create view v_overdue_loans as(
select * from loans 
where status='overdue');

--4
create view v_monthly_transactions as(
select to_char(txn_date,'yyyy-mm') ay,
       count(*) tranzaksiya_sayi,
       sum(amount) toplam_amount
from transactions 
group by to_char(txn_date,'yyyy-mm'));
