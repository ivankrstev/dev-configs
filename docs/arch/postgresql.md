# Set up PostgreSQL

Use these steps for a new local cluster. If /var/lib/postgres/data already contains an existing database cluster, do not reinitialize it. Back up your databases and follow the appropriate upgrade procedure before upgrading to a new major PostgreSQL version.

[ArchWiki PostgreSQL guide](https://wiki.archlinux.org/title/PostgreSQL)

## Install PostgreSQL

Install the package and update the system.

```sh
sudo pacman -Syu --needed postgresql
```

## Initialize the database cluster

Initialize the cluster if the data directory is empty. Use C.UTF-8 or another installed UTF-8 locale appropriate for your sorting and collation requirements. Configure peer authentication for Unix socket connections and SCRAM-SHA-256 password authentication for TCP/IP connections.

```sh
sudo -iu postgres initdb \
    --locale=C.UTF-8 \
    --encoding=UTF8 \
    --auth-local=peer \
    --auth-host=scram-sha-256 \
    --data-checksums \
    -D /var/lib/postgres/data
```

## Start PostgreSQL

Start PostgreSQL and enable it at boot.

```sh
sudo systemctl enable --now postgresql.service
```

Verify that the service is running.

```sh
systemctl status postgresql.service
```

## Create a user and database

Choose your own role and database names in place of `myuser` and `mydb`. `createuser` prompts for the new role's password. [PostgreSQL createuser](https://www.postgresql.org/docs/current/app-createuser.html) and [createdb](https://www.postgresql.org/docs/current/app-createdb.html) documentation.

Create a database role with a password.

```sh
sudo -iu postgres createuser --pwprompt myuser
```

Create a database owned by the new role.

```sh
sudo -iu postgres createdb --owner=myuser mydb
```

## Connect to the database

Connect as the new role from your regular account.

```sh
psql -U myuser -d mydb -h localhost
```

Verify the connection.

```sql
SELECT current_user, current_database();
```

Exit the PostgreSQL interactive shell.

```text
\q
```

## Connection settings

| Setting | Value |
|---|---|
| Host | `localhost` |
| Port | `5432` |
| Database | `mydb` |
| Username | `myuser` |
| Password | Your chosen password |

Standard PostgreSQL connection URI:

```text
postgresql://myuser:password@localhost:5432/mydb
```

Replace the placeholders with your credentials. Special characters in URI credentials must be percent-encoded.

The connection string format may vary depending on the database driver or provider.

## Troubleshooting

If PostgreSQL fails to start, inspect the service logs.

```sh
sudo journalctl -u postgresql.service -b
```

To access the PostgreSQL administrative shell as the default superuser, run:

```sh
sudo -iu postgres psql
```

## References

- [ArchWiki — PostgreSQL](https://wiki.archlinux.org/title/PostgreSQL)
- [PostgreSQL — initdb](https://www.postgresql.org/docs/current/app-initdb.html)
- [PostgreSQL — createuser](https://www.postgresql.org/docs/current/app-createuser.html)
- [PostgreSQL — createdb](https://www.postgresql.org/docs/current/app-createdb.html)
- [PostgreSQL — psql](https://www.postgresql.org/docs/current/app-psql.html)
- [PostgreSQL — Connection strings](https://www.postgresql.org/docs/current/libpq-connect.html#LIBPQ-CONNSTRING)
