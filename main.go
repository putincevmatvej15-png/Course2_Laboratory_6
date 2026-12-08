package main

import (
	"database/sql"
	"fmt"
	"log"
	"os"

	_ "github.com/lib/pq"
)

func printQueryResult(db *sql.DB, title, query string) error {
	fmt.Printf("--- %s ---\n", title)
	rows, err := db.Query(query)
	if err != nil {
		return err
	}
	defer rows.Close()

	cols, err := rows.Columns()
	if err != nil {
		return err
	}
	for i, c := range cols {
		if i > 0 {
			fmt.Print("\t")
		}
		fmt.Print(c)
	}
	fmt.Println()

	vals := make([]interface{}, len(cols))
	ptrs := make([]interface{}, len(cols))
	for i := range vals {
		ptrs[i] = &vals[i]
	}

	count := 0
	for rows.Next() {
		if err := rows.Scan(ptrs...); err != nil {
			return err
		}
		for i, v := range vals {
			if i > 0 {
				fmt.Print("\t")
			}
			if v == nil {
				fmt.Print("NULL")
			} else if b, ok := v.([]byte); ok {
				fmt.Print(string(b))
			} else {
				fmt.Print(v)
			}
		}
		fmt.Println()
		count++
	}
	if count == 0 {
		fmt.Println("Нет данных.")
	}
	fmt.Println("---------------------------------\n")
	return rows.Err()
}

// readSQLFile читает SQL-запрос из файла
func readSQLFile(path string) (string, error) {
	data, err := os.ReadFile(path)
	if err != nil {
		return "", fmt.Errorf("не удалось прочитать файл %s: %w", path, err)
	}
	return string(data), nil
}

type Query struct {
	Title string
	File  string
}

func main() {
	connStr := "host=localhost port=5432 user=postgres password=postgres dbname=coffee_shop sslmode=disable"
	db, err := sql.Open("postgres", connStr)
	if err != nil {
		log.Fatal(err)
	}
	defer db.Close()

	if err := db.Ping(); err != nil {
		log.Fatalf("Не удалось подключиться к БД: %v", err)
	}
	fmt.Println("Успешное подключение к БД: coffee_shop\n")

	queries := []Query{
		{"Список таблиц в БД", "queries/01_tables.sql"},
		{"1. Меню с категориями (INNER JOIN)", "queries/02_menu_with_categories.sql"},
		{"2. Доступные позиции до 300 руб. (WHERE)", "queries/03_available_under_300.sql"},
		{"3. Состав заказов (Multi-JOIN)", "queries/04_order_details.sql"},
		{"4. Невостребованные блюда (LEFT JOIN)", "queries/05_unordered_dishes.sql"},
		{"5. Выручка по категориям (SUM + GROUP BY)", "queries/06_revenue_by_category.sql"},
		{"6. Постоянные клиенты > 700 руб. (HAVING)", "queries/07_loyal_customers.sql"},
		{"7. Средний чек выданных заказов (SUBQUERY + AVG)", "queries/08_avg_check.sql"},
	}

	for _, q := range queries {
		sqlText, err := readSQLFile(q.File)
		if err != nil {
			log.Fatal(err)
		}
		if err := printQueryResult(db, q.Title, sqlText); err != nil {
			log.Fatalf("Ошибка запроса %s: %v", q.Title, err)
		}
	}

	// Запросы 8–10 в одной транзакции
	tx, err := db.Begin()
	if err != nil {
		log.Fatal(err)
	}

	files := []string{
		"queries/09_insert_category.sql",
		"queries/10_update_order_status.sql",
		"queries/11_delete_empty_cancelled.sql",
	}
	for _, f := range files {
		sqlText, err := readSQLFile(f)
		if err != nil {
			tx.Rollback()
			log.Fatal(err)
		}
		if _, err := tx.Exec(sqlText); err != nil {
			tx.Rollback()
			log.Fatalf("Ошибка выполнения %s: %v", f, err)
		}
	}

	if err := tx.Commit(); err != nil {
		log.Fatal(err)
	}
	fmt.Println("Запросы 8–10 (INSERT / UPDATE / DELETE) успешно выполнены в транзакции.")
}
