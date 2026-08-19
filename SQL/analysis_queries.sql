select scc.CustomerCategoryName ,
       sc.CustomerCategoryID ,
       count(sc.CustomerCategoryID) as 'cnt' 
from Sales.Customers as sc
inner join sales.CustomerCategories as scc
on sc.CustomerCategoryID = scc.CustomerCategoryID
group by sc.CustomerCategoryID , scc.CustomerCategoryName
go

select sc.DeliveryCityID ,
       ac.CityName ,
	   count(sc.DeliveryCityID) as 'cnt customer'
from sales.Customers as sc
inner join Application.Cities as ac
on sc.DeliveryCityID = ac.CityID
group by sc.DeliveryCityID , ac.cityname
order by count(sc.DeliveryCityID) desc
go


select sc.Deliverymethodid ,
       adm.DeliveryMethodName ,
	   count(sc.Deliverymethodid) as 'cnt'
from Sales.Customers as sc
inner join Application.DeliveryMethods as adm
on sc.DeliveryMethodID = adm.DeliveryMethodID
group by sc.Deliverymethodid , adm.DeliveryMethodName
go
-----------------------------------------------------
select sc.CustomerID ,
       sc.CustomerName ,
	   scc.CustomerCategoryName ,
	   sbg.BuyingGroupName ,
	   adm.DeliveryMethodName ,
	   ac.CityName,
	   asp.StateProvinceName,
	   acn.CountryName,
	   acn.Continent ,
	   n.ordernum,
	   n.invnum
into customers_table
from sales.Customers as sc
left join Sales.BuyingGroups as sbg on sc.BuyingGroupID = sbg.BuyingGroupID
left join Application.Cities as ac on sc.DeliveryCityID = ac.CityID
left join Application.StateProvinces as asp on ac.StateProvinceID = asp.StateProvinceID
left join Application.Countries as acn on asp.CountryID = acn.CountryID
left join Sales.CustomerCategories as scc on sc.CustomerCategoryID = scc.CustomerCategoryID
left join Application.DeliveryMethods as adm on sc.DeliveryMethodID = adm.DeliveryMethodID
left join numtable as n on sc.CustomerID = n.CustomerID
order by CustomerID asc
go

select CustomerID,
       count(OrderID) as 'ordernum',
	   count(InvoiceID) as 'invnum'
into numtable
from Sales.Invoices
group by CustomerID
 
select * from customers_table
----------------------------------------
select *
from( select sil.InvoiceID as 'orderss',
             datepart(year,sil.LastEditedWhen) as 'year' ,
	         wsg.StockGroupName as 'category_name'
             from Warehouse.StockGroups as wsg
             inner join Warehouse.StockItemStockGroups as sisg
             on wsg.StockGroupID = sisg.StockGroupID
             inner join Sales.InvoiceLines as sil
             on sisg.StockItemID = sil.StockItemID) as d
pivot(count(orderss) for category_name in([novelty items],
                                         [Clothing],
										 [mugs],
										 [T-Shirts],
										 [Airline Novelties],
										 [Computing Novelties],
										 [USB Novelties],
										 [Furry Footwear],
										 [Toys],
										 [Packaging Materials]) )as pivottable
order by year desc
go
-------------------------------------------
select
	   sbg.BuyingGroupName ,
	   count(InvoiceID) as 'cnt'
from sales.Customers as sc
inner join Sales.BuyingGroups as sbg on sc.BuyingGroupID = sbg.BuyingGroupID
inner join Application.Cities as ac on sc.DeliveryCityID = ac.CityID
inner join Application.StateProvinces as asp on ac.StateProvinceID = asp.StateProvinceID
inner join Application.Countries as acn on asp.CountryID = acn.CountryID
inner join Sales.CustomerCategories as scc on sc.CustomerCategoryID = scc.CustomerCategoryID
inner join Application.DeliveryMethods as adm on sc.DeliveryMethodID = adm.DeliveryMethodID
inner join sales.Invoices as si on sc.CustomerID = si.CustomerID
group by sbg.BuyingGroupName
go
-------------------------------------------------
-- suppliers
select ps.SupplierID,
       ps.SupplierName,
	   ps.SupplierCategoryID,
	   psc.SupplierCategoryName,
	   ps.PrimaryContactPersonID,
	   ap.FullName,
	   ps.DeliveryMethodID,
	   adm.DeliveryMethodName,
	   ac.CityName,
	   asp.StateProvinceName,
	   acn.CountryName,
	   ps.PaymentDays,
	   ps.PhoneNumber,
	   ps.FaxNumber,
	   ps.WebsiteURL,
	   ps.ValidFrom,
	   ps.ValidTo
