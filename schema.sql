-- Схема базы данных «Заказы кофейни» для PostgreSQL (3НФ)

DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS dishes CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS categories CASCADE;

-- 1. Категории меню
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    name        VARCHAR(60) NOT NULL UNIQUE
);

-- 2. Позиции меню (блюда и напитки)
CREATE TABLE dishes (
    dish_id      SERIAL PRIMARY KEY,
    category_id  INT NOT NULL REFERENCES categories(category_id) ON DELETE RESTRICT,
    name         VARCHAR(100) NOT NULL,
    price        NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    is_available BOOLEAN NOT NULL DEFAULT TRUE
);

-- 3. Клиенты кофейни
CREATE TABLE customers (
    customer_id  SERIAL PRIMARY KEY,
    full_name    VARCHAR(100) NOT NULL,
    phone        VARCHAR(20) NOT NULL UNIQUE,
    bonus_points INT NOT NULL DEFAULT 0 CHECK (bonus_points >= 0)
);

-- 4. Заказы
CREATE TABLE orders (
    order_id    SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(customer_id) ON DELETE CASCADE,
    order_date  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status      VARCHAR(20) NOT NULL CHECK (status IN ('новый', 'готовится', 'выдан', 'отменён'))
);

-- 5. Позиции заказа (связь M:N между orders и dishes)
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id      INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    dish_id       INT NOT NULL REFERENCES dishes(dish_id) ON DELETE RESTRICT,
    quantity      INT NOT NULL CHECK (quantity > 0),
    UNIQUE (order_id, dish_id)
);

-- Заполнение тестовыми данными
INSERT INTO categories (name) VALUES
    ('Кофе'),
    ('Чай'),
    ('Десерты'),
    ('Выпечка');

INSERT INTO dishes (category_id, name, price, is_available) VALUES
    (1, 'Капучино 300 мл', 220.00, TRUE),
    (1, 'Латте 350 мл', 250.00, TRUE),
    (1, 'Эспрессо 60 мл', 150.00, TRUE),
    (2, 'Матча-латте', 290.00, TRUE),
    (3, 'Чизкейк Нью-Йорк', 340.00, TRUE),
    (4, 'Круассан с шоколадом', 190.00, TRUE),
    (3, 'Тирамису', 360.00, FALSE);

INSERT INTO customers (full_name, phone, bonus_points) VALUES
    ('Иванов Иван', '+79001112233', 120),
    ('Петрова Анна', '+79002223344', 350),
    ('Сидоров Алексей', '+79003334455', 40),
    ('Кузнецова Мария', '+79004445566', 0);

INSERT INTO orders (customer_id, order_date, status) VALUES
    (1, '2026-12-05 10:15:00', 'выдан'),
    (2, '2026-12-05 11:40:00', 'выдан'),
    (1, '2026-12-06 09:05:00', 'готовится'),
    (3, '2026-12-06 09:30:00', 'новый'),
    (4, '2026-12-06 09:45:00', 'отменён');

INSERT INTO order_items (order_id, dish_id, quantity) VALUES
    (1, 1, 2),
    (1, 5, 1),
    (2, 2, 2),
    (2, 5, 2),
    (2, 6, 1),
    (3, 4, 1),
    (3, 6, 2),
    (4, 3, 1);
