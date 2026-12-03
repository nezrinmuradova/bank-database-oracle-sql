# Bank Database (Oracle SQL)

Oracle SQL ilə hazırlanmış sadə bank məlumat bazası layihəsi. Layihə cədvəl dizaynından analitik sorğulara qədər əsas SQL bacarıqlarını əhatə edir. Layihədəki bütün məlumatlar yalnız təlim məqsədi daşıyır.


## Verilənlər bazası strukturu
| Cədvəl | Təsvir |
|---|---|
| `branches` | Bank filialları |
| `customers` | Fiziki və hüquqi şəxs müştərilər |
| `accounts` | Müştəri hesabları (AZN, USD, EUR) |
| `transactions` | Debit/credit əməliyyatları |
| `loans` | Kreditlər (əsas borc, faiz borcu, penalty) |
| `cards` | Debit və kredit kartları |

## Nələr var
- Primary key, foreign key, `check` və `unique` məhdudiyyətləri
- Sequence və trigger ilə avtomatik ID yaradılması
- Performans üçün indekslər
- Test datası (filiallar, müştərilər, hesablar, əməliyyatlar, kreditlər, kartlar)
- 50 sorğu: filtrlər, JOIN-lər, GROUP BY / HAVING, window funksiyaları (`row_number`, `rank`, `dense_rank`, `lag`, running total), `EXISTS` / `NOT EXISTS`, subquery-lər
- 4 view: `v_customer_accounts`, `v_customer_total_balance`, `v_overdue_loans`, `v_monthly_transactions`

## Qazandığım bilik və bacarıqlar
- Relyasiya verilənlər bazası dizaynı və cədvəllər arası əlaqələrin qurulması
- Data bütövlüyünü təmin edən məhdudiyyətlərin yazılması
- Mürəkkəb `JOIN` və subquery sorğularının yazılması
- Window funksiyaları ilə analitik hesabatların hazırlanması
- View-lər vasitəsilə təkrarlanan sorğuların sadələşdirilməsi
- Trigger və sequence ilə avtomatik prosesin qurulması

## Texnologiyalar
Oracle Database, SQL, PL/SQL (trigger)
