# Multi-Engine Observability Stack

A production-ready observability architecture deploying **Prometheus**, **Grafana**, **Loki**, and **Promtail** via Docker Compose. This stack natively addresses the issue of static configuration file limitations by utilizing an `envsubst` initialization routine to support dynamic variables inside your monitoring engines.

## 🚀 Architectural Overview

This stack is designed to scrape metrics and aggregate logs across two core network topologies:

### Case 1: Target Applications on the Host Machine
Use this approach if your primary application microservices run outside of Docker natively on the host server. 
* **Mechanism:** Prometheus routes outbound requests to host ports using the mapped loopback gateway `host.docker.internal`.
* **Configuration:** Define `APP_*_TARGET=host.docker.internal:<port>` inside your `.env` file.

### Case 2: Target Applications inside Docker (Separate Composes)
Use this approach if your applications run in separate containers managed by separate Docker Compose workflows.
* **Mechanism:** Both stacks attach securely to an isolated external bridge network explicitly created and owned by this observability layer.
* **Configuration:** Define `APP_*_TARGET=<container_name>:<port>` inside your `.env` file. Your separate application stack must declare this network as external:
  ```yaml
  networks:
    observability:
      name: your_configured_shared_network_name
      external: true
  ```

---

## 🛠️ Stack Components

* **`prometheus-config` (Init Container):** A lightweight utility block executing `envsubst` to replace environment file keys inside template configs before compiling a static `prometheus.yml` pipeline file.
* **Prometheus:** Collects, processes, and queries time-series scraping targets. Includes strict healthchecks before opening traffic pathways. Includes performance safeguards with retention policy flags (`PROMETHEUS_RETENTION_TIME` / `PROMETHEUS_RETENTION_SIZE`).
* **Grafana:** Visual tracking UI engine initialized with custom dashboards and provisioned data-sources.
* **Loki & Promtail:** High-efficiency log aggregation system. Promtail acts as an agent mounting your local directories, parsing files, and shifting data securely into Loki utilizing environment expansion strings (`-config.expand-env=true`).

---

## 📋 Prerequisites & File Tree

Ensure your host project path matches the structural directory requirements mapped by the configurations:

```text
├── loki_container/
│   └── config.yaml
├── prometheus_container/
│   └── Dockerfile.container
│   └── start-prometheus.sh
│   └── prometheus_config/
│       └── Dockerfile.config
│       └── build-config.sh
│       └── prometheus.yml.template
├── promtail-container/
│   └── promtail-config.yaml
├── volumes/
│   └── grafana/
│       └── dashboards/
│       └── provisioning/
│   └── prometheus/
│       └── rules/
├── .env
└── .env.example
```

---

## ⚙️ Configuration Setup (`.env.example`)

Before deploying, create a `.env` file at the root level of your directory tree using the provided `.env.example` structure. Ensure the `HOST_LOGS_DIR` maps directly to your target microservice log output folder (e.g., your gateway rotating logs directory):

```env
# --- Grafana Configuration ---
GF_PORT=3002
GF_ADMIN_USER=admin
GF_ADMIN_PASSWORD="your_secure_admin_password_here"
GF_ADMIN_EMAIL=admin@yourdomain.com
GF_SERVER_DOMAIN=localhost
GF_SERVER_ROOT_URL=http://localhost:3002
GF_USERS_ALLOW_SIGN_UP=false
GF_SECURITY_SECRET_KEY="your_long_random_secret_key_here"

# --- Grafana SMTP (Set to true to activate email alerts) ---
GF_SMTP_ENABLED=false

# --- Prometheus Storage & Retention ---
PROMETHEUS_PORT=9090
PROMETHEUS_RETENTION_TIME=2d
PROMETHEUS_RETENTION_SIZE=1GB

# --- Loki & Logging Infrastructure ---
LOKI_PORT=3100
HOST_LOGS_DIR=/path/to/your/application/rotating_file_logs
LOKI_URL=http://loki:3100/loki/api/v1/push
APP_ENV=dev

# --- Docker Networking ---
SHARED_NETWORK_NAME=observability

# --- Prometheus Scrape Targets ---
APP_GATEWAY_TARGET=host.docker.internal:8000
APP_AUTH_TARGET=host.docker.internal:8001

# --- Authorization ---
GLOBAL_AUTH_TOKEN="your_global_auth_token_here"
```

---

## ⚡ Deployment Instructions

To spin up the orchestration engines, explicitly pass the environment state flag path file to Docker Compose:

### 1. Bring the Stack Up
```bash
docker compose --env-file .env up -d
```

### 2. Verify Services Health
```bash
docker compose ps
```
*Because health checks are coupled using explicit dependency structures (`condition: service_healthy`), downstream elements like Grafana will pause initialization protocols gracefully until Prometheus registers fully healthy states internally.*

### 3. Access UIs
Once the deployment verifies as healthy, services are bound to the following local host ports:
* **Grafana Dashboard:** [http://localhost:3002](http://localhost:3002)
* **Prometheus Targets UI:** [http://localhost:9090](http://localhost:9090)
* **Loki Gateway Port:** [http://localhost:3100](http://localhost:3100)

### 4. Bring the Stack Down
```bash
docker compose down
```
*Note: Data mounted via named Docker engine volumes (`prometheus_data`, `grafana_data`, `loki_data`) persists safely on the disk layout between lifecycle restarts.*

---

## 🔒 Security Information
* Production deployments must change default credentials for `GF_ADMIN_PASSWORD`, `GF_SECURITY_SECRET_KEY`, and `GLOBAL_AUTH_TOKEN`.
* Ensure that the host logs directory configuration string (`HOST_LOGS_DIR`) points to readable workspaces, as Promtail requires root execution boundaries (`user: "0"`) inside isolated layers to parse local runtime changes.
