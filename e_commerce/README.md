# Studiul de caz E-Commerce: schemele EC_OLTP și EC_DW

Magazinul online de produse IT din Capitolele 5, 8 și 9 ale volumului „Aplicații integrate pentru întreprinderi”.

| Schema | Rol | Conținut |
|---|---|---|
| **EC_OLTP** | baza de date tranzacțională (OLTP), sursa procesului ETL | 9 tabele cu date: 16 județe, 80 de localități, 142 de clienți, 10 categorii, 94 de subcategorii, 265 de produse, 3 canale de vânzare, 600 de comenzi, 2.250 de linii de comandă |
| **EC_DW** | depozitul de date (DW), ținta procesului ETL | goală; în exerciții se creează aici dimensiunile, tabelul de fapte, obiectele DIMENSION și vederile materializate, cu prefixul personal NN_ |

## Scripturile

Toate se rulează conectat ca **SYSTEM** (sau cu alt cont care poate crea utilizatori) la baza de date pluggable, de exemplu **FREEPDB1**, din acest folder.

| Script | Utilizare | Ce se pierde |
|---|---|---|
| `ec_install.sql` | prima instalare și reinstalarea completă | toate obiectele din EC_OLTP și EC_DW, inclusiv cele create în exerciții |
| `ec_refresh_data.sql` | refacerea celor 9 tabele originale, dacă au fost șterse sau modificate | nimic altceva: utilizatorii, drepturile, copiile NN_ și obiectele din EC_DW rămân; se elimină numai cheile străine care referă direct tabelele originale |
| `ec_verify.sql` | verificarea instalării, oricând | nimic |
| `ec_uninstall.sql` | ștergerea definitivă (nu este necesară înainte de reinstalare) | tot, inclusiv tablespace-urile |

Scripturile apelate de `ec_install.sql` (se pot citi sau rula și separat):

| Script | Conținut |
|---|---|
| `ec_create.sql` | tabelele EC_OLTP, constrângerile de integritate și comentariile pe tabele și coloane |
| `ec_populate.sql` | datele (3.460 de rânduri); la final, tabelele originale trec în modul READ ONLY |
| `ec_verify.sql` | numărul de rânduri, valoarea totală a vânzărilor, modul READ ONLY și drepturile acordate |

## Instalare

**SQL Developer:** conexiune ca SYSTEM la FREEPDB1 → File → Open → `ec_install.sql` → Run Script (F5). Scriptul cere parolele utilizatorilor EC_OLTP și EC_DW.

**SQLcl sau SQL\*Plus**, din acest folder:

```shell
sql system@//localhost:1521/FREEPDB1
@ec_install.sql
```

La final, verificarea trebuie să arate:
- coloana RANDURI egală cu ASTEPTAT pentru fiecare tabel;
- valoarea totală a vânzărilor 8675423.12;
- READ ONLY = YES pentru cele 9 tabele originale.

## Precizări

- Scripturile necesită Oracle Database 23ai sau o versiune ulterioară (`DROP ... IF EXISTS`, `INSERT` cu mai multe rânduri în clauza `VALUES`, privilegii la nivel de schemă). Ediția Oracle AI Database 26ai Free este suficientă.
- Tabelele originale din EC_OLTP sunt READ ONLY. Exercițiile se lucrează pe copii cu prefixul personal NN_.
- EC_DW poate citi toate tabelele din EC_OLTP, inclusiv copiile NN_ create ulterior (`GRANT SELECT ANY TABLE ON SCHEMA`). Niciun cont nu primește drepturi de administrator.
- EC_DW primește rolul SELECT_CATALOG_ROLE, care permite numai citirea dicționarului de date și a vederilor V$. Rolul este necesar pentru `DBMS_XPLAN.DISPLAY_CURSOR` (Capitolul 9).
- Drepturile dispar odată cu utilizatorii, la reinstalare sau la `ec_uninstall.sql`.
- Tablespace-urile EC_OLTP_DATA (maximum 1 GB) și EC_DW_DATA (maximum 2 GB) se creează numai dacă lipsesc. Ediția Free permite în total 12 GB de date ale utilizatorilor.
- Textele din tabele și din comentarii sunt scrise fără diacritice, ca să se afișeze corect în orice client.
- Subcategoriile 92–94 nu au produse, intenționat, pentru exemplele cu joncțiuni externe.
