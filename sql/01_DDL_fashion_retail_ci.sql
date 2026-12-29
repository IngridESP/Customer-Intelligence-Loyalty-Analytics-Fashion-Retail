-- =====================================================================
-- Customer Intelligence & Loyalty Analytics — Fashion Retail
-- FASE 1 · DDL (MySQL 8)
-- Tablas: stores, store_targets, customers, products,
--         transactions, transaction_items, returns
-- Campañas (campaigns / campaign_responses) en pausa
-- =====================================================================

CREATE SCHEMA IF NOT EXISTS fashion_retail_ci;
USE fashion_retail_ci;

-- ===== STORES =====
CREATE TABLE IF NOT EXISTS stores (
    store_id      INT AUTO_INCREMENT PRIMARY KEY,
    store_name    VARCHAR(100) NOT NULL,
    city          VARCHAR(50)  NOT NULL,
    country       VARCHAR(50)  NOT NULL DEFAULT 'Spain',
    store_type    VARCHAR(20)  NOT NULL
                  CHECK (store_type IN ('flagship','boutique','corner','outlet','online')),
    opening_date  DATE NOT NULL,
    size_sqm      DECIMAL(7,2) NULL          -- la tienda online no tiene m²
);

-- ===== STORE_TARGETS =====
-- Un objetivo por tienda y mes. target_month siempre día 1 (ej. '2025-03-01').
-- target_units es orientativo -> admite NULL.
CREATE TABLE IF NOT EXISTS store_targets (
    target_id       INT AUTO_INCREMENT PRIMARY KEY,
    store_id        INT NOT NULL,
    target_month    DATE NOT NULL,
    target_revenue  DECIMAL(12,2) NOT NULL CHECK (target_revenue > 0),
    target_units    INT NULL CHECK (target_units > 0),
    CONSTRAINT uq_store_month UNIQUE (store_id, target_month),
    CONSTRAINT chk_first_day  CHECK (DAY(target_month) = 1),
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ===== CUSTOMERS =====
CREATE TABLE IF NOT EXISTS customers (
    customer_id          INT AUTO_INCREMENT PRIMARY KEY,
    first_name           VARCHAR(50) NOT NULL,
    last_name            VARCHAR(50) NOT NULL,
    gender               VARCHAR(10) CHECK (gender IN ('F','M','Other')),
    birth_date           DATE,               -- la edad se calcula, no se guarda
    city                 VARCHAR(50),
    country              VARCHAR(50) DEFAULT 'Spain',
    registration_date    DATE NOT NULL,
    loyalty_tier         VARCHAR(10) NOT NULL DEFAULT 'Bronze'
                         CHECK (loyalty_tier IN ('Bronze','Silver','Gold','VIP')),
    acquisition_channel  VARCHAR(20)
                         CHECK (acquisition_channel IN ('store','online','event','referral')),
    email_opt_in         BOOLEAN NOT NULL DEFAULT FALSE,
    preferred_store_id   INT NULL,
    FOREIGN KEY (preferred_store_id) REFERENCES stores(store_id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- ===== PRODUCTS =====
CREATE TABLE IF NOT EXISTS products (
    product_id    INT AUTO_INCREMENT PRIMARY KEY,
    product_name  VARCHAR(100) NOT NULL,
    category      VARCHAR(30) NOT NULL
                  CHECK (category IN ('bags','shoes','ready-to-wear','accessories','fragrances')),
    subcategory   VARCHAR(50),
    unit_cost     DECIMAL(10,2) NOT NULL CHECK (unit_cost > 0),
    unit_price    DECIMAL(10,2) NOT NULL,
    brand_line    VARCHAR(20) CHECK (brand_line IN ('main','diffusion','exclusive')),
    season        VARCHAR(10),               -- 'SS25', 'FW25'...
    CONSTRAINT chk_margin CHECK (unit_price > unit_cost)
);

-- ===== TRANSACTIONS =====
-- RESTRICT: nunca se pierde histórico de ventas al borrar cliente/tienda.
CREATE TABLE IF NOT EXISTS transactions (
    transaction_id    INT AUTO_INCREMENT PRIMARY KEY,
    customer_id       INT NOT NULL,
    store_id          INT NOT NULL,
    transaction_date  DATE NOT NULL,
    total_amount      DECIMAL(10,2) NOT NULL CHECK (total_amount >= 0),
    discount_applied  DECIMAL(10,2) NOT NULL DEFAULT 0,
    payment_method    VARCHAR(20) CHECK (payment_method IN ('card','cash','gift_card','bizum')),
    channel           VARCHAR(20) NOT NULL CHECK (channel IN ('in-store','online','phone')),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- ===== TRANSACTION_ITEMS =====
-- CASCADE: una línea no existe sin su ticket.
CREATE TABLE IF NOT EXISTS transaction_items (
    item_id         INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id  INT NOT NULL,
    product_id      INT NOT NULL,
    quantity        INT NOT NULL CHECK (quantity > 0),
    unit_price      DECIMAL(10,2) NOT NULL,
    line_total      DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- ===== RETURNS =====
-- RESTRICT en todas las FK: un reembolso es un movimiento de dinero con vida propia.
-- days_since_purchase NO se guarda (dato derivado):
--   DATEDIFF(r.return_date, t.transaction_date) con JOIN a transactions.
CREATE TABLE IF NOT EXISTS returns (
    return_id          INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id     INT NOT NULL,
    customer_id        INT NOT NULL,
    product_id         INT NOT NULL,
    return_date        DATE NOT NULL,
    quantity_returned  INT NOT NULL CHECK (quantity_returned > 0),
    refund_amount      DECIMAL(10,2) NOT NULL CHECK (refund_amount > 0),
    return_reason      VARCHAR(20) NOT NULL
                       CHECK (return_reason IN ('size','defect','preference','gift','other')),
    return_channel     VARCHAR(20) NOT NULL
                       CHECK (return_channel IN ('in-store','online','courier')),
    refund_method      VARCHAR(20) NOT NULL
                       CHECK (refund_method IN ('original_payment','store_credit')),
    FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);
