-- =====================================================================
-- ec_refresh_data.sql
-- Reface NUMAI cele 9 tabele originale din EC_OLTP (structura si datele),
-- de exemplu daca au fost sterse sau modificate din greseala.
--
-- NU sterge utilizatorii si NU atinge obiectele create in exercitii:
--   - copiile NN_ din EC_OLTP raman;
--   - tot ce e in EC_DW ramane;
--   - drepturile raman.
--
-- Rulare: conectat ca SYSTEM la PDB (de exemplu FREEPDB1), din acest folder:
--   SQL Developer: File > Open ec_refresh_data.sql, apoi F5 (Run Script).
--   SQLcl / SQL*Plus: @ec_refresh_data.sql
-- =====================================================================

SET ECHO OFF
SET VERIFY OFF
SET FEEDBACK OFF
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

PROMPT
PROMPT ****** Refacere tabele originale EC_OLTP (utilizatorii si obiectele create in exercitii raman)
PROMPT

DECLARE
  v_cnt NUMBER;
BEGIN
  IF SYS_CONTEXT('USERENV', 'CON_NAME') = 'CDB$ROOT' THEN
    RAISE_APPLICATION_ERROR(-20001,
      'Sunteti conectat la CDB$ROOT. Conectati-va la baza pluggable (de exemplu FREEPDB1) si rulati din nou.');
  END IF;
  SELECT COUNT(*) INTO v_cnt FROM dba_users WHERE username = 'EC_OLTP';
  IF v_cnt = 0 THEN
    RAISE_APPLICATION_ERROR(-20002, 'Utilizatorul EC_OLTP nu exista. Rulati ec_install.sql.');
  END IF;
END;
/

ALTER SESSION SET CURRENT_SCHEMA = ec_oltp;
@@ec_create.sql
@@ec_populate.sql
BEGIN
  EXECUTE IMMEDIATE 'ALTER SESSION SET CURRENT_SCHEMA = ' || USER;
END;
/

WHENEVER SQLERROR CONTINUE
@@ec_verify.sql

PROMPT
PROMPT ****** Refacerea s-a terminat.
