FROM debian:12

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y \
    php-fpm \
    php-mysql \
    php-cli \
    wget \
    netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

RUN wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -O /usr/local/bin/wp \
    && chmod +x /usr/local/bin/wp

# Crear directorio para el sitio web
RUN mkdir -p /var/www/html

COPY ./conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY ./tools/init_wordpress.sh /tmp/init_wordpress.sh
RUN chmod +x /tmp/init_wordpress.sh

RUN chown -R www-data:www-data /var/www/html

# Puerto de escucha de PHP-FPM
EXPOSE 9000

CMD ["sh", "-c", "/tmp/init_wordpress.sh && /usr/sbin/php-fpm8.2 -F"]
