# Лабораторная работа №6. Базы данных

**Тема:** Базы данных «Заказы кофейни» (PostgreSQL + C++ / Go)

---

## Состав проекта

| Файл | Описание |
|------|----------|
| `schema.sql` | Скрипт создания схемы БД и заполнения тестовыми данными |
| `queries/01_tables.sql` | Список таблиц в схеме `public` |
| `queries/02_menu_with_categories.sql` | Запрос 1 — INNER JOIN: позиции меню с категориями |
| `queries/03_available_under_300.sql` | Запрос 2 — WHERE: доступные позиции до 300 руб. |
| `queries/04_order_details.sql` | Запрос 3 — Multi-JOIN: полный состав заказов |
| `queries/05_unordered_dishes.sql` | Запрос 4 — LEFT JOIN: невостребованные блюда |
| `queries/06_revenue_by_category.sql` | Запрос 5 — SUM + GROUP BY: выручка по категориям |
| `queries/07_loyal_customers.sql` | Запрос 6 — HAVING: постоянные клиенты > 700 руб. |
| `queries/08_avg_check.sql` | Запрос 7 — SUBQUERY + AVG: средний чек выданных заказов |
| `queries/09_insert_category.sql` | Запрос 8 — INSERT: добавление категории |
| `queries/10_update_order_status.sql` | Запрос 9 — UPDATE: изменение статуса заказа |
| `queries/11_delete_empty_cancelled.sql` | Запрос 10 — DELETE: удаление пустых отменённых заказов |
| `main.cpp` | Программа на C++ (libpqxx), читает SQL из `queries/` |
| `main.go` | Программа на Go (database/sql + lib/pq), читает SQL из `queries/` |
| `go.mod` | Модуль Go и зависимость `github.com/lib/pq` |
| `Makefile` | Сборка C++-версии |
| `README.md` | Этот файл |

**Важно:** все SQL-запросы хранятся в отдельных файлах папки `queries/`. Программа только читает файл, выполняет запрос и выводит результат. Чтобы изменить запрос, достаточно отредактировать соответствующий `.sql`-файл — перекомпиляция не требуется.

---

## Предметная область

База данных **«Заказы кофейни»** (`coffee_shop`) приведена к третьей нормальной форме (3НФ) и состоит из пяти связанных таблиц:

| Таблица | Назначение |
|---------|-----------|
| `categories` | Категории меню («Кофе», «Чай», «Десерты», «Выпечка») |
| `dishes` | Позиции меню (напитки и блюда) с ценой и флагом доступности |
| `customers` | Клиенты кофейни с бонусными баллами |
| `orders` | Заказы клиентов со статусом и датой |
| `order_items` | Позиции заказа (связь M:N между `orders` и `dishes`) |


---

## Реализованные запросы

| № | Назначение | SQL-конструкции | Файл |
|---|-----------|-----------------|------|
| — | Список таблиц в БД | `information_schema` | `01_tables.sql` |
| 1 | Позиции меню с категориями | INNER JOIN, ORDER BY | `02_menu_with_categories.sql` |
| 2 | Доступные позиции до 300 руб. | JOIN, WHERE, ORDER BY DESC | `03_available_under_300.sql` |
| 3 | Полный состав заказов | Multi-JOIN (4 таблицы) | `04_order_details.sql` |
| 4 | Невостребованные блюда | LEFT JOIN, IS NULL | `05_unordered_dishes.sql` |
| 5 | Выручка по категориям | SUM, GROUP BY, COALESCE | `06_revenue_by_category.sql` |
| 6 | Постоянные клиенты > 700 руб. | HAVING, COUNT(DISTINCT) | `07_loyal_customers.sql` |
| 7 | Средний чек выданных заказов | Подзапрос, AVG, ROUND | `08_avg_check.sql` |
| 8 | Добавление категории | INSERT ... ON CONFLICT | `09_insert_category.sql` |
| 9 | Изменение статуса заказа | UPDATE ... WHERE | `10_update_order_status.sql` |
| 10 | Удаление пустых отменённых заказов | DELETE, NOT IN (подзапрос) | `11_delete_empty_cancelled.sql` |

Запросы 8–10 выполняются в одной транзакции.

---


