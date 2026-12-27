USE FurnitureForU;
GO

--moce przerobowe na dany dzien
/*
create view v_dailyCapacity as
select
	x.workDate,
	x.capacityHours,
	x.plannedHours,
	x.capacityHours - x.plannedHours as freeHours
from (
	select
		c.workDate,
		sum(e.maxHoursDaily) as capacityHours,
		isnull((select sum(s.plannedHours) from productionSchedule s
		        where s.workDate = c.workDate), 0) as plannedHours
	from workCalendar c
	cross join employees e
	where c.isWorkingDay = 1
	  and e.isEmployed = 1
	  and not exists (select 1 from employeeAbsences a
	                  where a.employeeId = e.Id and c.workDate between a.dateFrom and a.dateTo)
	group by c.workDate
) x;
*/

--moce przerobowe na dany dzien(taka bardziej czytelna mi sie wydaje)
create or alter view v_dailyCapacity as
with maxi as(
	select sum(maxHoursDaily) as suma_wszystkich from employees
	where isEmployed = 1 and position in (N'Stolarz', N'Tapicer', N'Lakiernik', N'Montażysta')
),

unavailable as(
	select dzienroboczy, sum(maxHoursDaily) as suma_niedostepnych
	from (
		select distinct workDate as dzienroboczy, employees.Id, maxHoursDaily from employees
		join employeeAbsences on employees.Id = employeeId
		join workCalendar on workDate between dateFrom and dateTo
		where isEmployed = 1 and isWorkingDay = 1 and position in (N'Stolarz', N'Tapicer', N'Lakiernik', N'Montażysta')
	) unikalne_nieobecnosci
	group by dzienroboczy
),

planned as (
	select workDate, sum(plannedHours) as suma_zaplanowanych from productionSchedule
	join employees on employees.Id = employeeId
	join productionPlan on productionPlan.Id = productionPlanId
	join productionStatuses on productionStatuses.Id = productionStatusId
	where code <> 'ANUL'
	  and position in (N'Stolarz', N'Tapicer', N'Lakiernik', N'Montażysta')
	group by workDate
)

select workCalendar.workDate as data_robocza, suma_wszystkich - isnull(suma_niedostepnych, 0) as moc_produkcyjna,
	isnull(suma_zaplanowanych, 0) as zaplanowane_godziny,
	suma_wszystkich - isnull(suma_niedostepnych, 0) - isnull(suma_zaplanowanych, 0) as wolne_godziny from workCalendar
cross join maxi
left join unavailable on unavailable.dzienroboczy = workCalendar.workDate
left join planned on planned.workDate = workCalendar.workDate
where isWorkingDay = 1;
GO


--ilosc godzin dla pracownika w danym dniu
create or alter view v_employeeDailyLoad as
select
	e.Id as employeeId,
	e.firstName + N' ' + e.lastName as employeeName,
	s.workDate,
	e.maxHoursDaily,
	sum(s.plannedHours) as plannedHours,
	sum(isnull(s.workedHours, 0)) as workedHours
from productionSchedule s
join employees e on e.Id = s.employeeId
group by e.Id, e.firstName, e.lastName, s.workDate, e.maxHoursDaily;
GO

--postep zlecenia - godziny potrzebne, zaplanowane, przepracowane
create or alter view v_productionProgress as
select
	pp.Id as productionPlanId,
	pp.productId,
	pp.quantity,
	cast(pp.quantity * pr.productionTimeInHours as decimal(10,2)) as requiredHours,
	isnull(sum(s.plannedHours), 0) as plannedHours,
	isnull(sum(s.workedHours), 0) as workedHours
from productionPlan pp
join products pr on pr.Id = pp.productId
left join productionSchedule s on s.productionPlanId = pp.Id
group by pp.Id, pp.productId, pp.quantity, pr.productionTimeInHours;
GO

