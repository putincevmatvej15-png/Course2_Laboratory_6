INSERT INTO categories (name) VALUES ('Холодные напитки') ON CONFLICT (name) DO NOTHING;
