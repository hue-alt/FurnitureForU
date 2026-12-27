from faker import Faker
from datetime import date, timedelta

fake = Faker("pl_PL")

#1 - klienci
customer_types = [fake.random_element(("Prywatny", "Firma")) for _ in range(1000)]
first_names = [fake.first_name() if customer_type == "Prywatny" else None for customer_type in customer_types]
middle_names = [fake.first_name() if customer_type == "Prywatny" and fake.boolean(25) else None for customer_type in customer_types]
last_names = [fake.last_name() if customer_type == "Prywatny" else None for customer_type in customer_types]
company_names = [fake.company() if customer_type == "Firma" else None for customer_type in customer_types]
nip_numbers = [fake.nip() if customer_type == "Firma" else None for customer_type in customer_types]
phone_numbers = [fake.unique.phone_number() for _ in range(1000)]
emails = [fake.unique.email() for _ in range(1000)]
cities = [fake.city() for _ in range(1000)]
postal_codes = [fake.postcode() for _ in range(1000)]
streets = [fake.street_address() for _ in range(1000)]

#2 - pracownicy
positions_pool = ("Stolarz", "Tapicer", "Lakiernik", "Montażysta", "Magazynier", "Projektant mebli", "Kierownik produkcji", "Obsługa klienta", "Kierowca")
absence_reasons_pool = ("Urlop wypoczynkowy", "Zwolnienie lekarskie", "Urlop na żądanie", "Urlop okolicznościowy", "Opieka nad dzieckiem", "Szkolenie BHP")
employee_positions = [fake.random_element(positions_pool) for _ in range(1000)]
employee_first_names = [fake.first_name() for _ in range(1000)]
employee_middle_names = [fake.first_name() if fake.boolean(25) else None for _ in range(1000)]
employee_last_names = [fake.last_name() for _ in range(1000)]
employee_phone_numbers = [fake.unique.phone_number() for _ in range(1000)]
employee_emails = [fake.unique.email() for _ in range(1000)]
employee_hourly_rates = [fake.random_int(min=20, max=100) for _ in range(1000)]
employee_max_daily_hours = [fake.random_int(min=4, max=12) for _ in range(1000)]
is_employed = [fake.boolean(90) for _ in range(1000)]
absence_employee_indexes = []
absence_start_dates = []
absence_end_dates = []
absence_reasons = [fake.random_element(absence_reasons_pool) for _ in range(1000)]
employee_absences = {}
for _ in range(1000):
    employee_index = fake.random_int(min=0, max=999)
    if employee_index not in employee_absences:
        employee_absences[employee_index] = []
    existing_absences = employee_absences[employee_index]
    while True:
        start_date = fake.date_between(date(2026, 1, 1), date(2027, 11, 30))
        end_date = start_date + timedelta(days=fake.random_int(min=1, max=30))
        overlaps = False
        for old_start_date, old_end_date in existing_absences:
            if start_date <= old_end_date and end_date >= old_start_date:
                overlaps = True
                break
        if not overlaps:
            existing_absences.append((start_date, end_date))
            absence_employee_indexes.append(employee_index)
            absence_start_dates.append(start_date)
            absence_end_dates.append(end_date)
            break

#3 - meble
categories = ["Salon", "Sypialnia", "Jadalnia i kuchnia", "Biuro", "Przedpokój", "Łazienka"]
subcategories_pool = {
    "Salon": ("Sofy i narożniki", "Fotele", "Stoliki kawowe", "Szafki RTV"),
    "Sypialnia": ("Łóżka", "Szafy ubraniowe", "Komody", "Szafki nocne"),
    "Jadalnia i kuchnia": ("Stoły jadalniane", "Krzesła", "Hokery", "Szafki kuchenne"),
    "Biuro": ("Biurka", "Fotele biurowe", "Regały biurowe", "Kontenerki"),
    "Przedpokój": ("Szafki na buty", "Wieszaki", "Ławki do przedpokoju"),
    "Łazienka": ("Szafki pod umywalkę", "Słupki łazienkowe", "Lustra z szafką"),
}
subcategories = [subcategory for category_subcategories in subcategories_pool.values() for subcategory in category_subcategories]
subcategory_category_indexes = [category_index for category_index, category_subcategories in enumerate(subcategories_pool.values()) for _ in category_subcategories]
product_subcategory_indexes = [fake.random_int(min=0, max=len(subcategories) - 1) for _ in range(1000)]
furniture_materials = ("Dąb", "Sosna", "Buk", "Orzech", "Jesion", "Biel", "Antracyt", "Kaszmir")
furniture_models = ("Oslo", "Kraków", "Nord", "Vega", "Luka", "Tatra", "Vistula", "Mila", "Silesia", "Bałtyk")
furniture_names = [f"{subcategories[subcategory_index]} {fake.random_element(furniture_models)} {fake.random_element(furniture_materials)} {product_number + 1}" for product_number, subcategory_index in enumerate(product_subcategory_indexes)]
product_prices = [fake.pyfloat(right_digits=2, min_value=100, max_value=12000) for _ in range(1000)]
production_hours = [fake.pyfloat(right_digits=2, min_value=1.5, max_value=80) for _ in range(1000)]
stock_quantities = [fake.random_int(min=0, max=80) for _ in range(1000)]
reserved_counts = [fake.random_int(min=0, max=min(30, stock_quantity)) for stock_quantity in stock_quantities]
min_product_counts = [fake.random_int(min=0, max=20) for _ in range(1000)]
products_available = [fake.boolean(90) for _ in range(1000)]

