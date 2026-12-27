USE FurnitureForU;
GO

--pilnowanie kalendarza i limitu godzin
create or alter trigger trg_productionSchedule_check
on productionSchedule
after insert, update
as
begin
	set nocount on;

	if exists (
		select 1 from inserted i
		join workCalendar c on c.workDate = i.workDate
		where c.isWorkingDay = 0
	)
	begin
		;throw 50020, N'Nie mozna planowac pracy w dzien wolny.', 1;
	end;

	if exists (
		select 1 from inserted i
		join employees e on e.Id = i.employeeId
		where e.isEmployed = 0
	)
	begin
		;throw 50021, N'Pracownik nie jest zatrudniony.', 1;
	end;

	if exists (
		select 1 from inserted i
		join employeeAbsences a on a.employeeId = i.employeeId
		                       and i.workDate between a.dateFrom and a.dateTo
	)
	begin
		;throw 50022, N'Pracownik jest nieobecny w tym dniu.', 1;
	end;

	if exists (
		select 1
		from productionSchedule s
		join (select distinct employeeId, workDate from inserted) i
		  on i.employeeId = s.employeeId and i.workDate = s.workDate
		join employees e on e.Id = s.employeeId
		group by s.employeeId, s.workDate, e.maxHoursDaily
		having sum(s.plannedHours) > e.maxHoursDaily
	)
	begin
		;throw 50023, N'Przekroczono dzienny limit godzin pracownika.', 1;
	end;

	if exists (
		select 1 from inserted i
		join productionPlan p on p.Id = i.productionPlanId
		where i.workDate < p.startDate
	)
	begin
		;throw 50024, N'Data pracy jest wczesniejsza niż start zlecenia.', 1;
	end;
end;
GO


--nie wysylamy zamownienia jesli nie jest zaksiegowane
create or alter trigger trg_shippingStatus_requirePayment
on shippingStatus
after insert, update
as
begin
	set nocount on;

	if exists (
		select 1
		from inserted i
		join shipStatuses ss on ss.Id = i.shipStatusId
		where (ss.code in ('WYSL', 'DOST') or i.shipDate is not null)
		  and not exists (
			select 1
			from payments p
			join paymentStatuses ps on ps.Id = p.paymentStatusId
			where p.orderId = i.orderId
			  and ps.code = 'ZAKS'
		  )
	)
	begin
		;throw 50030, N'Zamowienie nie ma zaksiegowanej platnosci – nie można go wyslac.', 1;
	end;
end;
GO

--blokujemy anulowanie zamówienia jezeli zostało ono opłacone
create or alter trigger trg_block_cancel_if_paid
on orders
after insert, update
as
begin
	set nocount on;
	if exists (
		select 1
		from inserted i
		join orderStatuses os on os.Id = i.orderStatusId
		where os.code = 'ANUL'
		  and exists (
			select 1
			from payments p
			join paymentStatuses ps on ps.Id = p.paymentStatusId
			where p.orderId = i.Id and ps.code = 'ZAKS'
		  )
	)
	begin
		;throw 50031, N'Nie mozna anulowac zamowienia, które zostało opłacone.', 1;
	end;
end;
GO

