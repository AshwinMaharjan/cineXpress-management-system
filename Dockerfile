# CineXpress - PHP 8.3 + Apache image for Render
FROM php:8.3-apache

# PHP extensions the app uses
RUN docker-php-ext-install mysqli pdo pdo_mysql \
    && a2enmod rewrite

# PHP settings: poster/avatar uploads up to 20 MB, Nepal time zone
RUN { \
      echo "upload_max_filesize=20M"; \
      echo "post_max_size=25M"; \
      echo "memory_limit=256M"; \
      echo "date.timezone=Asia/Kathmandu"; \
      echo "display_errors=Off"; \
      echo "log_errors=On"; \
    } > /usr/local/etc/php/conf.d/cinexpress.ini

RUN echo "DirectoryIndex index.php index.html" > /etc/apache2/conf-enabled/directoryindex.conf

# Copy the project
COPY . /var/www/html/

# Folders the app writes into (must be writable by Apache)
RUN mkdir -p /var/www/html/uploads/avatars /var/www/html/admin/uploads /var/www/html/qr \
    && chown -R www-data:www-data /var/www/html

# Render tells the app which port to listen on through $PORT
ENV PORT=10000
RUN sed -i 's/Listen 80/Listen ${PORT}/' /etc/apache2/ports.conf \
    && sed -i 's/<VirtualHost \*:80>/<VirtualHost *:${PORT}>/' /etc/apache2/sites-available/000-default.conf

EXPOSE 10000
CMD ["apache2-foreground"]
