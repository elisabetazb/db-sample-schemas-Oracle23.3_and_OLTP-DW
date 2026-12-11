-- =====================================================================
-- ec_install.sql
-- Instalarea si REINSTALAREA completa a studiului de caz E-Commerce:
--   EC_OLTP - baza tranzactionala (sursa ETL), cu date;
--   EC_DW   - depozitul de date (tinta ETL), gol, cu drepturile necesare exercitiilor.
--
-- Ce face, de fiecare data cand e rulat:
--   1. verifica faptul ca sunteti intr-o baza pluggable (PDB), nu in CDB$ROOT;
--   2. creeaza tablespace-urile EC_OLTP_DATA si EC_DW_DATA, daca lipsesc;
--   3. STERGE utilizatorii EC_DW si EC_OLTP, daca exista, si ii creeaza din nou
--      (ATENTIE: se pierd obiectele create in exercitii; pentru refacerea doar a
--      datelor originale, fara pierderi, folositi ec_refresh_data.sql);
--   4. acorda drepturile (EC_DW poate citi toate tabelele EC_OLTP);
--   5. creeaza tabelele EC_OLTP (ec_create.sql) si le populeaza (ec_populate.sql);
--   6. afiseaza verificarea (ec_verify.sql).
--
-- Rulare: conectat ca SYSTEM la PDB (de exemplu FREEPDB1), din acest folder:
--   SQL Developer: File > Open ec_install.sql, apoi F5 (Run Script).
--   SQLcl / SQL*Plus: @ec_install.sql
-- =====================================================================

SET ECHO OFF
SET VERIFY OFF
SET FEEDBACK OFF
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

PROMPT
PROMPT ****** Instalare / reinstalare E-Commerce (EC_OLTP, EC_DW)
PROMPT ****** ATENTIE: utilizatorii EC_OLTP si EC_DW se sterg si se creeaza din nou.
PROMPT

ACCEPT ec_oltp_pass CHAR PROMPT 'Parola pentru utilizatorul EC_OLTP: ' HIDE
ACCEPT ec_dw_pass   CHAR PROMPT 'Parola pentru utilizatorul EC_DW: '   HIDE

