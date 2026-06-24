from dbconnection import Database


class Dbtransactions:

    def _fetch_one(self, query, params=()):
        with Database().cursor() as (_, db):
            db.execute(query, params)
            return db.fetchone()

    def _fetch_all(self, query, params=()):
        with Database().cursor() as (_, db):
            db.execute(query, params)
            return db.fetchall()

    def _execute_write(self, query, params=(), return_lastrowid=False):
        with Database().cursor() as (con, db):
            try:
                db.execute(query, params)
                lastrowid = db.lastrowid
                con.commit()
                if return_lastrowid:
                    return lastrowid
                return True
            except Exception:
                con.rollback()
                raise

    def _normalize_discount(self, discount):
        discount_value = abs(float(discount)) if discount else 0
        return min(discount_value, 100)

    def _calculate_price_breakdown(self, price, discount):
        price_value = float(price) if price else 0
        discount_value = self._normalize_discount(discount)
        final_price = max(price_value - (price_value * discount_value / 100), 0)
        return round(price_value, 2), round(discount_value, 2), round(final_price, 2)

    # ==================== USER MANAGEMENT ====================

    def registerUser(self, name, email, phone, gender, age, pincode, address, password, user_type='user'):
        query = """
        INSERT INTO users(name, email, phone, gender, age, pincode, address, password, user_type)
        VALUES(%s, %s, %s, %s, %s, %s, %s, %s, %s)
        """
        return self._execute_write(
            query,
            (name, email, phone, gender, age, pincode, address, password, user_type),
            return_lastrowid=True,
        )

    def validateLogin(self, email, password, user_type):
        query = """
        SELECT id, name, user_type FROM users
        WHERE email = %s AND password = %s AND user_type = %s
        """
        row = self._fetch_one(query, (email, password, user_type))
        if row:
            return {"id": row[0], "name": row[1], "user_type": row[2]}
        return None

    def checkEmailExists(self, email):
        return self._fetch_one("SELECT 1 FROM users WHERE email = %s LIMIT 1", (email,)) is not None

    def checkPhoneExists(self, phone):
        return self._fetch_one("SELECT 1 FROM users WHERE phone = %s LIMIT 1", (phone,)) is not None

    def getUserById(self, user_id):
        row = self._fetch_one(
            "SELECT id, name, email, phone, address FROM users WHERE id = %s",
            (user_id,),
        )
        if row:
            return {"id": row[0], "name": row[1], "email": row[2], "phone": row[3], "address": row[4]}
        return None

    # ==================== CATEGORY MANAGEMENT ====================

    def addCategory(self, category_name):
        try:
            self._execute_write("INSERT INTO categories(category_name) VALUES(%s)", (category_name,))
            return True
        except Exception:
            return False

    def getAllCategories(self):
        rows = self._fetch_all("SELECT id, category_name, created_at FROM categories ORDER BY category_name")
        return [
            {
                "id": row[0],
                "category_name": row[1],
                "created_at": row[2],
            }
            for row in rows
        ]

    def deleteCategory(self, category_id):
        self._execute_write("DELETE FROM categories WHERE id = %s", (category_id,))

    # ==================== DRUG MANAGEMENT ====================

    def addDrug(self, drug_name, category_id, price, discount, available_stock):
        price_value = abs(float(price))
        discount_value = self._normalize_discount(discount)
        query = """
        INSERT INTO drugs(drug_name, category_id, price, discount, available_stock)
        VALUES(%s, %s, %s, %s, %s)
        """
        return self._execute_write(
            query,
            (drug_name, category_id, price_value, discount_value, available_stock),
            return_lastrowid=True,
        )

    def getAllDrugs(self, category_filter=None, search=None, sort=None):
        query = """
        SELECT d.id, d.drug_name, c.category_name, d.price, d.discount,
               d.available_stock, d.last_updated, c.id as category_id
        FROM drugs d
        JOIN categories c ON d.category_id = c.id
        WHERE 1=1
        """
        params = []

        if category_filter and category_filter != 'All Categories':
            query += " AND c.category_name = %s"
            params.append(category_filter)

        if search:
            query += " AND d.drug_name LIKE %s"
            params.append(f"%{search}%")

        if sort == 'A-Z':
            query += " ORDER BY d.drug_name ASC"
        elif sort == 'Z-A':
            query += " ORDER BY d.drug_name DESC"
        elif sort == 'Price Low to High':
            query += " ORDER BY (d.price - (d.price * d.discount/100)) ASC"
        elif sort == 'Price High to Low':
            query += " ORDER BY (d.price - (d.price * d.discount/100)) DESC"
        else:
            query += " ORDER BY d.id DESC"

        rows = self._fetch_all(query, tuple(params))
        drugs = []
        for row in rows:
            price_value, discount_value, final_price = self._calculate_price_breakdown(row[3], row[4])
            drugs.append({
                "id": row[0],
                "drug_name": row[1],
                "category": row[2],
                "category_id": row[7],
                "price": price_value,
                "discount": discount_value,
                "final_price": final_price,
                "available_stock": row[5],
                "last_updated": row[6],
            })
        return drugs

    def updateDrug(self, drug_id, price, discount, available_stock):
        query = """
        UPDATE drugs
        SET price = %s, discount = %s, available_stock = %s, last_updated = NOW()
        WHERE id = %s
        """
        self._execute_write(
            query,
            (abs(float(price)), self._normalize_discount(discount), available_stock, drug_id),
        )

    def deleteDrug(self, drug_id):
        self._execute_write("DELETE FROM drugs WHERE id = %s", (drug_id,))

    def getLowStockDrugs(self, threshold=10):
        query = """
        SELECT d.id, d.drug_name, d.available_stock, d.last_updated
        FROM drugs d
        WHERE d.available_stock < %s
        ORDER BY d.available_stock ASC
        """
        rows = self._fetch_all(query, (threshold,))
        return [
            {
                "id": row[0],
                "drug_name": row[1],
                "available_stock": row[2],
                "last_updated": row[3],
            }
            for row in rows
        ]

    # ==================== CART MANAGEMENT ====================

    def addToCart(self, user_id, drug_id, quantity):
        with Database().cursor() as (con, db):
            try:
                db.execute(
                    "SELECT id, quantity FROM cart WHERE user_id = %s AND drug_id = %s",
                    (user_id, drug_id),
                )
                existing = db.fetchone()

                if existing:
                    db.execute("UPDATE cart SET quantity = quantity + %s WHERE id = %s", (quantity, existing[0]))
                else:
                    db.execute(
                        "INSERT INTO cart(user_id, drug_id, quantity) VALUES(%s, %s, %s)",
                        (user_id, drug_id, quantity),
                    )

                con.commit()
            except Exception:
                con.rollback()
                raise

    def getCart(self, user_id):
        query = """
        SELECT c.id, c.drug_id, d.drug_name, cat.category_name, c.quantity,
               d.price, d.discount
        FROM cart c
        JOIN drugs d ON c.drug_id = d.id
        JOIN categories cat ON d.category_id = cat.id
        WHERE c.user_id = %s
        """
        rows = self._fetch_all(query, (user_id,))
        cart_items = []
        total = 0

        for row in rows:
            quantity = row[4] if row[4] else 0
            price_value, discount_value, final_price = self._calculate_price_breakdown(row[5], row[6])
            item_total = round(final_price * quantity, 2)
            total += item_total

            cart_items.append({
                "cart_id": row[0],
                "drug_id": row[1],
                "drug_name": row[2],
                "category": row[3],
                "quantity": quantity,
                "price": price_value,
                "discount": discount_value,
                "final_price": final_price,
                "item_total": item_total,
            })

        return cart_items, round(total, 2)

    def removeFromCart(self, cart_id):
        self._execute_write("DELETE FROM cart WHERE id = %s", (cart_id,))

    def updateCartQuantity(self, cart_id, quantity):
        self._execute_write("UPDATE cart SET quantity = %s WHERE id = %s", (quantity, cart_id))

    def clearCart(self, user_id):
        self._execute_write("DELETE FROM cart WHERE user_id = %s", (user_id,))

    # ==================== ORDER MANAGEMENT ====================

    def placeOrder(self, user_id):
        with Database().cursor() as (con, db):
            try:
                db.execute(
                    """
                    SELECT c.id, c.drug_id, d.drug_name, cat.category_name, c.quantity,
                           d.price, d.discount, d.available_stock
                    FROM cart c
                    JOIN drugs d ON c.drug_id = d.id
                    JOIN categories cat ON d.category_id = cat.id
                    WHERE c.user_id = %s
                    """,
                    (user_id,),
                )
                rows = db.fetchall()

                if not rows:
                    return False

                cart_items = []
                for row in rows:
                    quantity = row[4] if row[4] else 0
                    if quantity <= 0 or row[7] < quantity:
                        con.rollback()
                        return False

                    _, _, final_price = self._calculate_price_breakdown(row[5], row[6])
                    cart_items.append({
                        "drug_id": row[1],
                        "quantity": quantity,
                        "final_price": final_price,
                        "item_total": round(final_price * quantity, 2),
                    })

                for item in cart_items:
                    db.execute(
                        """
                        INSERT INTO orders(user_id, drug_id, quantity, price, total_amount, status)
                        VALUES(%s, %s, %s, %s, %s, 'Order Placed')
                        """,
                        (user_id, item["drug_id"], item["quantity"], item["final_price"], item["item_total"]),
                    )
                    db.execute(
                        """
                        UPDATE drugs
                        SET available_stock = available_stock - %s
                        WHERE id = %s AND available_stock >= %s
                        """,
                        (item["quantity"], item["drug_id"], item["quantity"]),
                    )
                    if db.rowcount == 0:
                        con.rollback()
                        return False

                db.execute("DELETE FROM cart WHERE user_id = %s", (user_id,))
                con.commit()
                return True
            except Exception:
                con.rollback()
                raise

    def getUserOrders(self, user_id):
        query = """
        SELECT o.id, d.drug_name, c.category_name, o.quantity, o.price, o.total_amount,
               o.order_date, o.status
        FROM orders o
        JOIN drugs d ON o.drug_id = d.id
        JOIN categories c ON d.category_id = c.id
        WHERE o.user_id = %s
        ORDER BY o.order_date DESC
        """
        rows = self._fetch_all(query, (user_id,))
        return [
            {
                "id": row[0],
                "drug_name": row[1],
                "category": row[2],
                "quantity": row[3],
                "price": float(row[4]),
                "total_amount": float(row[5]),
                "order_date": row[6],
                "status": row[7],
            }
            for row in rows
        ]

    def getAllOrders(self):
        query = """
        SELECT o.id, u.name, u.email, u.phone, u.address, d.drug_name, c.category_name,
               o.quantity, o.price, o.total_amount, o.order_date, o.status
        FROM orders o
        JOIN users u ON o.user_id = u.id
        JOIN drugs d ON o.drug_id = d.id
        JOIN categories c ON d.category_id = c.id
        ORDER BY o.order_date DESC
        """
        rows = self._fetch_all(query)
        return [
            {
                "id": row[0],
                "user_name": row[1],
                "user_email": row[2],
                "user_phone": row[3],
                "user_address": row[4],
                "drug_name": row[5],
                "category": row[6],
                "quantity": row[7],
                "price": float(row[8]),
                "total_amount": float(row[9]),
                "order_date": row[10],
                "status": row[11],
            }
            for row in rows
        ]

    def updateOrderStatus(self, order_id, status):
        self._execute_write("UPDATE orders SET status = %s WHERE id = %s", (status, order_id))

    # ==================== STATISTICS ====================

    def getDashboardStats(self):
        with Database().cursor() as (_, db):
            db.execute("SELECT COUNT(*) FROM users WHERE user_type = 'user'")
            total_users = db.fetchone()[0]

            db.execute("SELECT COUNT(*) FROM categories")
            total_categories = db.fetchone()[0]

            db.execute("SELECT COUNT(*) FROM drugs")
            total_drugs = db.fetchone()[0]

            db.execute("SELECT COUNT(*) FROM orders")
            total_orders = db.fetchone()[0]

            db.execute("SELECT SUM(total_amount) FROM orders")
            total_revenue = db.fetchone()[0] or 0

        return {
            "total_users": total_users,
            "total_categories": total_categories,
            "total_drugs": total_drugs,
            "total_orders": total_orders,
            "total_revenue": float(total_revenue),
        }
