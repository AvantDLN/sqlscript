CREATE TABLE partners (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    type TEXT NOT NULL,
    company_name TEXT NOT NULL UNIQUE,
    director TEXT,
    phone TEXT,
    email TEXT,
    legal_address TEXT,
    inn TEXT,
    rating REAL DEFAULT 0
);

CREATE TABLE products (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    article TEXT UNIQUE NOT NULL,
    type TEXT NOT NULL,
    name TEXT NOT NULL,
    min_partner_price REAL NOT NULL
);

CREATE TABLE sales_history (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    partner_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    sale_date TEXT NOT NULL,
    FOREIGN KEY (partner_id) REFERENCES partners(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id)
);

CREATE INDEX idx_sales_partner ON sales_history(partner_id);
CREATE INDEX idx_sales_product ON sales_history(product_id);

INSERT INTO partners (type, company_name, director, phone, email, legal_address, inn, rating) VALUES 
('ЗАО', 'База Строитель', 'Иванова Александра Ивановна', '493 123 45 67', 'aleksandraivanova@ml.ru', '652050, Кемерово', NULL, 0),
('ООО', 'Паркет 29', 'Петров Василий Петрович', '987 123 56 78', 'vppetrov@vl.ru', '164500, Архангельск', NULL, 0),
('ПАО', 'Стройсервис', 'Соловьев Андрей Николаевич', '812 223 32 00', 'ansolovev@st.ru', '188910, Ленинградская обл.', NULL, 0),
('ОАО', 'Ремонт и отделка', 'Воробьева Екатерина Валерьевна', '444 222 33 11', 'ekaterina.vorobyeva@ml.ru', '143960, Московская обл.', NULL, 0),
('ЗАО', 'МонтажПро', 'Степанов Степан Сергеевич', '912 888 33 33', 'stepanov@stepan.ru', '309500, Белгородская обл.', NULL, 0);

INSERT INTO products (article, type, name, min_partner_price) VALUES 
('87583...', 'Паркетная доска', 'Паркетная доска Ясень темный однополосная', 4456.90),
('88589...', 'Паркетная доска', 'Инженерная доска Дуб Французская елка', 7330.99),
('77502...', 'Ламинат', 'Ламинат Дуб дымчато-белый 33 класс 12 мм', 1799.33),
('70287...', 'Ламинат', 'Ламинат Дуб серый 32 класс 8 мм с фаской', 3890.41),
('50125...', 'Пробковое покрытие', 'Пробковое напольное клеевое покрытие 32', 5450.59);

INSERT INTO sales_history (partner_id, product_id, quantity, sale_date) VALUES 
((SELECT id FROM partners WHERE company_name = 'База Строитель'), (SELECT id FROM products WHERE name LIKE '%Ясень темный%'), 15500, '2023-03-23'),
((SELECT id FROM partners WHERE company_name = 'База Строитель'), (SELECT id FROM products WHERE name LIKE '%Дуб дымчато-белый%'), 12350, '2023-12-18'),
((SELECT id FROM partners WHERE company_name = 'База Строитель'), (SELECT id FROM products WHERE name LIKE '%Дуб серый%'), 37400, '2024-06-07'),
((SELECT id FROM partners WHERE company_name = 'Паркет 29'), (SELECT id FROM products WHERE name LIKE '%Дуб Французская%'), 35000, '2022-12-22'),
((SELECT id FROM partners WHERE company_name = 'Паркет 29'), (SELECT id FROM products WHERE name LIKE '%Пробковое%'), 1250, '2023-05-17'),
((SELECT id FROM partners WHERE company_name = 'Паркет 29'), (SELECT id FROM products WHERE name LIKE '%Дуб дымчато-белый%'), 1000, '2024-06-07'),
((SELECT id FROM partners WHERE company_name = 'Паркет 29'), (SELECT id FROM products WHERE name LIKE '%Ясень темный%'), 7550, '2024-07-01'),
((SELECT id FROM partners WHERE company_name = 'Стройсервис'), (SELECT id FROM products WHERE name LIKE '%Ясень темный%'), 7250, '2023-01-22'),
((SELECT id FROM partners WHERE company_name = 'Стройсервис'), (SELECT id FROM products WHERE name LIKE '%Дуб Французская%'), 2500, '2024-07-05'),
((SELECT id FROM partners WHERE company_name = 'Ремонт и отделка'), (SELECT id FROM products WHERE name LIKE '%Дуб серый%'), 59050, '2023-03-20'),
((SELECT id FROM partners WHERE company_name = 'Ремонт и отделка'), (SELECT id FROM products WHERE name LIKE '%Дуб дымчато-белый%'), 37200, '2024-03-12'),
((SELECT id FROM partners WHERE company_name = 'Ремонт и отделка'), (SELECT id FROM products WHERE name LIKE '%Пробковое%'), 4500, '2024-05-14'),
((SELECT id FROM partners WHERE company_name = 'МонтажПро'), (SELECT id FROM products WHERE name LIKE '%Дуб дымчато-белый%'), 50000, '2023-09-19'),
((SELECT id FROM partners WHERE company_name = 'МонтажПро'), (SELECT id FROM products WHERE name LIKE '%Дуб серый%'), 670000, '2023-11-10'),
((SELECT id FROM partners WHERE company_name = 'МонтажПро'), (SELECT id FROM products WHERE name LIKE '%Ясень темный%'), 35000, '2024-04-15'),
((SELECT id FROM partners WHERE company_name = 'МонтажПро'), (SELECT id FROM products WHERE name LIKE '%Дуб Французская%'), 25000, '2024-06-12');

SELECT 
    p.id,
    p.company_name,
    p.type,
    p.director,
    p.phone,
    p.email,
    COALESCE(SUM(sh.quantity), 0) AS total_sales,
    CASE 
        WHEN COALESCE(SUM(sh.quantity), 0) < 10000 THEN 0
        WHEN COALESCE(SUM(sh.quantity), 0) < 50000 THEN 5
        WHEN COALESCE(SUM(sh.quantity), 0) < 300000 THEN 10
        ELSE 15
    END AS discount_percent,
    COALESCE(SUM(sh.quantity), 0) / 1000 AS rating
FROM partners p
LEFT JOIN sales_history sh ON p.id = sh.partner_id
GROUP BY p.id
ORDER BY p.company_name;

SELECT 
    p.company_name AS partner,
    pr.name AS product_name,
    pr.type AS product_type,
    sh.quantity,
    sh.sale_date,
    (sh.quantity * pr.min_partner_price) AS total_amount
FROM sales_history sh
JOIN partners p ON sh.partner_id = p.id
JOIN products pr ON sh.product_id = pr.id
WHERE p.company_name = 'МонтажПро'
ORDER BY sh.sale_date DESC;