into finalysupplierss
from Purchasing.Suppliers as ps
left join  Application.DeliveryMethods as adm
on ps.DeliveryMethodID = adm.DeliveryMethodID
left join Purchasing.SupplierCategories as psc
on ps.SupplierCategoryID = psc.SupplierCategoryID
left join Application.Cities as ac
on ps.DeliveryCityID = ac.CityID
left join Application.StateProvinces as asp
on ac.StateProvinceID = asp.StateProvinceID
left join Application.Countries as acn
on asp.CountryID = acn.CountryID
left join Application.People as ap
on ps.PrimaryContactPersonID = ap.PersonID

-----------------------------
select *
from ( select ps.SupplierID as 'supplier' ,
              datepart(year,ppo.OrderDate) as 'years'
       from Purchasing.Suppliers as ps
	   full outer join Purchasing.PurchaseOrders as ppo
	   on ps.SupplierID = ppo.SupplierID ) as d
pivot( count(years) for years in([2013],[2014],[2015],[2016])) as pivottable
order by supplier asc

update finalysupplierss
set invoice_2013 = 0 ,
    invoice_2014 = 0 ,
	invoice_2015 = 0 ,
	invoice_2016 = 0
where supplierid = 13

select * from finalysupplierss
---------------------------------------------------
--- هر تامین کننده چه محصولاتی رو تامین می کنه؟؟

select pp.PurchaseOrderID,
       ppo.SupplierID,
	   ps.SupplierName,
	   ps.SupplierCategoryID,
	   psg.SupplierCategoryName,
       pp.StockItemID,
	   ws.StockItemName,
	   ppo.DeliveryMethodID,
	   adm.DeliveryMethodName,
	   ws.Barcode,
	   ws.ColorID,
	   wc.ColorName,
	   ws.IsChillerStock,
	   ws.UnitPackageID,
	   wpt.PackageTypeName as 'unitpackagename',
	   ws.OuterPackageID,
	   wpt.PackageTypeName as 'outerpackagename',
	   ws.Size,
	   ws.QuantityPerOuter,
	   ws.TaxRate,
	   ws.UnitPrice,
	   ws.RecommendedRetailPrice,
	   ws.TypicalWeightPerUnit,
	   wsi.StockGroupID,
	   wst.StockGroupName,
	   pp.OrderedOuters,
	   pp.ReceivedOuters,
	   ABS(pp.OrderedOuters - pp.ReceivedOuters) as 'diffrence' ,
	   pp.Description,
	   pp.ExpectedUnitPricePerOuter,
	   ppo.OrderDate,
	   ppo.ExpectedDeliveryDate,
	   datediff(day,ppo.OrderDate,ppo.ExpectedDeliveryDate) as 'maxtimereceive',
	   ws.LeadTimeDays,
	   pp.LastReceiptDate,
	   pp.IsOrderLineFinalized
into stocks_suppliers
from Purchasing.PurchaseOrderLines as pp
left join Purchasing.PurchaseOrders as ppo
on pp.PurchaseOrderID = ppo.PurchaseOrderID
left join Purchasing.Suppliers as  ps
on ppo.SupplierID = ps.SupplierID
left join Purchasing.SupplierCategories as psg
on ps.SupplierCategoryID = psg.SupplierCategoryID
left join Warehouse.StockItemStockGroups as wsi
on pp.StockItemID = wsi.StockItemID
left join Warehouse.StockItems as ws
on pp.StockItemID = ws.StockItemID
left join Warehouse.StockGroups as wst
on wsi.StockGroupID = wst.StockGroupID
left join Warehouse.PackageTypes as wpt
on pp.PackageTypeID = wpt.PackageTypeID
left join Warehouse.Colors as wc
on ws.ColorID = wc.ColorID
left join Application.DeliveryMethods as adm
on ppo.DeliveryMethodID = adm.DeliveryMethodID


select * from stocks_suppliers order by PurchaseOrderID

alter table stocks_suppliers add morefast int
update stocks_suppliers
set morefast = maxtimereceive - LeadTimeDays
-------------------------------------------------
--- suppliers transactions

select pst.SupplierID,
       pst.TransactionTypeID,
	   att.TransactionTypeName,
	   pst.PaymentMethodID,
	   ap.PaymentMethodName,
	   pst.TaxAmount,
	   pst.TransactionAmount,
	   pst.OutstandingBalance,
	   pst.TransactionDate,
	   pst.FinalizationDate
into supplier_action
from Purchasing.SupplierTransactions as pst
left join Application.TransactionTypes as att
on pst.TransactionTypeID = att.TransactionTypeID
left join Application.PaymentMethods as ap
on pst.PaymentMethodID = ap.PaymentMethodID
order by SupplierID
go

select * from supplier_action
go

