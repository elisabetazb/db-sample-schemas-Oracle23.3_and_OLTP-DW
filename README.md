# Schemele HR, SH, EC_OLTP și EC_DW: scripturi de instalare

Scripturile bazelor de date folosite în exemplele și exercițiile volumului **„Aplicații integrate pentru întreprinderi”** (Elisabeta Zagan, Mirela Danubianu).

*Installation scripts for the Oracle schemas used in the book “Aplicații integrate pentru întreprinderi” (in Romanian): HR and SH from Oracle Database Sample Schemas 23.3, unchanged, and the EC_OLTP / EC_DW case study.*

## Conținut

| Folder | Schema | Proveniență | Folosită în |
|---|---|---|---|
| [`human_resources`](human_resources) | **HR** – Human Resources | Oracle Database Sample Schemas 23.3, neschimbată | Capitolele 1, 2, 3, 6 și 7 |
| [`sales_history`](sales_history) | **SH** – Sales History | Oracle Database Sample Schemas 23.3, neschimbată | Capitolele 4 și 7 |
| [`e_commerce`](e_commerce) | **EC_OLTP** și **EC_DW** – studiul de caz al unui magazin online de produse IT | scripturile volumului | Capitolele 5, 8 și 9 |

Folderele `human_resources` și `sales_history` sunt copii ale folderelor cu același nume din versiunea [v23.3 a depozitului Oracle](https://github.com/oracle-samples/db-sample-schemas/releases/tag/v23.3). Celelalte scheme din pachetul Oracle (CO, OE, PM) nu sunt folosite în volum și nu sunt incluse.

## Cerințe

- Oracle AI Database 26ai (ediția Free este suficientă) sau Oracle Database 23ai. Scripturile EC folosesc sintaxă disponibilă începând cu 23ai; HR și SH se instalează și pe 19c sau 21c.
- Un cont cu drept de creare a utilizatorilor (de exemplu SYSTEM), conectat la baza de date pluggable (de exemplu FREEPDB1), nu la CDB$ROOT.
- [SQLcl](https://oracle.com/sqlcl) pentru SH: `sh_populate.sql` încarcă fișierele CSV cu comanda `LOAD`, specifică SQLcl. HR și EC se pot instala din SQLcl, din SQL*Plus sau, pentru EC, din SQL Developer (Run Script, F5).

## Descărcare

**Code → Download ZIP**, apoi dezarhivare, sau:

```shell
git clone https://github.com/elisabetazb/db-sample-schemas-Oracle23.3_and_OLTP-DW.git
```

Fișierul `sales_history/sales.csv` are 74 MB; dezarhivate, cele trei foldere ocupă aproximativ 90 MB.

## Instalare

Fiecare script de instalare se rulează din folderul lui, pentru că apelează celelalte scripturi și citește fișierele de date prin căi relative. Exemplu cu SQLcl, pentru baza de date locală FREEPDB1:

```shell
cd human_resources
sql system@//localhost:1521/FREEPDB1
@hr_install.sql
```

```shell
cd sales_history
sql system@//localhost:1521/FREEPDB1
@sh_install.sql
```

```shell
cd e_commerce
sql system@//localhost:1521/FREEPDB1
@ec_install.sql
```

- `hr_install.sql` și `sh_install.sql` cer parola utilizatorului, tablespace-ul (Enter = tablespace-ul implicit) și confirmarea suprascrierii schemei. La final afișează verificarea instalării și închid sesiunea; jurnalul se scrie în `hr_install.log`, respectiv `sh_install.log`.
- `ec_install.sql` cere parolele utilizatorilor EC_OLTP și EC_DW. Detaliile, verificarea și refacerea datelor sunt descrise în [`e_commerce/README.md`](e_commerce/README.md).
- Cele trei scheme sunt independente și se pot instala în orice ordine.
- **Reinstalarea șterge utilizatorul existent și îl creează din nou**, cu toate obiectele lui, inclusiv cele create în exerciții.

Pentru dezinstalare se rulează `hr_uninstall.sql`, `sh_uninstall.sql`, respectiv `ec_uninstall.sql`, din același folder.

## Licență

`human_resources` și `sales_history`: Copyright (c) 2023 Oracle and/or its affiliates, licența MIT. Textul complet se află în `LICENSE.txt` din fiecare folder.
