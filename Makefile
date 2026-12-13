.DEFAULT_GOAL := check
COMPOSE ?= docker compose
ODOO_INIT_MODULES ?= pos_restaurant
.PHONY: prepare check lint test build init up smoke down
prepare:
	sh scripts/prepare.sh
check lint test build:
	sh -n scripts/prepare.sh
	POSTGRES_PASSWORD=validation-placeholder $(COMPOSE) config --quiet
init:
	$(COMPOSE) up -d --wait db
	$(COMPOSE) run --rm --no-deps odoo odoo -d boteco_contract_test -i $(ODOO_INIT_MODULES) --without-demo=True --stop-after-init --no-http
up:
	$(COMPOSE) up -d
smoke:
	@set -e; response=$$(curl --noproxy '*' --ipv4 --fail --silent --show-error --retry 30 --retry-all-errors --retry-delay 2 --max-time 10 --cacert .artifacts/tls/localhost.pem https://localhost:8443/web/version); printf '%s\n' "$$response" | python3 -c 'import json,sys; v=json.load(sys.stdin)["version"]; assert v.startswith("20."), v; print("Odoo 20 HTTPS OK")'
	@test "$$(curl --noproxy '*' --ipv4 --silent --output /dev/null --write-out '%{http_code}' --cacert .artifacts/tls/localhost.pem https://localhost:8443/web/database/manager)" = 404
down:
	$(COMPOSE) down