-- 1. Verificare PDB --------------------------------------------------------
BEGIN
  IF SYS_CONTEXT('USERENV', 'CON_NAME') = 'CDB$ROOT' THEN
    RAISE_APPLICATION_ERROR(-20001,
      'Sunteti conectat la CDB$ROOT. Conectati-va la baza pluggable (de exemplu FREEPDB1) si rulati din nou.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('Baza curenta: ' || SYS_CONTEXT('USERENV', 'CON_NAME'));
END;
/

-- 2. Tablespace-urile (create numai daca lipsesc) ---------------------------
DECLARE
  PROCEDURE create_ts(p_name VARCHAR2, p_file VARCHAR2, p_size VARCHAR2, p_max VARCHAR2) IS
    v_cnt  NUMBER;
    v_dest VARCHAR2(512);
    v_file VARCHAR2(600);
    v_dir  VARCHAR2(600);
  BEGIN
    SELECT COUNT(*) INTO v_cnt FROM dba_tablespaces WHERE tablespace_name = p_name;
    IF v_cnt > 0 THEN
      DBMS_OUTPUT.PUT_LINE('Tablespace-ul ' || p_name || ' exista deja.');
      RETURN;
    END IF;
    SELECT value INTO v_dest FROM v$parameter WHERE name = 'db_create_file_dest';
    IF v_dest IS NOT NULL THEN
      -- fisiere gestionate automat de Oracle (OMF)
      EXECUTE IMMEDIATE 'CREATE TABLESPACE ' || p_name || ' DATAFILE SIZE ' || p_size ||
                        ' AUTOEXTEND ON NEXT 25M MAXSIZE ' || p_max;
    ELSE
      -- fisierul se pune in acelasi folder cu fisierele bazei curente
      SELECT file_name INTO v_file FROM dba_data_files
       WHERE tablespace_name IN ('USERS', 'SYSAUX')
       ORDER BY DECODE(tablespace_name, 'USERS', 1, 2) FETCH FIRST 1 ROW ONLY;
      v_dir := SUBSTR(v_file, 1, GREATEST(INSTR(v_file, '/', -1), INSTR(v_file, '\', -1)));
      EXECUTE IMMEDIATE 'CREATE TABLESPACE ' || p_name || ' DATAFILE ''' || v_dir || p_file ||
                        ''' SIZE ' || p_size || ' AUTOEXTEND ON NEXT 25M MAXSIZE ' || p_max;
    END IF;
    DBMS_OUTPUT.PUT_LINE('Tablespace-ul ' || p_name || ' a fost creat.');
  END;
BEGIN
  create_ts('EC_OLTP_DATA', 'ec_oltp_data01.dbf', '50M',  '1G');
  create_ts('EC_DW_DATA',   'ec_dw_data01.dbf',   '100M', '2G');
END;
/

-- 3. Utilizatorii (sterse si create din nou) ---------------------------------
PROMPT ****** Recreare utilizatori EC_DW si EC_OLTP
DROP USER IF EXISTS ec_dw   CASCADE;
DROP USER IF EXISTS ec_oltp CASCADE;

CREATE USER ec_oltp IDENTIFIED BY "&ec_oltp_pass"
  DEFAULT TABLESPACE ec_oltp_data
  TEMPORARY TABLESPACE temp
  QUOTA UNLIMITED ON ec_oltp_data;

CREATE USER ec_dw IDENTIFIED BY "&ec_dw_pass"
  DEFAULT TABLESPACE ec_dw_data
  TEMPORARY TABLESPACE temp
  QUOTA UNLIMITED ON ec_dw_data;

UNDEFINE ec_oltp_pass
UNDEFINE ec_dw_pass

-- 4. Drepturile (numai in schema proprie; fara drepturi de administrator) ---
-- EC_OLTP: copiile NN_ ale tabelelor, vederi, secvente (cap. 8 din carte)
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE SYNONYM TO ec_oltp;

-- EC_DW: modelul dimensional, ETL, vederi materializate (cap. 5, 8, 9 din carte)
GRANT CREATE SESSION           TO ec_dw;
GRANT CREATE TABLE             TO ec_dw;  -- dimensiuni, fapte, MV logs
GRANT CREATE VIEW              TO ec_dw;
GRANT CREATE SEQUENCE          TO ec_dw;  -- chei surogat
GRANT CREATE SYNONYM           TO ec_dw;
GRANT CREATE DIMENSION         TO ec_dw;  -- obiecte DIMENSION
GRANT CREATE MATERIALIZED VIEW TO ec_dw;  -- vederi materializate, query rewrite
GRANT CREATE PROCEDURE         TO ec_dw;  -- proceduri ETL proprii

-- citirea dictionarului si a vederilor V$ (V$SQL, V$SQL_PLAN, V$SESSION), necesara
-- pentru DBMS_XPLAN.DISPLAY_CURSOR (cap. 9); numai citire, fara drepturi de modificare
GRANT SELECT_CATALOG_ROLE TO ec_dw;

-- EC_DW citeste toate tabelele EC_OLTP, inclusiv copiile NN_ create ulterior
-- (privilegiu la nivel de schema, disponibil incepand cu 23ai)
GRANT SELECT ANY TABLE ON SCHEMA ec_oltp TO ec_dw;

-- 5. Tabelele si datele EC_OLTP -------------------------------------------
ALTER SESSION SET CURRENT_SCHEMA = ec_oltp;
@@ec_create.sql
@@ec_populate.sql
BEGIN
  EXECUTE IMMEDIATE 'ALTER SESSION SET CURRENT_SCHEMA = ' || USER;
END;
/

WHENEVER SQLERROR CONTINUE

-- 6. Verificare ---------------------------------------------------------------
@@ec_verify.sql

PROMPT
PROMPT ****** Instalarea s-a terminat.
