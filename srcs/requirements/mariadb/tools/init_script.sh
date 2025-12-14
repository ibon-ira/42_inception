#!/bin/bash
set -e

# Comprueba si el directorio de datos principal existe y está inicializado
if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Inicializando MariaDB y creando usuario..."

    # Inicializa el directorio de datos
    mysql_install_db --user=mysql --datadir=/var/lib/mysql --skip-test-db

    #  Crea el script SQL de configuración
    TFILE=$(mktemp)
    
    cat << EOF > $TFILE
USE mysql;
FLUSH PRIVILEGES;

# Configura Root
DELETE FROM mysql.user WHERE User='';
DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1');
ALTER USER 'root'@'localhost' IDENTIFIED BY '$MYSQL_ROOT_PASSWORD';

# Crea la base de datos y el usuario de WordPress
CREATE DATABASE IF NOT EXISTS $MYSQL_DATABASE;
CREATE USER IF NOT EXISTS '$MYSQL_USER'@'%' IDENTIFIED BY '$MYSQL_PASSWORD';
GRANT ALL PRIVILEGES ON $MYSQL_DATABASE.* TO '$MYSQL_USER'@'%';

FLUSH PRIVILEGES;
EOF

    # 3. Arranca temporalmente en modo bootstrap para ejecutar el SQL
    /usr/sbin/mysqld --user=mysql --bootstrap --verbose=0 < $TFILE
    rm -f $TFILE
    
    echo "Inicialización completada."
fi

echo "Arrancando el servidor MariaDB..."
# Arranca el servidor de forma definitiva como PID 1
exec /usr/sbin/mysqld --user=mysql
