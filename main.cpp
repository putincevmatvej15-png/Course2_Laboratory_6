#include <iostream>
#include <pqxx/pqxx>
#include <string>
#include <fstream>
#include <sstream>
#include <stdexcept>

using namespace std;

void print_result(const pqxx::result& R, const string& title) {
    cout << "--- " << title << " ---\n";
    if (R.empty()) {
        cout << "Нет данных.\n\n";
        return;
    }

    for (int i = 0; i < R.columns(); ++i) {
        cout << R.column_name(i) << "\t";
    }
    cout << "\n";

    for (const auto& row : R) {
        for (const auto& field : row) {
            cout << (field.is_null() ? "NULL" : field.c_str()) << "\t";
        }
        cout << "\n";
    }
    cout << "---------------------------------\n\n";
}

// Чтение SQL-запроса из файла
std::string read_sql_file(const std::string& path) {
    std::ifstream file(path);
    if (!file.is_open()) {
        throw std::runtime_error("Не удалось открыть файл: " + path);
    }
    std::stringstream buffer;
    buffer << file.rdbuf();
    return buffer.str();
}

int main() {
    try {
        string conn_str = "dbname=coffee_shop user=postgres password=postgres host=localhost port=5432";
        pqxx::connection C(conn_str);

        if (!C.is_open()) {
            cerr << "Не удалось подключиться к базе данных.\n";
            return 1;
        }
        cout << "Успешное подключение к БД: " << C.dbname() << "\n\n";

        pqxx::work W(C);

        // Список таблиц в схеме public
        pqxx::result r_tables = W.exec(read_sql_file("queries/01_tables.sql"));
        print_result(r_tables, "Список таблиц в БД");

        // Запрос 1: INNER JOIN — все позиции меню с категориями
        pqxx::result r1 = W.exec(read_sql_file("queries/02_menu_with_categories.sql"));
        print_result(r1, "1. Меню с категориями (INNER JOIN)");

        // Запрос 2: WHERE + ORDER BY — доступные блюда до 300 руб.
        pqxx::result r2 = W.exec(read_sql_file("queries/03_available_under_300.sql"));
        print_result(r2, "2. Доступные позиции до 300 руб. (WHERE)");

        // Запрос 3: Multi-JOIN по 4 таблицам — полный состав заказов
        pqxx::result r3 = W.exec(read_sql_file("queries/04_order_details.sql"));
        print_result(r3, "3. Состав заказов (Multi-JOIN)");

        // Запрос 4: LEFT JOIN + IS NULL — блюда, которые ни разу не заказывали
        pqxx::result r4 = W.exec(read_sql_file("queries/05_unordered_dishes.sql"));
        print_result(r4, "4. Невостребованные блюда (LEFT JOIN)");

        // Запрос 5: Агрегатные функции SUM + GROUP BY — выручка по категориям
        pqxx::result r5 = W.exec(read_sql_file("queries/06_revenue_by_category.sql"));
        print_result(r5, "5. Выручка по категориям (SUM + GROUP BY)");

        // Запрос 6: GROUP BY + HAVING — клиенты с суммой заказов более 700 руб.
        pqxx::result r6 = W.exec(read_sql_file("queries/07_loyal_customers.sql"));
        print_result(r6, "6. Постоянные клиенты > 700 руб. (HAVING)");

        // Запрос 7: Подзапрос + AVG — средний чек по выданным заказам
        pqxx::result r7 = W.exec(read_sql_file("queries/08_avg_check.sql"));
        print_result(r7, "7. Средний чек выданных заказов (SUBQUERY + AVG)");

        // Запрос 8: INSERT — добавление новой категории
        cout << "--- 8. Добавление категории (INSERT) ---\n";
        W.exec(read_sql_file("queries/09_insert_category.sql"));
        cout << "Категория 'Холодные напитки' добавлена.\n\n";

        // Запрос 9: UPDATE — изменение статуса заказа
        cout << "--- 9. Обновление статуса заказа (UPDATE) ---\n";
        W.exec(read_sql_file("queries/10_update_order_status.sql"));
        cout << "Статус заказа #3 обновлён на 'выдан'.\n\n";

        // Запрос 10: DELETE + подзапрос — удаление пустых отменённых заказов
        cout << "--- 10. Удаление пустых отменённых заказов (DELETE) ---\n";
        W.exec(read_sql_file("queries/11_delete_empty_cancelled.sql"));
        cout << "Пустые отменённые заказы удалены.\n\n";

        W.commit();
        cout << "Все 10 запросов успешно выполнены и зафиксированы.\n";
    } catch (const exception& e) {
        cerr << "Ошибка: " << e.what() << "\n";
        return 1;
    }

    return 0;
}