create or alter view v_ordersWithDeadline as
	--zlecenia, ktore sa opoznione w stosunku do daty dostawy
	with lateDate as(
		select orders.Id as orderId, orderDate, estimatedDeliveryDate, orderStatuses.statusName as orderStatus, customers.Id as customerId,
		case when customerType = N'Firma' then companyName else firstName + N' ' + lastName end as customerName,
		orderItems.Id as orderItemId, products.Id as productId, furnitureName, orderItems.quantity as orderedQuantity, stockQuantity from orders
		join orderStatuses on orderStatuses.Id = orderStatusId
		join orderItems on orderId = orders.Id
		join products on products.Id = orderItems.productId
		join customers on customers.Id = customerId
		join productionPlan on orderItemId = orderItems.Id
		join productionStatuses on productionStatuses.Id = productionStatusId
		where orderStatuses.code not in ('WYSL', 'ZREAL', 'ANUL')
		and productionStatuses.code <> 'ANUL'
		and estimatedDeliveryDate is not null
		and plannedEndDate > estimatedDeliveryDate
	),
	--zlecenia, ktore sa opoznione w stosunku do daty zakonczenia produkcji
	lateInProduction as(
		select orders.Id as orderId, orderDate, estimatedDeliveryDate, orderStatuses.statusName as orderStatus, customers.Id as customerId,
		case when customerType = N'Firma' then companyName else firstName + N' ' + lastName end as customerName,
		orderItems.Id as orderItemId, products.Id as productId, furnitureName, orderItems.quantity as orderedQuantity, stockQuantity from orders
		join orderStatuses on orderStatuses.Id = orderStatusId
		join orderItems on orderId = orders.Id
		join products on products.Id = orderItems.productId
		join customers on customers.Id = customerId
		join productionPlan on orderItemId = orderItems.Id
		join productionStatuses on productionStatuses.Id = productionStatusId
		where orderStatuses.code not in ('WYSL', 'ZREAL', 'ANUL')
		and productionStatuses.code in ('ZAPL', 'TRAKCIE')
		and plannedEndDate < cast(getdate() as date)
	),
	--zlecenia, za malo godzin zaplanowanych w stosunku do potrzebnych
	toSmallAmountofHours as(
		select orders.Id as orderId, orderDate, estimatedDeliveryDate, orderStatuses.statusName as orderStatus, customers.Id as customerId,
		case when customerType = N'Firma' then companyName else firstName + N' ' + lastName end as customerName,
		orderItems.Id as orderItemId, products.Id as productId, furnitureName, orderItems.quantity as orderedQuantity, stockQuantity from orders
		join orderStatuses on orderStatuses.Id = orderStatusId
		join orderItems on orderId = orders.Id
		join products on products.Id = orderItems.productId
		join customers on customers.Id = customerId
		join productionPlan on orderItemId = orderItems.Id
		join productionStatuses on productionStatuses.Id = productionStatusId
		left join productionSchedule on productionPlanId = productionPlan.Id
		where orderStatuses.code not in ('WYSL', 'ZREAL', 'ANUL')
		and productionStatuses.code in ('ZAPL', 'TRAKCIE')
		group by orders.Id, orderDate, estimatedDeliveryDate, orderStatuses.statusName, customers.Id,
		customerType, companyName, firstName, lastName, orderItems.Id, products.Id, furnitureName,
		orderItems.quantity, stockQuantity, productionPlan.Id, productionPlan.quantity, productionTimeInHours
		having isnull(sum(plannedHours), 0) < productionPlan.quantity * productionTimeInHours
	),

	--za malo produktow w stosunku co sa na stanie + zaplanowane w produkcji
	toFewProducts as(
		select orders.Id as orderId, orderDate, estimatedDeliveryDate, orderStatuses.statusName as orderStatus, customers.Id as customerId,
		case when customerType = N'Firma' then companyName else firstName + N' ' + lastName end as customerName,
		orderItems.Id as orderItemId, products.Id as productId, furnitureName, orderItems.quantity as orderedQuantity, stockQuantity from orders
		join orderStatuses on orderStatuses.Id = orderStatusId
		join orderItems on orderId = orders.Id
		join products on products.Id = orderItems.productId
		join customers on customers.Id = customerId
		left join productionPlan on orderItemId = orderItems.Id
		left join productionStatuses on productionStatuses.Id = productionStatusId
		where orderStatuses.code not in ('WYSL', 'ZREAL', 'ANUL')
		and stockQuantity < orderItems.quantity
		group by orders.Id, orderDate, estimatedDeliveryDate, orderStatuses.statusName, customers.Id,
		customerType, companyName, firstName, lastName, orderItems.Id, products.Id, furnitureName,
		orderItems.quantity, stockQuantity
		having stockQuantity + sum(case when productionStatuses.code <> 'ANUL' then productionPlan.quantity else 0 end) < orderItems.quantity
	)

	select *, N'Produkcja po terminie dostawy' as powod from lateDate
	union
	select *, N'Opóźniona produkcja' as powod from lateInProduction
	union
	select *, N'Za mało zaplanowanych godzin' as powod from toSmallAmountofHours
	union
	select *, N'Za mało produktów' as powod from toFewProducts;
