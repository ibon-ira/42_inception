FROM debian:12

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y nginx openssl \
    && rm -rf /var/lib/apt/lists/*

COPY ./tools/init_nginx.sh /tmp/init_nginx.sh
RUN chmod +x /tmp/init_nginx.sh

COPY ./conf/my.conf /etc/nginx/conf.d/my.conf

EXPOSE 443

CMD ["/tmp/init_nginx.sh"]
