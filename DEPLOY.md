# Deploying CineXpress (free): Render + TiDB Cloud

The site runs on **Render** (PHP, free) and the database on **TiDB Cloud** (MySQL-compatible, free).
On your PC it still works with XAMPP at `http://localhost/updated_cinema_hall` exactly as before.

## 1. Database (TiDB Cloud, same instance as your other projects)
1. In the **SQL Editor** run `CREATE DATABASE cinexpress;` then `USE cinexpress;`
2. Paste everything from `cinexpress_tidb.sql` and run it (not `dbmovies.sql`, which starts with
   `CREATE DATABASE`/`USE dbmovies` lines and differs from the real database's column types).
3. `SHOW TABLES;` should list 8 tables.
4. Import your movies, theaters, users and bookings with a data file made from a phpMyAdmin export.

`cinexpress_tidb.sql` matches the structure of the real `dbmovies` database on XAMPP.

## 2. Website (Render)
**New → Web Service** → `cineXpress-management-system` → Docker, Singapore, Free.

| Key | Value |
|---|---|
| `DB_HOST` | `gateway01.ap-southeast-1.prod.aws.tidbcloud.com` |
| `DB_PORT` | `4000` |
| `DB_USER` | your TiDB username (`xxxx.root`) |
| `DB_PASS` | your TiDB password |
| `DB_NAME` | `cinexpress` |

## What was changed for deployment
- `db_config.php` (new): shared connection (online: `DB_*` settings; on your PC: XAMPP `dbmovies`) and `cx_base_url()`.
- `connect.php`, `admin/connect.php`, `users/connect.php`: now load `db_config.php`.
- `booking_esewa_payment.php`, `payment.php`: eSewa return links use the real site address instead of `localhost`.
- `Dockerfile`, `.dockerignore` (new): PHP 8.3 + Apache for Render.
- `cinexpress_tidb.sql` (new): the 8 tables in a form TiDB accepts.

Movie posters in `admin/uploads/` are already in the repo. Files uploaded on the live site (new posters,
profile photos) are erased when the free Render service restarts or sleeps; database data is kept.
