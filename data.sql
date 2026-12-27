USE FurnitureForU;
GO

insert into orderStatuses (code, statusName) values
	('NOWE',     N'Nowe'),
	('OCZ_AKC',  N'Oczekuje na akceptację'),
	('REALIZ',   N'W realizacji'),
	('WYPR_PLAT',N'Wyprodukowane, czeka na płatność'),
	('WYSL',     N'Wysłane'),
	('ZREAL',    N'Zrealizowane'),
	('ANUL',     N'Anulowane');

insert into paymentStatuses (code, statusName) values
	('OCZ',  N'Oczekująca'),
	('ZAKS', N'Zaksięgowana'),
	('ODRZ', N'Odrzucona'),
	('ZWROT',N'Zwrócona');

insert into paymentMethods (methodName) values (N'BLIK'), (N'Karta'), (N'Przelew');

insert into deliveryMethods (code, methodName, deliveryTimeInDays) values
	('KURIER', N'Kurier gabarytowy', 2),
	('TRANSP', N'Transport firmowy', 3),
	('ODBIOR', N'Odbiór osobisty', 0);

insert into shipStatuses (code, statusName) values
	('PRZYG', N'Przygotowywana'),
	('WYSL',  N'Wysłana'),
	('DOST',  N'Dostarczona');

insert into productionStatuses (code, statusName) values
	('ZAPL',   N'Zaplanowane'),
	('TRAKCIE',N'W trakcie'),
	('ZAKON',  N'Zakończone'),
	('ANUL',   N'Anulowane');

insert into complaintStatuses (code, statusName) values
	('ZGL',  N'Zgłoszona'),
	('ROZP', N'Rozpatrywana'),
	('UZN',  N'Uznana'),
	('ODRZ', N'Odrzucona');

-- kalendarz: wszystkie dni 2026–2027, soboty i niedziele wolne
set datefirst 1;

declare @d date = '2026-01-01';

while @d <= '2027-12-31'
begin
	insert into workCalendar (workDate, isWorkingDay)
	values (@d, case when datepart(weekday, @d) in (6, 7) then 0 else 1 end);

	set @d = dateadd(day, 1, @d);
end;
GO
