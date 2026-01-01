# rails-sqlite

A guestbook built with Ruby on Rails 8 and SQLite. Visitors read the latest entries and sign with a name and a message on a server-rendered page.

The database is a single SQLite file, so its directory must sit on a persistent disk. The first time the app boots against a migrated, empty database, it records a `first_boot_at` timestamp that lasts as long as that database.

## Endpoints

- `GET /`: the latest entries and the signing form.
- `POST /entries`: adds an entry from the form fields `entry[name]` and `entry[message]`.
- `GET /health`: JSON report with three checks and `first_boot_at`. `database` runs a query, `migrations` requires no pending migration and the expected latest version, `disk` writes a file next to the database and reads it back. Returns 200 when every check passes, 503 otherwise. An optional `nonce` query parameter (1 to 64 characters from `A-Z a-z 0-9 _ -`) is stored in the `health_probes` table, read back and returned.

## Environment variables

- `DATABASE_PATH`: SQLite database file, `storage/production.sqlite3` by default.
- `SECRET_KEY_BASE`: signs sessions and cookies. Required in production.
- `PORT`: HTTP port, 8080 by default.
- `RAILS_MAX_THREADS`: Puma threads per process (3 by default) and database pool size (5 by default).
- `RAILS_LOG_LEVEL`: log level, `info` by default.
