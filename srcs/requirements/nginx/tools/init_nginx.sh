#!/bin/bash
set -e

# Directorios para certificados
CERT_PATH="/etc/ssl/certs"
KEY_PATH="/etc/ssl/private"

# Usa la variable de entorno DOMAIN_NAME. Si no existe usa localhost
DOMAIN="${DOMAIN_NAME:-localhost}" 

# Crea directorios para SSL
mkdir -p $CERT_PATH
mkdir -p $KEY_PATH

# 2. Generar el certificado SSL autofirmado (válido por 10 años)
openssl req -x509 -nodes -days 3650 -newkey rsa:2048 \
    -subj "/C=ES/ST=Urduliz/L=Urduliz/O=42Urduliz/OU=Inception/CN=$DOMAIN" \
    -keyout $KEY_PATH/inception.key \
    -out $CERT_PATH/inception.crt

echo "Certificado SSL generado con éxito para $DOMAIN."

exec nginx -g "daemon off;"
