FROM debian:12

ENV DEBIAN_FRONTEND=noninteractive

COPY ./conf/ /tmp/conf/
COPY ./tools /tmp/tools/

# Instala el servidor, crea directorios y asigna permisos
RUN apt-get update \
    && apt-get install -y mariadb-server \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /run/mysqld \
    && chown -R mysql:mysql /run/mysqld /var/lib/mysql \
    && chmod +x /tmp/tools/init_script.sh \
    && cp /tmp/conf/my.cnf /etc/mysql/my.cnf

# Define el usuario que ejecutará los procesos principales
USER mysql

ENTRYPOINT ["/tmp/tools/init_script.sh"]

# El comando por defecto que se pasa al ENTRYPOINT
CMD ["mysqld"]