-----------------------------
-- customrs orders & invoices
select so.OrderID,
       si.InvoiceID,
       so.CustomerID,
	   sc.CustomerName,
	   so.SalespersonPersonID,
	   ap.FullName as 'salesname',
	   so.PickedByPersonID,
	   ape.FullName as 'pickedperson',
	   so.ContactPersonID,
	   app.FullName as 'contactperson',
	   so.OrderDate,
	   si.InvoiceDate,
	   so.ExpectedDeliveryDate,
	   so.PickingCompletedWhen as 'complete when',
	   sc.BuyingGroupID,
	   sb.BuyingGroupName,
	   si.DeliveryMethodID,
	   adm.DeliveryMethodName,
	   sc.DeliveryCityID,
	   ac.CityName,
	   asp.StateProvinceName,
	   acn.CountryName
into orders_invoices_table
from Sales.Orders as so
left join Sales.Customers as sc
on so.CustomerID = sc.CustomerID
left join Sales.BuyingGroups as sb
on sc.BuyingGroupID = sb.BuyingGroupID
left join Application.People as ap
on so.SalespersonPersonID = ap.PersonID
left join Application.People as ape
on so.PickedByPersonID = ape.PersonID
left join Application.People as app
on so.ContactPersonID = app.PersonID
full outer join Sales.Invoices as si
on so.OrderID = si.OrderID
left join Application.DeliveryMethods as adm
on si.DeliveryMethodID = adm.DeliveryMethodID
left join Application.Cities as ac
on sc.DeliveryCityID = ac.CityID
left join Application.StateProvinces as asp
on ac.StateProvinceID = asp.StateProvinceID
left join Application.Countries as acn
on asp.CountryID = acn.CountryID



select orderid as ooo,
       count(StockItemID) as 'cntstocks'
into cnn
from Sales.OrderLines
group by OrderID

select *
into orders_invoices_tabless
from orders_invoices_table as o
left join cnn as c
on o.OrderID = c.ooo

select * from orders_inv_table
--------------------
-- customers orders detailsss

select so.OrderID,
       so.StockItemID,
	   ws.StockItemName,
	   ws.Brand,
	   ws.ColorID,
	   wc.ColorName,
	   ws.IsChillerStock,
	   ws.LeadTimeDays,
	   ws.OuterPackageID,
	   wp.PackageTypeName as 'outer package',
	   ws.QuantityPerOuter,
	   ws.Size,
	   ws.SupplierID,
	   ws.UnitPackageID,
	   wpt.PackageTypeName as 'unit package',
	   wp.PackageTypeID,
	   wpp.PackageTypeName,
	   so.Quantity,
	   so.UnitPrice,
	   so.TaxRate,
	   so.PickedQuantity
into orders_detail_table
from Sales.OrderLines as so
left join Warehouse.StockItems as ws
on so.StockItemID = ws.StockItemID
left join Warehouse.Colors as wc
on ws.ColorID = wc.ColorID
left join Warehouse.PackageTypes as wp
on ws.OuterPackageID = wp.PackageTypeID
left join Warehouse.PackageTypes as wpt
on ws.OuterPackageID = wpt.PackageTypeID
left join Warehouse.PackageTypes as wpp
on so.PackageTypeID = wpp.PackageTypeID
order by OrderID
------------------------------
--- customers invoices detailsss

select si.InvoiceID,
       si.StockItemID,
	   ws.StockItemName,
	   si.PackageTypeID,
	   wp.PackageTypeName,
	   si.Quantity,
	   si.UnitPrice,
	   si.TaxRate,
	   si.TaxAmount,
	   si.LineProfit,
	   si.ExtendedPrice
into orders_detail_table
from Sales.InvoiceLines as si
left join Warehouse.StockItems as ws
on si.StockItemID = ws.StockItemID
left join Warehouse.PackageTypes as wp
on si.PackageTypeID = wp.PackageTypeID
---------------------------
-- KPI
select datepart(year,OrderDate),
       count(orderid) as 'order',
	   count(distinct customerid) as 'customer',
	   count(distinct month(orderdate))
	   
from Sales.Orders
group by datepart(year,OrderDate)
order by datepart(year,OrderDate)

select datepart(year,PickingCompletedWhen),
       (sum(Quantity*UnitPrice) / count(distinct orderid))*100 as 'total'
from Sales.OrderLines
group by datepart(year,PickingCompletedWhen)
order by datepart(year,PickingCompletedWhen)

select datepart(year,PickingCompletedWhen),
       sum(unitprice) / count(distinct orderid)
from Sales.OrderLines
group by datepart(year,PickingCompletedWhen)
order by datepart(year,PickingCompletedWhen)

select datepart(year,LastEditedWhen),
	   count(distinct customerid)
from Sales.Invoices
group by datepart(year,LastEditedWhen)
order by datepart(year,LastEditedWhen)


