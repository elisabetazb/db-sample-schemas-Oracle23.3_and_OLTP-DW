-- =====================================================================
-- ec_uninstall.sql
-- Sterge definitiv EC_DW si EC_OLTP si tablespace-urile lor (cu fisierele de date).
-- ATENTIE: se pierd toate obiectele si datele, inclusiv cele create in exercitii.
-- Nu e necesar inainte de reinstalare: ec_install.sql reface singur totul.
-- Rulare: conectat ca SYSTEM la PDB: F5 (SQL Developer) sau @ec_uninstall.sql
-- =====================================================================

SET SERVEROUTPUT ON
PROMPT ****** Stergere EC_DW si EC_OLTP

DROP USER IF EXISTS ec_dw   CASCADE;
DROP USER IF EXISTS ec_oltp CASCADE;

DECLARE
  PROCEDURE drop_ts(p_name VARCHAR2) IS
    v_cnt NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_cnt FROM dba_tablespaces WHERE tablespace_name = p_name;
    IF v_cnt > 0 THEN
      EXECUTE IMMEDIATE 'DROP TABLESPACE ' || p_name || ' INCLUDING CONTENTS AND DATAFILES';
      DBMS_OUTPUT.PUT_LINE('Tablespace-ul ' || p_name || ' a fost sters.');
    END IF;
  END;
BEGIN
  drop_ts('EC_DW_DATA');
  drop_ts('EC_OLTP_DATA');
END;
/

PROMPT ****** Dezinstalarea s-a terminat.
