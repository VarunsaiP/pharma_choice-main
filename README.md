# Pharma Choice

Pharma Choice is a Flask-based pharmacy management and ordering application. It supports two roles:

- `admin`: manage categories, medicines, stock, and order status
- `user`: browse medicines, add items to cart, place orders, and view order history

The project includes a seeded database, dashboard APIs, cart and checkout flow, and basic session-based authentication.

## Features

- User registration and login
- Separate admin and user dashboards
- Category management
- Medicine inventory management
- Search, filter, and sorting for medicines
- Cart management with quantity updates
- Order placement with stock reduction
- Order history for users
- Order management for admins
- Dashboard statistics for total users, categories, drugs, orders, and revenue
- SQLite support by default, with optional MySQL support through environment variables

## Tech Stack

- Python
- Flask
- SQLite by default
- MySQL Connector for optional MySQL backend
- HTML, CSS, JavaScript

## Project Structure

```text
pharma_choice-main/
|-- app.py
|-- dbconnection.py
|-- dbtransaction.py
|-- schema.sql
|-- pharma_choice_saved.db
|-- static/
|   |-- css/
|   |   `-- style.css
|   |-- js/
|   |   |-- session_fetch.js
|   |   `-- validations.js
|   `-- payment-qr.png
`-- templates/
    |-- index.html
    |-- login.html
    |-- register.html
    |-- admin_dashboard.html
    |-- add_category.html
    |-- view_category.html
    |-- add_drug.html
    |-- view_drugs.html
    |-- user_dashboard.html
    |-- user_view_drugs.html
    |-- cart.html
    |-- my_orders.html
    `-- view_orders.html
```

## Main Modules

- `app.py`: Flask routes, role-based access control, session handling, dashboard endpoints, cart flow, checkout flow
- `dbconnection.py`: database backend abstraction with SQLite default and optional MySQL support
- `dbtransaction.py`: data access layer for users, categories, medicines, cart, orders, and dashboard statistics
- `schema.sql`: schema and seed data for users, categories, and medicines

## User Roles

### Admin

- Login as admin
- Add and delete categories
- Add, update, and delete medicines
- View all customer orders
- Update order status
- Monitor low-stock medicines and dashboard stats

### User

- Register and login
- Browse medicines by category
- Search and sort medicines
- Add medicines to cart
- Update or remove cart items
- Place orders
- View order history

## Database Backends

This project is designed to run with:

- `SQLite` by default
- `MySQL` when configured through environment variables

If no backend is configured, the app automatically uses the local SQLite file:

- `pharma_choice_saved.db`

## Setup

### 1. Create and activate a virtual environment

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
```

### 2. Install dependencies

```powershell
pip install flask mysql-connector-python qrcode pillow
```

Notes:

- `mysql-connector-python` is only needed if you want to use MySQL
- `qrcode` and `pillow` are needed for the dynamic payment QR endpoint

### 3. Run the application

```powershell
python app.py
```

The app starts on:

- `http://127.0.0.1:5001`

## Environment Variables

The application supports these optional environment variables:

```text
DB_BACKEND=sqlite
SQLITE_PATH=pharma_choice_saved.db

DB_BACKEND=mysql
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=
DB_NAME=pharma_choice_saved
DB_CONNECTION_TIMEOUT=2
```

The code also accepts the same keys prefixed with `PHARMA_`, for example:

```text
PHARMA_DB_BACKEND=mysql
PHARMA_DB_HOST=localhost
```

## Seeded Login Credentials

The schema seeds two demo accounts:

### Admin

- Email: `admin@gmail.com`
- Password: `admin@6874`

### User

- Email: `user@gmail.com`
- Password: `user@1234`

## Default Data

The project comes with:

- seeded categories such as Tablet, Capsule, Syrup, Injection, Ointment, Cream, Drops, Inhaler, Powder, and Gel
- seeded medicines across those categories
- sample SQLite database files already included in the repository

## Important Routes

### Public

- `/`
- `/register`
- `/login`
- `/logout`

### Admin

- `/admin/dashboard`
- `/admin/addcategory`
- `/admin/viewcategory`
- `/admin/adddrug`
- `/admin/viewdrugs`
- `/admin/vieworders`

### User

- `/user/dashboard`
- `/user/drugs`
- `/user/cart`
- `/user/checkout`
- `/user/myorders`

### APIs

- `/api/drugs/count`
- `/api/orders/count`
- `/api/cart/count`
- `/user/cart/data`

## How Ordering Works

1. The user adds medicines to the cart.
2. Cart totals are calculated using the discounted medicine price.
3. On checkout, the app validates quantity against stock.
4. Order rows are created for each cart item.
5. Medicine stock is reduced.
6. The cart is cleared after a successful order.

## Notes and Limitations

- Authentication is session-based
- Passwords are currently stored in plain text in the seeded schema and login flow
- The Flask secret key is hard-coded in `app.py`
- SQLite is the default local development backend
- MySQL support is implemented, but the included sample database is SQLite

## Use Cases

- Academic mini project
- Pharmacy inventory demo
- Full-stack Flask practice project
- Admin and user workflow demonstration

## Future Improvements

- Hash passwords before storing them
- Move secrets to environment variables
- Add unit and integration tests
- Add requirements file
- Add pagination for large medicine catalogs
- Improve validation and error handling
- Add real payment gateway integration

## Repository

GitHub repository:

- `https://github.com/VarunsaiP/pharma_choice-main`
