import random
import fakedata
import pyodbc

connect = pyodbc.connect(
    "Driver={ODBC Driver 18 for SQL Server};"
    "Server=localhost;"
    "Database=FurnitureForU;"
    "Trusted_Connection=yes;"
    "TrustServerCertificate=yes;"
)
cursor = connect.cursor()

category_ids = []
for category_name in fakedata.categories:
    cursor.execute("INSERT INTO categories (groupName) OUTPUT INSERTED.Id VALUES (?)", category_name)
    category_ids.append(cursor.fetchval())

subcategory_ids = []
for subcategory_index in range(len(fakedata.subcategories)):
    cursor.execute(
        "INSERT INTO subCategories (groupId, subCategoryName) OUTPUT INSERTED.Id VALUES (?, ?)",
        category_ids[fakedata.subcategory_category_indexes[subcategory_index]],
        fakedata.subcategories[subcategory_index],
    )
    subcategory_ids.append(cursor.fetchval())

product_ids = []
for product_index in range(1000):
    cursor.execute(
        """
        INSERT INTO products (
            subCategoryId, furnitureName, furniturePrice, productionTimeInHours,
            numOfReserved, minimalAmount, stockQuantity, isAvailableForSale
        )
        OUTPUT INSERTED.Id
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        """,
        subcategory_ids[fakedata.product_subcategory_indexes[product_index]],
        fakedata.furniture_names[product_index],
        fakedata.product_prices[product_index],
        fakedata.production_hours[product_index],
        fakedata.reserved_counts[product_index],
        fakedata.min_product_counts[product_index],
        fakedata.stock_quantities[product_index],
        fakedata.products_available[product_index],
    )
    product_ids.append(cursor.fetchval())

discount_ids = []
for discount_index in range(1000):
    cursor.execute(
        "INSERT INTO discounts (discountType, minOrderAmount, discountInPercent, isAvailable) OUTPUT INSERTED.Id VALUES (?, ?, ?, ?)",
        fakedata.discount_types[discount_index],
        fakedata.discount_min_amounts[discount_index],
        fakedata.discount_percents[discount_index],
        fakedata.discounts_active[discount_index],
    )
    discount_ids.append(cursor.fetchval())

employee_ids = []
for employee_index in range(1000):
    cursor.execute(
        """
        INSERT INTO employees (
            firstName, middleName, lastName, position,
            phoneNumber, email, hourlyRate, maxHoursDaily, isEmployed
        )
        OUTPUT INSERTED.Id
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        fakedata.employee_first_names[employee_index],
        fakedata.employee_middle_names[employee_index],
        fakedata.employee_last_names[employee_index],
        fakedata.employee_positions[employee_index],
        fakedata.employee_phone_numbers[employee_index],
        fakedata.employee_emails[employee_index],
        fakedata.employee_hourly_rates[employee_index],
        fakedata.employee_max_daily_hours[employee_index],
        fakedata.is_employed[employee_index],
    )
    employee_ids.append(cursor.fetchval())

for absence_index in range(1000):
    cursor.execute(
        "INSERT INTO employeeAbsences (employeeId, dateFrom, dateTo, reason) VALUES (?, ?, ?, ?)",
        employee_ids[fakedata.absence_employee_indexes[absence_index]],
        fakedata.absence_start_dates[absence_index],
        fakedata.absence_end_dates[absence_index],
        fakedata.absence_reasons[absence_index],
    )

customer_ids = []
for customer_index in range(1000):
    cursor.execute(
        """
        INSERT INTO customers (
            customerType, firstName, middleName, lastName,
            companyName, nip, phoneNumber, email, street, postalCode, city
        )
        OUTPUT INSERTED.Id
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        fakedata.customer_types[customer_index],
        fakedata.first_names[customer_index],
        fakedata.middle_names[customer_index],
        fakedata.last_names[customer_index],
        fakedata.company_names[customer_index],
        fakedata.nip_numbers[customer_index],
        fakedata.phone_numbers[customer_index],
        fakedata.emails[customer_index],
        fakedata.streets[customer_index],
        fakedata.postal_codes[customer_index],
        fakedata.cities[customer_index],
    )
    customer_ids.append(cursor.fetchval())

order_ids = []
for order_index in range(1000):
    if fakedata.delivery_dates[order_index] is not None:
        order_status_id = 6
    elif fakedata.ship_dates[order_index] is not None:
        order_status_id = 5
    elif fakedata.payment_dates[order_index] is not None:
        order_status_id = 3
    else:
        order_status_id = random.choice((1, 2, 7))
    if fakedata.discounts_active[order_index] and fakedata.fake.boolean(30):
        discount_id = discount_ids[order_index]
    else:
        discount_id = None
    cursor.execute(
        """
        INSERT INTO orders (
            customerId, discountId, orderDate, estimatedDeliveryDate,
            extraServiceIncluded, extraServicePrice, orderStatusId
        )
        OUTPUT INSERTED.Id
        VALUES (?, ?, ?, ?, ?, ?, ?)
        """,
        random.choice(customer_ids),
        discount_id,
        fakedata.order_dates[order_index],
        fakedata.estimated_deliveries[order_index],
        fakedata.extra_services[order_index],
        fakedata.extra_service_prices[order_index],
        order_status_id,
    )
    order_ids.append(cursor.fetchval())