#4 - rabaty i zamówienia
discount_names_pool = ("Rabat stałego klienta", "Promocja sezonowa", "Zamówienie hurtowe", "Wyprzedaż kolekcji", "Rabat weekendowy", "Pakiet firmowy")
discount_types = [f"{fake.random_element(discount_names_pool)} #{discount_number + 1}" for discount_number in range(1000)]
discount_min_amounts = [fake.pyfloat(right_digits=2, min_value=0, max_value=5000) for _ in range(1000)]
discount_percents = [fake.pyfloat(right_digits=2, min_value=2, max_value=35) for _ in range(1000)]
discounts_active = [fake.boolean(80) for _ in range(1000)]
order_dates = [fake.date_between(date(2026, 1, 1), date(2027, 10, 31)) for _ in range(1000)]
estimated_deliveries = [order_date + timedelta(days=fake.random_int(min=3, max=30)) if fake.boolean(85) else None for order_date in order_dates]
extra_services = [fake.boolean(35) for _ in range(1000)]
extra_service_prices = [fake.pyfloat(right_digits=2, min_value=50, max_value=500) if has_extra_service else 0 for has_extra_service in extra_services]
item_quantities = [fake.random_int(min=1, max=10) for _ in range(1000)]
item_prices = [fake.pyfloat(right_digits=2, min_value=100, max_value=12000) for _ in range(1000)]

#5 - płatności i wysyłka
payment_amounts = [fake.pyfloat(right_digits=2, min_value=100, max_value=25000) for _ in range(1000)]
payment_dates = [order_date + timedelta(days=fake.random_int(min=0, max=5)) if fake.boolean(90) else None for order_date in order_dates]
shipping_addresses = [fake.address().replace("\n", ", ") for _ in range(1000)]
shipping_costs = [fake.pyfloat(right_digits=2, min_value=0, max_value=350) for _ in range(1000)]
ship_dates = [order_dates[order_index] + timedelta(days=fake.random_int(min=28, max=35)) if payment_dates[order_index] is not None and fake.boolean(80) else None for order_index in range(1000)]
delivery_dates = [ship_date + timedelta(days=fake.random_int(min=1, max=7)) if ship_date is not None and fake.boolean(75) else None for ship_date in ship_dates]

#6 - produkcja
plan_quantities = [fake.random_int(min=1, max=20) for _ in range(1000)]
plan_start_dates = [order_date + timedelta(days=fake.random_int(min=1, max=7)) for order_date in order_dates]
plan_end_dates = [plan_start_date + timedelta(days=fake.random_int(min=2, max=20)) for plan_start_date in plan_start_dates]
plan_actual_end_dates = [max(plan_start_date, plan_end_date + timedelta(days=fake.random_int(min=-2, max=5))) for plan_start_date, plan_end_date in zip(plan_start_dates, plan_end_dates)]
schedule_plan_indexes = []
schedule_employee_indexes = []
schedule_work_dates = []
planned_hours = []
worked_hours = []
active_employees = [employee_index for employee_index in range(1000) if is_employed[employee_index]]
daily_employee_hours = {}
used_schedule_keys = set()
for plan_index in range(1000):
    plan_start_date = plan_start_dates[plan_index]
    plan_end_date = plan_end_dates[plan_index]
    workdays = [
        plan_start_date + timedelta(days=d)
        for d in range((plan_end_date - plan_start_date).days + 1)
        if (plan_start_date + timedelta(days=d)).weekday() < 5
    ]
    while True:
        employee_index = fake.random_element(active_employees)
        work_date = fake.random_element(workdays)
        on_leave = False
        for absence_start, absence_end in employee_absences.get(employee_index, ()):
            if absence_start <= work_date <= absence_end:
                on_leave = True
                break
        if on_leave:
            continue
        if (plan_index, employee_index, work_date) in used_schedule_keys:
            continue
        hours_planned = fake.pyfloat(right_digits=2, min_value=1, max_value=min(8, employee_max_daily_hours[employee_index]))
        current_daily_hours = daily_employee_hours.get((employee_index, work_date), 0)
        if current_daily_hours + hours_planned > employee_max_daily_hours[employee_index]:
            continue
        used_schedule_keys.add((plan_index, employee_index, work_date))
        daily_employee_hours[(employee_index, work_date)] = current_daily_hours + hours_planned
        schedule_plan_indexes.append(plan_index)
        schedule_employee_indexes.append(employee_index)
        schedule_work_dates.append(work_date)
        planned_hours.append(hours_planned)
        worked_hours.append(fake.pyfloat(right_digits=2, min_value=0, max_value=hours_planned) if fake.boolean(70) else None)
        break

#7 - reklamacje
complaint_reasons_pool = ("Uszkodzenie w transporcie", "Brak elementów montażowych", "Zarysowanie powierzchni", "Wada tapicerki", "Niezgodny wymiar lub kolor", "Chwiejna konstrukcja")
complaint_verdicts_pool = ("Wymiana produktu na nowy", "Dosłanie brakujących części", "Naprawa gwarancyjna", "Zwrot części kosztów", "Pełny zwrot środków", "Reklamacja odrzucona")
complaint_reasons = [fake.random_element(complaint_reasons_pool) for _ in range(1000)]
complaint_verdicts = [fake.random_element(complaint_verdicts_pool) if fake.boolean(75) else None for _ in range(1000)]
complaint_dates = [(delivery_dates[order_index] if delivery_dates[order_index] is not None else order_dates[order_index]) + timedelta(days=fake.random_int(min=1, max=15)) for order_index in range(1000)]