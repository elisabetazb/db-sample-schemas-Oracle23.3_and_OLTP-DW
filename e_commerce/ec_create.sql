-- =====================================================================
-- ec_create.sql
-- Schema EC_OLTP (E-Commerce, OLTP): tabelele, constrangerile si comentariile.
-- Apelat din ec_install.sql si ec_refresh_data.sql (CURRENT_SCHEMA = EC_OLTP).
-- Sterge intai cele 9 tabele originale, daca exista; copiile NN_
-- create in exercitii nu sunt atinse.
-- =====================================================================

PROMPT ****** Stergere tabele originale EC_OLTP (daca exista)
DROP TABLE IF EXISTS order_items CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS orders      CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS channels    CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS products    CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS subcategory CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS category    CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS customers   CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS locations   CASCADE CONSTRAINTS PURGE;
DROP TABLE IF EXISTS counties    CASCADE CONSTRAINTS PURGE;

PROMPT ****** Creare tabele EC_OLTP

-- ---------------------------------------------------------------------
-- COUNTIES - judetele
-- ---------------------------------------------------------------------
CREATE TABLE counties (
    county_id    NUMBER(5)          CONSTRAINT counties_pk PRIMARY KEY,
    county_code  VARCHAR2(2 BYTE)   NOT NULL CONSTRAINT counties_code_uk UNIQUE,
    county_name  VARCHAR2(64 BYTE)  NOT NULL CONSTRAINT counties_name_uk UNIQUE,
    CONSTRAINT chk_county_code_len CHECK (LENGTH(county_code) BETWEEN 1 AND 3)
);

COMMENT ON TABLE  counties             IS 'Judetele Romaniei in care se afla clientii. Nivelul cel mai inalt al ierarhiei geografice: judet - localitate - client.';
COMMENT ON COLUMN counties.county_id   IS 'Cheia primara a judetului.';
COMMENT ON COLUMN counties.county_code IS 'Indicativul judetului (de exemplu SV, IS, B). Unic.';
COMMENT ON COLUMN counties.county_name IS 'Numele judetului. Unic.';

-- ---------------------------------------------------------------------
-- LOCATIONS - localitatile
-- ---------------------------------------------------------------------
CREATE TABLE locations (
    location_id    NUMBER(11)          CONSTRAINT locations_pk PRIMARY KEY,
    location_name  VARCHAR2(100 BYTE)  NOT NULL,
    county_id      NUMBER(11)          NOT NULL,
    zip_code       VARCHAR2(10 BYTE),
    longitude      NUMBER(19,16),
    latitude       NUMBER(19,16),
    CONSTRAINT fk_loc_county FOREIGN KEY (county_id) REFERENCES counties (county_id),
    CONSTRAINT chk_latitude  CHECK (latitude  BETWEEN -90  AND 90),
    CONSTRAINT chk_longitude CHECK (longitude BETWEEN -180 AND 180)
);

COMMENT ON TABLE  locations               IS 'Localitatile (orase, sectoare) in care locuiesc clientii. Fiecare localitate apartine unui judet.';
COMMENT ON COLUMN locations.location_id   IS 'Cheia primara a localitatii (codul judetului x 1000 + numar de ordine).';
COMMENT ON COLUMN locations.location_name IS 'Numele localitatii.';
COMMENT ON COLUMN locations.county_id     IS 'Judetul localitatii. Cheie externa catre COUNTIES.';
COMMENT ON COLUMN locations.zip_code      IS 'Codul postal.';
COMMENT ON COLUMN locations.longitude     IS 'Longitudinea, in grade zecimale (est).';
COMMENT ON COLUMN locations.latitude      IS 'Latitudinea, in grade zecimale (nord).';

-- ---------------------------------------------------------------------
-- CUSTOMERS - clientii
-- ---------------------------------------------------------------------
CREATE TABLE customers (
    customer_id  NUMBER(11)          CONSTRAINT customers_pk PRIMARY KEY,
    first_name   VARCHAR2(100 BYTE)  NOT NULL,
    last_name    VARCHAR2(100 BYTE)  NOT NULL,
    phone        VARCHAR2(20 BYTE),
    email        VARCHAR2(100 BYTE)  CONSTRAINT customers_email_uk UNIQUE,
    location_id  NUMBER(11),
    address      VARCHAR2(200 BYTE),
    CONSTRAINT fk_cust_loc       FOREIGN KEY (location_id) REFERENCES locations (location_id),
    CONSTRAINT chk_email_format  CHECK (INSTR(email, '@') > 1)
);