first_order_item_ids = []
first_order_item_product_ids = []
order_totals = []
for order_index in range(len(order_ids)):
    order_id = order_ids[order_index]
    order_total = 0.0
    chosen_product_indexes = random.sample(range(1000), random.randint(1, 3))
    for item_position in range(len(chosen_product_indexes)):
        product_index = chosen_product_indexes[item_position]
        quantity = fakedata.item_quantities[order_index] if item_position == 0 else random.randint(1, 5)
        unit_price = fakedata.product_prices[product_index]
        order_total += quantity * unit_price
        cursor.execute(
            "INSERT INTO orderItems (orderId, productId, quantity, unitPrice) OUTPUT INSERTED.Id VALUES (?, ?, ?, ?)",
            order_id, product_ids[product_index], quantity, unit_price,
        )
        order_item_id = cursor.fetchval()
        if item_position == 0:
            first_order_item_ids.append(order_item_id)
            first_order_item_product_ids.append(product_ids[product_index])
    order_totals.append(round(order_total + fakedata.extra_service_prices[order_index], 2))

for order_index in range(len(order_ids)):
    order_id = order_ids[order_index]
    if fakedata.ship_dates[order_index] is not None:
        payment_status_id = 2
    elif fakedata.payment_dates[order_index] is not None:
        payment_status_id = random.choice((1, 2))
    else:
        payment_status_id = 3
    cursor.execute(
        "INSERT INTO payments (orderId, paidAmount, paymentStatusId, paymentDate, paymentMethodId) VALUES (?, ?, ?, ?, ?)",
        order_id, order_totals[order_index], payment_status_id, fakedata.payment_dates[order_index], random.randint(1, 3),
    )

for order_index in range(len(order_ids)):
    order_id = order_ids[order_index]
    delivery_method_id = random.randint(1, 3)
    delivery_cost = 0 if delivery_method_id == 3 else fakedata.shipping_costs[order_index]
    if fakedata.delivery_dates[order_index] is not None:
        ship_status_id = 3
    elif fakedata.ship_dates[order_index] is not None:
        ship_status_id = 2
    else:
        ship_status_id = 1
    cursor.execute(
        """
        INSERT INTO shippingStatus (
            orderId, deliveryMethodId, deliveryAddress, deliveryCost,
            shipDate, deliverDate, shipStatusId
        )
        VALUES (?, ?, ?, ?, ?, ?, ?)
        """,
        order_id, delivery_method_id, fakedata.shipping_addresses[order_index], delivery_cost,
        fakedata.ship_dates[order_index], fakedata.delivery_dates[order_index], ship_status_id,
    )

plan_ids = []
for plan_index in range(1000):
    has_order_item = random.random() < 0.75
    order_item_id = first_order_item_ids[plan_index] if has_order_item else None
    product_id = first_order_item_product_ids[plan_index] if has_order_item else random.choice(product_ids)
    production_status_id = 3 if fakedata.ship_dates[plan_index] is not None else random.choice((1, 2, 3))
    actual_end_date = fakedata.plan_actual_end_dates[plan_index] if production_status_id == 3 else None
    cursor.execute(
        """
        INSERT INTO productionPlan (productId, orderItemId, quantity, startDate, plannedEndDate, actualEndDate, productionStatusId)
        OUTPUT INSERTED.Id
        VALUES (?, ?, ?, ?, ?, ?, ?)
        """,
        product_id, order_item_id, fakedata.plan_quantities[plan_index],
        fakedata.plan_start_dates[plan_index], fakedata.plan_end_dates[plan_index],
        actual_end_date, production_status_id,
    )
    plan_ids.append(cursor.fetchval())

for schedule_index in range(len(fakedata.schedule_work_dates)):
    cursor.execute(
        "INSERT INTO productionSchedule (productionPlanId, employeeId, workDate, plannedHours, workedHours) VALUES (?, ?, ?, ?, ?)",
        plan_ids[fakedata.schedule_plan_indexes[schedule_index]],
        employee_ids[fakedata.schedule_employee_indexes[schedule_index]],
        fakedata.schedule_work_dates[schedule_index],
        fakedata.planned_hours[schedule_index],
        fakedata.worked_hours[schedule_index],
    )

for complaint_index in range(1000):
    verdict = fakedata.complaint_verdicts[complaint_index]
    if verdict is None:
        complaint_status_id = random.choice((1, 2))
    elif "odrzucona" in verdict.lower():
        complaint_status_id = 4
    else:
        complaint_status_id = 3
    cursor.execute(
        "INSERT INTO complaints (orderItemId, reportDate, reason, complaintStatusId, verdict) VALUES (?, ?, ?, ?, ?)",
        first_order_item_ids[complaint_index], fakedata.complaint_dates[complaint_index],
        fakedata.complaint_reasons[complaint_index], complaint_status_id, verdict,
    )
connect.commit()
cursor.close()
connect.close()