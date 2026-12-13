# Boteco Pro — infrastructure

Disposable local development stack: official Odoo Community 20.0 (dated image), PostgreSQL 16 and HTTPS on loopback. Not a production deployment. No fiscal endpoint, payments or Internet integration in this stack. The parent superproject will coordinate the addon checkout and acceptance probe.

## Local workflow

Requirements: Docker Compose v2, Make, OpenSSL, curl. Run `make prepare` once; it creates random local DB credentials and a short-lived self-signed localhost certificate in ignored files. Inspect the certificate before trusting it; never disable TLS verification.

```sh
make prepare
make init
make up
make smoke
make down
````

The only published port is 127.0.0.1:8443. PostgreSQL and Odoo HTTP are private to the Compose network, which is internal. Only the TLS proxy also joins a frontend bridge for the loopback port mapping; the database and Odoo do not join it. The DB name is `boteco_contract_test`. The HTTPS proxy exposes only GET /web/version and an exact allowlist of POST JSON-2 read methods used by the pinned mobile client. Unlisted routes, including order submission and user changes, are denied; this is defense in depth, not a substitute for Odoo authorization. The database manager and web UI are not exposed. The smoke check includes negative route and method tests. The test database initially has native POS/Restaurant, not the two-company fixture. To install the addon from a pinned sibling checkout, set `ODOO_ADDONS_DIR=../odoo/addons` and `ODOO_INIT_MODULES=boteco_base` before the first `make init` (or use the actual checked-out path). Never point at a real database; the PostgreSQL role and initial Odoo admin defaults are for disposable development only.

`make down` preserves volumes. For a completely disposable database, explicitly run `docker compose down -v` only after verifying the project and volumes. No automatic deletion or upgrades. Production LAN TLS, restricted DB roles, credential rotation, backup and restore, and image digest pinning remain separate gates.