COMMENT ON TABLE  customers             IS 'Clientii magazinului online. Sursa dimensiunii Client din depozitul de date.';
COMMENT ON COLUMN customers.customer_id IS 'Cheia primara a clientului.';
COMMENT ON COLUMN customers.first_name  IS 'Prenumele clientului.';
COMMENT ON COLUMN customers.last_name   IS 'Numele de familie al clientului.';
COMMENT ON COLUMN customers.phone       IS 'Numarul de telefon.';
COMMENT ON COLUMN customers.email       IS 'Adresa de e-mail. Unica; trebuie sa contina @.';
COMMENT ON COLUMN customers.location_id IS 'Localitatea clientului. Cheie externa catre LOCATIONS.';
COMMENT ON COLUMN customers.address     IS 'Strada si numarul.';

-- ---------------------------------------------------------------------
-- CATEGORY - categoriile de produse
-- ---------------------------------------------------------------------
CREATE TABLE category (
    category_id     NUMBER(11)          CONSTRAINT category_pk PRIMARY KEY,
    category_title  VARCHAR2(100 BYTE)  NOT NULL CONSTRAINT uq_category_title UNIQUE,
    visible         NUMBER(1) DEFAULT 1 NOT NULL
);

COMMENT ON TABLE  category                IS 'Categoriile de produse. Nivelul cel mai inalt al ierarhiei produselor: categorie - subcategorie - produs.';
COMMENT ON COLUMN category.category_id    IS 'Cheia primara a categoriei.';
COMMENT ON COLUMN category.category_title IS 'Denumirea categoriei. Unica.';
COMMENT ON COLUMN category.visible        IS 'Afisarea in magazin: 1 = vizibila, 0 = ascunsa.';

-- ---------------------------------------------------------------------
-- SUBCATEGORY - subcategoriile de produse
-- ---------------------------------------------------------------------
CREATE TABLE subcategory (
    subcategory_id     NUMBER(11)          CONSTRAINT subcategory_pk PRIMARY KEY,
    subcategory_title  VARCHAR2(100 BYTE)  NOT NULL CONSTRAINT uq_subcat_name UNIQUE,
    visible            NUMBER(1) DEFAULT 1 NOT NULL,
    category_id        NUMBER(11),
    CONSTRAINT fk_cat_id FOREIGN KEY (category_id) REFERENCES category (category_id)
);

COMMENT ON TABLE  subcategory                   IS 'Subcategoriile de produse. Unele subcategorii nu au produse (intentionat, pentru exemplele cu jonctiuni externe).';
COMMENT ON COLUMN subcategory.subcategory_id    IS 'Cheia primara a subcategoriei.';
COMMENT ON COLUMN subcategory.subcategory_title IS 'Denumirea subcategoriei. Unica.';
COMMENT ON COLUMN subcategory.visible           IS 'Afisarea in magazin: 1 = vizibila, 0 = ascunsa.';
COMMENT ON COLUMN subcategory.category_id       IS 'Categoria parinte. Cheie externa catre CATEGORY.';

-- ---------------------------------------------------------------------
-- PRODUCTS - produsele
-- ---------------------------------------------------------------------
CREATE TABLE products (
    product_id      NUMBER(11)           CONSTRAINT products_pk PRIMARY KEY,
    name            VARCHAR2(100 BYTE)   NOT NULL CONSTRAINT uq_product_name UNIQUE,
    price           NUMBER(10,2)         NOT NULL,
    description     VARCHAR2(1500 BYTE),
    subcategory_id  NUMBER(11),
    CONSTRAINT fk_subcat_id        FOREIGN KEY (subcategory_id) REFERENCES subcategory (subcategory_id),
    CONSTRAINT chk_price_positive  CHECK (price >= 0)
);

COMMENT ON TABLE  products                IS 'Catalogul de produse IT vandute de magazin. Sursa dimensiunii Produs din depozitul de date.';
COMMENT ON COLUMN products.product_id     IS 'Cheia primara a produsului.';
COMMENT ON COLUMN products.name           IS 'Denumirea comerciala a produsului. Unica.';
COMMENT ON COLUMN products.price          IS 'Pretul de lista curent, in lei, fara reducere.';
COMMENT ON COLUMN products.description    IS 'Descrierea scurta a produsului.';
COMMENT ON COLUMN products.subcategory_id IS 'Subcategoria produsului. Cheie externa catre SUBCATEGORY.';

