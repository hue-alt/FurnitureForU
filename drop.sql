USE FurnitureForU;
GO

drop trigger if exists dbo.trg_productionSchedule_check;
drop trigger if exists dbo.trg_shippingStatus_requirePayment;
drop trigger if exists dbo.trg_block_cancel_if_paid;
GO

drop view if exists dbo.v_dailyCapacity;
drop view if exists dbo.v_employeeDailyLoad;
drop view if exists dbo.v_productionProgress;
GO

drop procedure if exists dbo.usp_RegisterPayment;
GO

drop table if exists dbo.complaints;
drop table if exists dbo.productionSchedule;
drop table if exists dbo.productionPlan;
drop table if exists dbo.shippingStatus;
drop table if exists dbo.payments;
drop table if exists dbo.orderItems;
drop table if exists dbo.orders;
drop table if exists dbo.discounts;
drop table if exists dbo.customers;
drop table if exists dbo.employeeAbsences;
drop table if exists dbo.workCalendar;
drop table if exists dbo.employees;
drop table if exists dbo.products;
drop table if exists dbo.subCategories;
drop table if exists dbo.categories;
drop table if exists dbo.complaintStatuses;
drop table if exists dbo.productionStatuses;
drop table if exists dbo.shipStatuses;
drop table if exists dbo.deliveryMethods;
drop table if exists dbo.paymentMethods;
drop table if exists dbo.paymentStatuses;
drop table if exists dbo.orderStatuses;


drop view if exists dbo.v_dailyCapacity;
drop view if exists dbo.v_employeeDailyLoad;
drop view if exists dbo.v_productionProgress;
drop view if exists dbo.v_productionProgress;
drop view if exists dbo.v_ordersWithDeadline;
drop view if exists dbo.v_ordersWithDeadline;
drop view if exists dbo.v_stockOverview;
drop view if exists dbo.v_complaintsOverview;
drop view if exists dbo.v_customersOrderHistory;
drop view if exists dbo.v_productionOverview;
drop view if exists dbo.v_availableForSale;
drop view if exists dbo.v_orderProductionCosts;


