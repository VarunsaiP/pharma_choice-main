CREATE DATABASE IF NOT EXISTS pharma_choice_db;
USE pharma_choice_db;

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL UNIQUE,
    gender VARCHAR(20) NOT NULL,
    age INT NOT NULL,
    pincode VARCHAR(10) NOT NULL,
    address TEXT NOT NULL,
    password VARCHAR(255) NOT NULL,
    user_type ENUM('admin', 'user') NOT NULL DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS drugs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    drug_name VARCHAR(150) NOT NULL,
    category_id INT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    discount DECIMAL(5, 2) NOT NULL DEFAULT 0,
    available_stock INT NOT NULL DEFAULT 0,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_drugs_category FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS cart (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    drug_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_cart_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_cart_drug FOREIGN KEY (drug_id) REFERENCES drugs(id) ON DELETE CASCADE,
    CONSTRAINT uq_cart_user_drug UNIQUE (user_id, drug_id)
);

CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    drug_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'Order Placed',
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_orders_drug FOREIGN KEY (drug_id) REFERENCES drugs(id) ON DELETE CASCADE
);

INSERT INTO users (name, email, phone, gender, age, pincode, address, password, user_type)
SELECT 'Admin', 'admin@gmail.com', '9876543210', 'Other', 30, '000000', 'Admin Office', 'admin@6874', 'admin'
WHERE NOT EXISTS (
    SELECT 1 FROM users WHERE email = 'admin@gmail.com'
);

INSERT INTO users (name, email, phone, gender, age, pincode, address, password, user_type)
SELECT 'User', 'user@gmail.com', '9876543211', 'Other', 25, '111111', 'User Address', 'user@1234', 'user'
WHERE NOT EXISTS (
    SELECT 1 FROM users WHERE email = 'user@gmail.com'
);

INSERT INTO categories (category_name)
SELECT 'Tablet' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE category_name = 'Tablet');
INSERT INTO categories (category_name)
SELECT 'Capsule' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE category_name = 'Capsule');
INSERT INTO categories (category_name)
SELECT 'Syrup' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE category_name = 'Syrup');
INSERT INTO categories (category_name)
SELECT 'Injection' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE category_name = 'Injection');
INSERT INTO categories (category_name)
SELECT 'Ointment' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE category_name = 'Ointment');
INSERT INTO categories (category_name)
SELECT 'Cream' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE category_name = 'Cream');
INSERT INTO categories (category_name)
SELECT 'Drops' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE category_name = 'Drops');
INSERT INTO categories (category_name)
SELECT 'Inhaler' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE category_name = 'Inhaler');
INSERT INTO categories (category_name)
SELECT 'Powder' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE category_name = 'Powder');
INSERT INTO categories (category_name)
SELECT 'Gel' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE category_name = 'Gel');

INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Paracetamol 500mg', id, 25.00, 5.00, 100 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Paracetamol 500mg');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Azithromycin 250mg', id, 120.00, 10.00, 60 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Azithromycin 250mg');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Cetirizine 10mg', id, 35.00, 0.00, 80 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Cetirizine 10mg');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Pantoprazole 40mg', id, 95.00, 8.00, 50 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Pantoprazole 40mg');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Amoxicillin 500mg', id, 140.00, 12.00, 70 FROM categories
WHERE category_name = 'Capsule'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Amoxicillin 500mg');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Omeprazole 20mg', id, 85.00, 6.00, 65 FROM categories
WHERE category_name = 'Capsule'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Omeprazole 20mg');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Vitamin E Capsule', id, 110.00, 7.00, 40 FROM categories
WHERE category_name = 'Capsule'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Vitamin E Capsule');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Cough Relief Syrup', id, 75.00, 5.00, 55 FROM categories
WHERE category_name = 'Syrup'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Cough Relief Syrup');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Liver Tonic Syrup', id, 145.00, 10.00, 35 FROM categories
WHERE category_name = 'Syrup'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Liver Tonic Syrup');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Iron Plus Syrup', id, 98.00, 4.00, 45 FROM categories
WHERE category_name = 'Syrup'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Iron Plus Syrup');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Ceftriaxone Injection', id, 220.00, 15.00, 25 FROM categories
WHERE category_name = 'Injection'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Ceftriaxone Injection');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Vitamin B12 Injection', id, 180.00, 9.00, 30 FROM categories
WHERE category_name = 'Injection'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Vitamin B12 Injection');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Pain Relief Ointment', id, 65.00, 5.00, 75 FROM categories
WHERE category_name = 'Ointment'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Pain Relief Ointment');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Antifungal Ointment', id, 88.00, 6.00, 50 FROM categories
WHERE category_name = 'Ointment'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Antifungal Ointment');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Burn Heal Cream', id, 90.00, 8.00, 40 FROM categories
WHERE category_name = 'Cream'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Burn Heal Cream');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Moisturizing Cream', id, 130.00, 10.00, 35 FROM categories
WHERE category_name = 'Cream'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Moisturizing Cream');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Eye Drops', id, 55.00, 3.00, 60 FROM categories
WHERE category_name = 'Drops'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Eye Drops');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Nasal Drops', id, 45.00, 2.00, 65 FROM categories
WHERE category_name = 'Drops'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Nasal Drops');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Asthma Inhaler', id, 280.00, 14.00, 20 FROM categories
WHERE category_name = 'Inhaler'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Asthma Inhaler');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Protein Powder', id, 350.00, 12.00, 18 FROM categories
WHERE category_name = 'Powder'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Protein Powder');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Pain Relief Gel', id, 72.00, 5.00, 48 FROM categories
WHERE category_name = 'Gel'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Pain Relief Gel');

INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Paracetamol', id, 22.00, 5.00, 120 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Paracetamol');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Metformin', id, 58.00, 6.00, 90 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Metformin');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Amlodipine', id, 65.00, 8.00, 85 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Amlodipine');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Pantoprazole', id, 92.00, 7.00, 75 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Pantoprazole');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Cetirizine', id, 32.00, 4.00, 100 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Cetirizine');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Atorvastatin', id, 110.00, 10.00, 70 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Atorvastatin');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Azithromycin', id, 118.00, 10.00, 65 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Azithromycin');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Amoxicillin', id, 135.00, 9.00, 68 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Amoxicillin');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Dolo 650', id, 30.00, 5.00, 130 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Dolo 650');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Telmisartan', id, 140.00, 11.00, 55 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Telmisartan');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Losartan', id, 98.00, 8.00, 60 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Losartan');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Levocetirizine', id, 42.00, 5.00, 88 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Levocetirizine');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Omeprazole', id, 84.00, 6.00, 72 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Omeprazole');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Ondansetron', id, 76.00, 7.00, 58 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Ondansetron');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Glimepiride', id, 68.00, 6.00, 66 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Glimepiride');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Ciprofloxacin', id, 125.00, 9.00, 52 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Ciprofloxacin');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Ofloxacin', id, 115.00, 8.00, 54 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Ofloxacin');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Cefixime', id, 145.00, 10.00, 50 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Cefixime');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Diclofenac', id, 52.00, 5.00, 80 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Diclofenac');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Aceclofenac', id, 64.00, 5.00, 78 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Aceclofenac');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Ibuprofen', id, 40.00, 4.00, 95 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Ibuprofen');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Levothyroxine', id, 88.00, 7.00, 64 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Levothyroxine');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Montelukast', id, 82.00, 6.00, 74 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Montelukast');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Metoprolol', id, 90.00, 8.00, 62 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Metoprolol');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Atenolol', id, 72.00, 6.00, 68 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Atenolol');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Ecosprin (Aspirin)', id, 38.00, 4.00, 92 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Ecosprin (Aspirin)');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Clopidogrel', id, 155.00, 10.00, 46 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Clopidogrel');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Alprazolam', id, 96.00, 7.00, 44 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Alprazolam');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Vitamin D3 (Cholecalciferol)', id, 165.00, 9.00, 56 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Vitamin D3 (Cholecalciferol)');
INSERT INTO drugs (drug_name, category_id, price, discount, available_stock)
SELECT 'Multivitamin Tablets', id, 125.00, 8.00, 69 FROM categories
WHERE category_name = 'Tablet'
AND NOT EXISTS (SELECT 1 FROM drugs WHERE drug_name = 'Multivitamin Tablets');