GO


--przeglad magazynowy - ile jest na stanie, ile zarezerwowane, ile planowane do produkcji
create or alter view v_stockOverview as
	with plannedAndInProduction as (
		select productId, sum(quantity) as plannedQuantity from productionPlan
		join productionStatuses on productionStatuses.Id = productionStatusId
		where code in ('ZAPL', 'TRAKCIE')
		group by productId
	)
	select products.Id, furnitureName, stockQuantity, numOfReserved, stockQuantity - numOfReserved as dostepne,
	isnull(plannedQuantity, 0) as plannedProductionQuantity from products
	left join plannedAndInProduction on plannedAndInProduction.productId = products.Id;
GO

--historia reklamacji - wszystkie reklamacje z danymi klienta i zamowienia
create or alter view v_complaintsOverview as
	select complaints.Id as complaintId, reportDate, complaintStatuses.statusName, customers.Id, 
		case
			when customerType = N'Firma' then companyName
			else firstName + N' ' + lastName
		end as customerName,
		orders.Id as orderId,
		furnitureName, reason, verdict from complaints
	join complaintStatuses on complaintStatuses.Id = complaintStatusId
	join orderItems on orderItems.Id = orderItemId
	join orders on orders.Id = orderId
	join customers on customers.Id = customerId
	join products on products.Id = productId;
GO

--historia zamówień
create or alter view v_customersOrderHistory as
	select customers.Id as customerId,
		case
			when customerType = N'Firma' then companyName
			else firstName + N' ' + lastName
		end as customerName,
		orders.Id as orderId, orderDate,
		furnitureName, orderItems.quantity as orderedQuantity,
		isnull(discountInPercent, 0) as discountInPercent,
		cast(orderItems.quantity * unitPrice * (1 - isnull(discountInPercent, 0) / 100) as decimal(10, 2)) as cena_ostateczna
	from customers
	join orders on orders.customerId = customers.Id
	join orderItems on orderItems.orderId = orders.Id
	join products on products.Id = orderItems.productId
	left join discounts on discounts.Id = discountId;
GO

--obecne w produkcji zlecenia
create or alter view v_productionOverview as
	select productionPlan.Id as productionPlanId, products.Id as productId, furnitureName, productionPlan.quantity, 
	productionPlan.startDate, productionPlan.plannedEndDate, productionPlan.actualEndDate, productionStatuses.statusName from productionPlan
	join products on products.Id = productId
	join productionStatuses on productionStatuses.Id = productionStatusId
	where productionStatuses.code <> 'ANUL';
GO

--widok z produktami dostepnymi do sprzedazy - na stanie i nie zarezerwowane w zamowieniach
create or alter view v_availableForSale as
	select products.Id, furnitureName, stockQuantity, furniturePrice, stockQuantity - numOfReserved as dostepne_sztuki from products
	where isAvailableForSale = 1
	  and stockQuantity - numOfReserved > 0;
GO

--koszty produkcji zlecenia
create or alter view v_orderProductionCosts as
	select orders.Id, orderDate,
		case
			when customerType = N'Firma' then companyName
			else customers.firstName + N' ' + customers.lastName
		end as customerName,
		cast(sum(isnull(workedHours, 0)) as decimal(10, 2)) as ile_przepracowano_godzin,
		cast(sum(isnull(workedHours, 0) * hourlyRate) as decimal(10, 2)) as koszt_produkcji_zlecenia from orders
	join orderStatuses on orderStatuses.Id = orderStatusId
	join customers on customers.Id = customerId
	join orderItems on orderItems.orderId = orders.Id
	join productionPlan on productionPlan.orderItemId = orderItems.Id
	join productionStatuses on productionStatuses.Id = productionStatusId
	join productionSchedule on productionPlanId = productionPlan.Id
	join employees on employees.Id = employeeId
	where orderStatuses.code <> 'ANUL'
	  and productionStatuses.code = 'ZAKON'
	group by orders.Id, orderDate, customerType, companyName, customers.firstName, customers.lastName;
GO


