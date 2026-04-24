create database LogisticsTracker;
use LogisticsTracker;

create table Partners(
	Partner_id INT PRIMARY KEY,
    Partner_name VARCHAR(60)
);

INSERT INTO Partners(Partner_id,Partner_name) VALUES
(1,"Blue Dart"),
(2,"Delhivery"),
(3,"Ecom Express"),
(4,"Shadowfax"),
(5,"DTDC"),
(6,"Xpressbees"),
(7,"Ekart Logistics"),
(8,"India Post"),
(9,"Safexpress");


create table Shipments(
	Shipment_id INT PRIMARY KEY,
    Partner_id INT,
    Order_date DATE,
    Destination VARCHAR(60),
    PromisedDate DATE,
    ActualDel_date DATE,
    Status VARCHAR(60),
    foreign key (Partner_id) references Partners(Partner_id)
);

INSERT INTO Shipments(Shipment_id,Partner_id,Order_date,Destination,PromisedDate,ActualDel_date,Status) VALUES
(101, 1, '2026-04-01', 'Hyderabad', '2026-04-05', '2026-04-06', 'Delivered'),
(102, 2, '2026-04-02', 'Mumbai', '2026-04-06', '2026-04-05', 'Delivered'),
(103, 3, '2026-04-03', 'Delhi', '2026-04-07', '2026-04-09', 'Returned'),
(104, 4, '2026-04-04', 'Chennai', '2026-04-08', '2026-04-08', 'Delivered'),
(105, 5, '2026-04-05', 'Bangalore', '2026-04-09', '2026-04-11', 'Returned'),
(106, 6, '2026-04-06', 'Hyderabad', '2026-04-10', '2026-04-10', 'Delivered'),
(107, 7, '2026-04-07', 'Pune', '2026-04-11', '2026-04-13', 'Delivered'),
(108, 8, '2026-04-08', 'Kolkata', '2026-04-12', '2026-04-12', 'Delivered'),
(109, 9, '2026-04-09', 'Delhi', '2026-04-13', '2026-04-15', 'Returned'),
(110, 1, '2026-04-10', 'Mumbai', '2026-04-14', '2026-04-16', 'Delivered');


INSERT INTO Shipments 
(Shipment_id, Partner_id, Order_date, Destination, PromisedDate, ActualDel_date, Status)
VALUES
(111, 4, '2026-04-13', 'Ahmedabad', '2026-04-17', '2026-04-18', 'Delivered'),
(112, 5, '2026-04-14', 'Jaipur', '2026-04-18', '2026-04-20', 'Returned'),
(113, 6, '2026-04-15', 'Lucknow', '2026-04-19', '2026-04-19', 'Delivered'),
(114, 7, '2026-04-16', 'Surat', '2026-04-20', '2026-04-22', 'Delivered'),
(115, 8, '2026-04-17', 'Nagpur', '2026-04-21', '2026-04-23', 'Returned');



create table DeliveryLogs(
	Log_id int primary key,
    Shipment_id int,
    Status_upd varchar(100),
    update_time TIMESTAMP,
    foreign key (Shipment_id) references Shipments(Shipment_id)
);

INSERT INTO DeliveryLogs (Log_id, Shipment_id, Status_upd, update_time) VALUES
(1, 101, 'Picked Up', '2026-04-01 10:00:00'),
(4, 102, 'Picked Up', '2026-04-02 09:00:00'),
(2, 101, 'In Transit', '2026-04-03 14:00:00'),
(11, 105, 'Picked Up', '2026-04-05 09:45:00'),
(12, 105, 'Returned', '2026-04-11 16:30:00'),
(3, 101, 'Delivered', '2026-04-06 18:00:00'),
(5, 102, 'Delivered', '2026-04-05 15:00:00'),
(6, 103, 'Picked Up', '2026-04-03 11:00:00'),
(7, 103, 'In Transit', '2026-04-06 13:00:00'),
(8, 103, 'Returned', '2026-04-09 17:00:00'),
(9, 104, 'Picked Up', '2026-04-04 10:30:00'),
(10, 104, 'Delivered', '2026-04-08 12:00:00');

Select * from DeliveryLogs;

-- Delayed Shipment Query
select Shipment_id,Partner_id,PromisedDate,ActualDel_date FROM Shipments
where ActualDel_date>PromisedDate;

-- Performance Ranking
select Partner_name,(
select COUNT(*) From Shipments
where Shipments.Partner_id=Partners.Partner_id and Shipments.Status="Delivered") as Successful,
(select COUNT(*) From Shipments
where Shipments.Partner_id=Partners.Partner_id and Shipments.Status="Returned") as Returned
from Partners;

SELECT Partner_name,
 COUNT(CASE WHEN Shipments.Status="Delivered" then 1 end) as Successful,
 COUNT(CASE WHEN Shipments.Status="Returned" then 1 end) as Returned
From Partners 
join Shipments on Shipments.Partner_id=Partners.Partner_id
group by Partners.Partner_name;

-- Most Popular Destination
select Destination,Count(*) as Total_Orders
from Shipments
where Order_date >= CURDATE()-INTERVAL 30 DAY
group by Destination
order by Total_Orders DESC;


-- Partner Scorecard

SELECT Partner_name,
	count(*) as Total_Shipments,
	sum(CASE WHEN Shipments.Status="Delivered" then 1 else 0 end) as Successful,
	round(sum(CASE WHEN Shipments.Status="Delivered" then 1 else 0 end)*100/count(*),2) as SuccessRate
From Partners 
join Shipments on Partners.Partner_id=Shipments.Partner_id
group by Partners.Partner_name
Order by SuccessRate DESC;