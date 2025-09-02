-- Active: 1756309807518@@127.0.0.1@3306@toufique

SHOW TABLES;

CREATE TABLE SubscriptionPlan (
    plan_id INT PRIMARY KEY AUTO_INCREMENT,
    plan_name VARCHAR(50),
    price DECIMAL(10, 2),
    duration INT,
    features TEXT
);

CREATE TABLE Vendor (
    vendor_id INT PRIMARY KEY AUTO_INCREMENT,
    business_name VARCHAR(100),
    contact_person VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    address TEXT,
    subscription_plan_id INT,
    FOREIGN KEY (subscription_plan_id) REFERENCES SubscriptionPlan (plan_id)
);

CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL,
    description TEXT
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    vendor_id INT,
    product_name VARCHAR(150) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    stock_quantity INT NOT NULL,
    status ENUM('active', 'inactive'),
    FOREIGN KEY (vendor_id) REFERENCES Vendor (vendor_id)
);

CREATE TABLE ProductCategory (
    product_id INT,
    category_id INT,
    PRIMARY KEY (product_id, category_id),
    FOREIGN KEY (product_id) REFERENCES Product (product_id),
    FOREIGN KEY (category_id) REFERENCES Category (category_id)
);

INSERT INTO
    Vendor (
        business_name,
        contact_person,
        email,
        phone,
        business_address,
        subscription_id
    )
VALUES (
        'SmartTech Ltd.',
        'Rahim Khan',
        'rahim@smarttech.com',
        '017XXXXXXXX',
        'Dhaka, Bangladesh',
        (
            SELECT subscription_id
            FROM SubscriptionPlan
            WHERE
                plan_name = 'Basic'
        )
    );

INSERT INTO
    Product (
        vendor_id,
        product_name,
        description,
        price,
        stock_quantity,
        status
    )
VALUES (
        (
            SELECT vendor_id
            FROM Vendor
            WHERE
                business_name = 'SmartTech Ltd.'
        ),
        'Laptop',
        'High-performance laptop',
        75000,
        10,
        'active'
    );

-- Assign category Electronics
INSERT INTO
    ProductCategory (product_id, category_id)
VALUES (
        (
            SELECT product_id
            FROM Product
            WHERE
                product_name = 'Laptop'
        ),
        (
            SELECT category_id
            FROM Category
            WHERE
                category_name = 'Electronics'
        )
    );

UPDATE Product SET stock_quantity = 15 WHERE product_name = 'Laptop';

DELETE FROM Customer WHERE email = 'oldcustomer@gmail.com';

SELECT v.business_name, s.plan_name, s.price
FROM Vendor v
    JOIN SubscriptionPlan s ON v.subscription_id = s.subscription_id;

SELECT p.product_name, p.price, p.stock_quantity
FROM
    Product p
    JOIN ProductCategory pc ON p.product_id = pc.product_id
    JOIN Category c ON pc.category_id = c.category_id
WHERE
    c.category_name = 'Electronics';

SELECT o.order_id, o.order_date, o.total_amount, o.status
FROM `Order` o
    JOIN Customer c ON o.customer_id = c.customer_id
WHERE
    c.name = 'Karim Uddin';

SELECT method, amount, status FROM Payment WHERE order_id = 1;

SELECT p.product_name, SUM(oi.quantity) AS total_sold
FROM OrderItem oi
    JOIN Product p ON oi.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY total_sold DESC
LIMIT 5;

SELECT v.business_name, SUM(oi.subtotal) AS total_sales
FROM
    OrderItem oi
    JOIN Product p ON oi.product_id = p.product_id
    JOIN Vendor v ON p.vendor_id = v.vendor_id
GROUP BY
    v.vendor_id,
    v.business_name;

SELECT c.name, c.email
FROM Customer c
    LEFT JOIN `Order` o ON c.customer_id = o.customer_id
WHERE
    o.order_id IS NULL;

SELECT COUNT(*) AS active_products
FROM Product
WHERE
    status = 'active';

SELECT v.business_name, v.contact_person, v.email
FROM Vendor v
    JOIN SubscriptionPlan s ON v.subscription_id = s.subscription_id
WHERE
    s.plan_name = 'Enterprise';

SELECT c.name, AVG(o.total_amount) AS avg_order
FROM Customer c
    JOIN `Order` o ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.name;

SELECT c.name, COUNT(DISTINCT v.vendor_id) AS vendor_count
FROM
    Customer c
    JOIN `Order` o ON c.customer_id = o.customer_id
    JOIN OrderItem oi ON o.order_id = oi.order_id
    JOIN Product p ON oi.product_id = p.product_id
    JOIN Vendor v ON p.vendor_id = v.vendor_id
GROUP BY
    c.customer_id,
    c.name
HAVING
    COUNT(DISTINCT v.vendor_id) > 1;