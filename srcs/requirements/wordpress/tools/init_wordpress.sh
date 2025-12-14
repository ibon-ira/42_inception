#!/bin/bash
set -e

# Directorio de instalación de WordPress
WP_PATH="/var/www/html"

# Asegura de estar en el directorio de trabajo
cd $WP_PATH

if [ ! -f "wp-config.php" ]; then
    echo "Primer Arranque: Instalando WordPress..."

    echo "Esperando a que el puerto 3306 de 'mariadb' esté disponible..."

    # Intenta conectar al puerto 3306 del servicio mariadb
    # 'nc -z' comprueba si el puerto está abierto sin enviar datos
    while ! nc -z mariadb 3306; do
        echo "Puerto 3306 de MariaDB no disponible, esperando 2 segundos..."
        sleep 2
    done

    echo "MariaDB disponible. Continuando con la instalación de WordPress."
    # Descarga los archivos core(Wordpress) en el directorio actual
    wp core download --allow-root

    # Crear el archivo de configuración (wp-config.php)
    wp config create \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbpass="$MYSQL_PASSWORD" \
        --dbhost="mariadb:3306" \
        --allow-root

    echo "Esperando 5 segundos para que la DB se estabilice..."
    sleep 5 

    # Instalar WordPress (creación de tablas y usuario Admin)
    wp core install \
        --url="$WP_URL" \
        --title="Inception 42 Project" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --allow-root

    wp --allow-root user create $WP_AUTHOR_USER $WP_AUTHOR_EMAIL \
        --role=$WP_AUTHOR_ROLE \
        --user_pass=$WP_AUTHOR_PASSWORD \
        --path=/var/www/html

    echo "Instalación y configuración de WordPress completada."
else
    echo "WordPress ya está instalado. Iniciando PHP-FPM..."
fi

chown -R www-data:www-data $WP_PATH

echo "Arrancando PHP-FPM..."
exec /usr/sbin/php-fpm8.2 -F
