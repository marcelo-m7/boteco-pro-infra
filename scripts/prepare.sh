#!/bin/sh
set -eu
umask 077
mkdir -p .artifacts/addons .artifacts/tls
chmod 755 .artifacts/addons
if [ ! -e .env ]; then
    printf 'POSTGRES_PASSWORD=%s\n' "$(openssl rand -hex 32)" > .env
fi
if [ ! -e .artifacts/tls/localhost.pem ] && [ ! -e .artifacts/tls/localhost.key ]; then
    openssl req -x509 -newkey rsa:2048 -nodes -days 14 -subj '/CN=localhost' \
      -addext 'subjectAltName=DNS:localhost,IP:127.0.0.1' \
      -keyout .artifacts/tls/localhost.key -out .artifacts/tls/localhost.pem
fi
test -s .artifacts/tls/localhost.pem && test -s .artifacts/tls/localhost.key