-- ---------------------------------------------------------------------
-- CHANNELS - canalele de vanzare
-- ---------------------------------------------------------------------
CREATE TABLE channels (
    channel_id  NUMBER(5)          CONSTRAINT channels_pk PRIMARY KEY,
    name        VARCHAR2(50 BYTE)  NOT NULL CONSTRAINT channels_name_uk UNIQUE
);

COMMENT ON TABLE  channels            IS 'Canalele prin care se plaseaza comenzile (online, magazin fizic, telefonic). Sursa dimensiunii Canal.';
COMMENT ON COLUMN channels.channel_id IS 'Cheia primara a canalului.';
COMMENT ON COLUMN channels.name       IS 'Denumirea canalului. Unica.';

-- ---------------------------------------------------------------------
-- ORDERS - comenzile (antetul comenzii)
-- ---------------------------------------------------------------------
CREATE TABLE orders (
    order_id     NUMBER(11)         CONSTRAINT orders_pk PRIMARY KEY,
    order_date   DATE               NOT NULL,
    customer_id  NUMBER(11)         NOT NULL,
    channel_id   NUMBER(5),
    status       VARCHAR2(20 BYTE)  NOT NULL,
    CONSTRAINT fk_order_cust     FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    CONSTRAINT fk_order_channel  FOREIGN KEY (channel_id)  REFERENCES channels (channel_id),
    CONSTRAINT chk_status_valid  CHECK (status IN ('NEW', 'PROCESSING', 'SHIPPED', 'CANCELLED'))
);

COMMENT ON TABLE  orders             IS 'Comenzile clientilor (antetul). Fiecare comanda are una sau mai multe linii in ORDER_ITEMS.';
COMMENT ON COLUMN orders.order_id    IS 'Cheia primara a comenzii.';
COMMENT ON COLUMN orders.order_date  IS 'Data plasarii comenzii. Sursa dimensiunii Timp.';
COMMENT ON COLUMN orders.customer_id IS 'Clientul care a plasat comanda. Cheie externa catre CUSTOMERS.';
COMMENT ON COLUMN orders.channel_id  IS 'Canalul prin care s-a plasat comanda. Cheie externa catre CHANNELS.';
COMMENT ON COLUMN orders.status      IS 'Starea comenzii: NEW, PROCESSING, SHIPPED sau CANCELLED.';

-- ---------------------------------------------------------------------
-- ORDER_ITEMS - liniile comenzilor
-- ---------------------------------------------------------------------
CREATE TABLE order_items (
    order_id    NUMBER(11)    NOT NULL,
    product_id  NUMBER(11)    NOT NULL,
    quantity    NUMBER(5)     NOT NULL,
    price       NUMBER(10,2)  NOT NULL,
    CONSTRAINT pk_order_items           PRIMARY KEY (order_id, product_id),
    CONSTRAINT fk_items_order           FOREIGN KEY (order_id)   REFERENCES orders (order_id),
    CONSTRAINT fk_items_product         FOREIGN KEY (product_id) REFERENCES products (product_id),
    CONSTRAINT chk_quantity_positive    CHECK (quantity > 0),
    CONSTRAINT chk_item_price_positive  CHECK (price >= 0)
);

COMMENT ON TABLE  order_items            IS 'Liniile comenzilor: ce produse, in ce cantitate si la ce pret. Sursa tabelului de fapte Vanzari (granularitate: o linie de comanda).';
COMMENT ON COLUMN order_items.order_id   IS 'Comanda. Parte din cheia primara; cheie externa catre ORDERS.';
COMMENT ON COLUMN order_items.product_id IS 'Produsul comandat. Parte din cheia primara; cheie externa catre PRODUCTS.';
COMMENT ON COLUMN order_items.quantity   IS 'Numarul de bucati comandate (mai mare decat 0).';
COMMENT ON COLUMN order_items.price      IS 'Pretul unitar de vanzare la data comenzii, in lei. Valoarea liniei = QUANTITY x PRICE.';
