#!/bin/bash
set -e

DATADIR="/var/lib/mysql"
SOCKET="/run/mysqld/mysqld.sock"

mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld
chown -R mysql:mysql "$DATADIR"

# Inisialisasi sistem MariaDB jika belum tersedia
if [ ! -d "$DATADIR/mysql" ]; then
    echo "Menginisialisasi MariaDB..."

    mariadb-install-db \
        --user=mysql \
        --datadir="$DATADIR" \
        --auth-root-authentication-method=normal
fi

# Jalankan MariaDB sementara untuk menyiapkan database
echo "Menyiapkan database portfolio..."

mariadbd \
    --user=mysql \
    --datadir="$DATADIR" \
    --socket="$SOCKET" \
    --pid-file=/run/mysqld/mysqld.pid \
    --skip-networking &

DB_PID=$!

until mariadb-admin --socket="$SOCKET" -u root ping --silent; do
    if ! kill -0 "$DB_PID" 2>/dev/null; then
        echo "MariaDB gagal dijalankan."
        exit 1
    fi
    sleep 1
done

# Membuat database dan tabel
mariadb --socket="$SOCKET" -u root < /var/www/html/database/init.sql

# Membuat akun untuk koneksi PHP
mariadb --socket="$SOCKET" -u root <<SQL
CREATE USER IF NOT EXISTS 'portfolio_user'@'%' IDENTIFIED BY 'portfolio_password';
ALTER USER 'portfolio_user'@'%' IDENTIFIED BY 'portfolio_password';
GRANT ALL PRIVILEGES ON portfolio_db.* TO 'portfolio_user'@'%';
FLUSH PRIVILEGES;
SQL

echo "Database berhasil disiapkan."

# Matikan MariaDB sementara
mariadb-admin --socket="$SOCKET" -u root shutdown
wait "$DB_PID" || true

# Jalankan MariaDB dan Apache melalui Supervisor
echo "Menjalankan layanan utama..."

exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf
