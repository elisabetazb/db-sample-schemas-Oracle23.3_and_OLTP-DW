-- =====================================================================
-- ec_verify.sql
-- Verificarea instalarii. Apelat la final din ec_install.sql si
-- ec_refresh_data.sql; se poate rula si singur, oricand, ca SYSTEM.
-- =====================================================================

SET FEEDBACK OFF
PROMPT
PROMPT ****** Verificare 1: coloana RANDURI trebuie sa fie egala cu ASTEPTAT
SELECT 'COUNTIES' tabel, COUNT(*) randuri, 16 asteptat FROM ec_oltp.counties
UNION ALL SELECT 'LOCATIONS',   COUNT(*),   80 FROM ec_oltp.locations
UNION ALL SELECT 'CUSTOMERS',   COUNT(*),  142 FROM ec_oltp.customers
UNION ALL SELECT 'CATEGORY',    COUNT(*),   10 FROM ec_oltp.category
UNION ALL SELECT 'SUBCATEGORY', COUNT(*),   94 FROM ec_oltp.subcategory
UNION ALL SELECT 'PRODUCTS',    COUNT(*),  265 FROM ec_oltp.products
UNION ALL SELECT 'CHANNELS',    COUNT(*),    3 FROM ec_oltp.channels
UNION ALL SELECT 'ORDERS',      COUNT(*),  600 FROM ec_oltp.orders
UNION ALL SELECT 'ORDER_ITEMS', COUNT(*), 2250 FROM ec_oltp.order_items;

PROMPT ****** Verificare 2: valoarea totala a vanzarilor trebuie sa fie 8675423.12
SELECT SUM(quantity * price) AS valoare_totala FROM ec_oltp.order_items;

PROMPT ****** Verificare 3: tabelele originale trebuie sa fie READ ONLY = YES
SELECT table_name, read_only FROM dba_tables
 WHERE owner = 'EC_OLTP'
   AND table_name IN ('COUNTIES','LOCATIONS','CUSTOMERS','CATEGORY','SUBCATEGORY',
                      'PRODUCTS','CHANNELS','ORDERS','ORDER_ITEMS')
 ORDER BY table_name;

PROMPT ****** Verificare 4: drepturile utilizatorilor
SELECT grantee, privilege FROM dba_sys_privs
 WHERE grantee IN ('EC_OLTP', 'EC_DW') ORDER BY grantee, privilege;
SELECT grantee, privilege, schema FROM dba_schema_privs WHERE grantee = 'EC_DW';
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee = 'EC_DW';
SET FEEDBACK ON
