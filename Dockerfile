
FROM php:8.2-apache

# Install Apache, MariaDB, Supervisor, dan kebutuhan sistem
RUN apt-get update && apt-get install -y \
    mariadb-server \
    supervisor \
    && rm -rf /var/lib/apt/lists/*

# Install ekstensi PHP untuk koneksi MariaDB
RUN docker-php-ext-install pdo_mysql

# Aktifkan mod_rewrite Apache
RUN a2enmod rewrite

# Siapkan direktori MariaDB dan Supervisor
RUN mkdir -p /run/mysqld \
    /var/log/supervisor \
    /etc/supervisor/conf.d \
    && chown -R mysql:mysql /var/lib/mysql /run/mysqld

# Salin seluruh website
COPY . /var/www/html/

# Salin konfigurasi Supervisor
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# Salin script entrypoint
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

# Rapikan format file agar kompatibel dengan Linux
RUN sed -i 's/\r$//' /usr/local/bin/docker-entrypoint.sh \
    /etc/supervisor/conf.d/supervisord.conf

# Atur izin script
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# Atur izin website
RUN chown -R www-data:www-data /var/www/html
VOLUME ["/var/lib/mysql"]
EXPOSE 80

# Jalankan entrypoint
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
