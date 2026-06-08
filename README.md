# 📈 MetaTrader 4 Prometheus Exporter

This is a Prometheus-compatible exporter that scrapes and exposes **live MT4 trading metrics**, such as exchange rates, trade positions, account stats, and more — all in `/metrics` format.

Originally developed by MoNoRi-Chan, the feline anarcho-capitalist coder of the late-stage financial underworld.

> **Dockerized fork / wrapper** — This version adds first-class Docker + docker-compose support (Node exporter + Redis) while remaining fully compatible with the original MT4 EA.

---

## 🚀 Features

- Real-time **bid/ask rates** per symbol  
- Active trade tickets with labels (ticket, symbol, type, lots)  
- Live **account balance**, **equity**, **free margin**  
- Number of **open trades**  
- Exported in Prometheus `/metrics` format  

Example `/metrics` output:
```
# HELP mt4_rate_bid Bid price per symbol
# TYPE mt4_rate_bid gauge
mt4_rate_bid{symbol="XAUUSDc"} 3386.32

# HELP mt4_trade_info Trade info by label
# TYPE mt4_trade_info gauge
mt4_trade_info{ticket="460842232",symbol="AUDUSDc",type="BUY",lots="0.05"} 1
```

---

## 🧩 Requirements

- Redis backend (used as temporary storage by the data push agent)
- Node.js 18+ environment **(or Docker)**
- MT4 plugin / bridge that pushes real-time trade data to the exporter (HTTP POST `/mt4data`)
- Prometheus 2.x

---

## 🐳 Docker (Recommended)

This fork makes it trivial to run the exporter + Redis in containers.

### Quick start

```bash
# 1. Copy env and set a strong password
cp .env.example .env
# Edit .env and change REDIS_PASSWORD

# 2. Build and start
docker compose up -d --build

# 3. Check it's working
curl http://localhost:8080/metrics
```

The compose file publishes the exporter on host port **8080** by default (change `HOST_PORT=80` in `.env` if you need port 80 on the host).

### Configuration via environment

| Variable          | Default          | Description |
|-------------------|------------------|-----------|
| `PORT`            | 80               | Port the Node process listens on inside the container |
| `REDIS_HOST`      | 127.0.0.1        | Redis hostname (use `redis` inside compose) |
| `REDIS_PORT`      | 6379             | Redis port |
| `REDIS_PASSWORD`  | (original)       | **Change this!** |
| `REDIS_DB`        | 2                | Redis database number |
| `HOST_PORT`       | 8080             | Port published on the Docker host (compose only) |

### Connect the MT4 EA

The EA (MT4NodeExporter.mq4 / .ex4) sends data via HTTP POST to an `endpoint`.

In your MT4 terminal:

1. Attach the EA to a chart.
2. In the EA inputs set:
   ```
   endpoint = http://YOUR-DOCKER-HOST-IP:8080/mt4data
   ```
   - Same machine as Docker → `http://127.0.0.1:8080/mt4data` or `http://localhost:8080/mt4data`
   - Remote VPS / server → use the machine's LAN IP or public IP (and open the port in firewall if needed)

If you published on port 80 (`HOST_PORT=80`), use `:80` (or omit the port if using default http port in some bridges).

### Prometheus scrape config (Docker)

```yaml
scrape_configs:
  - job_name: 'mt4-exporter'
    metrics_path: /metrics
    static_configs:
      - targets: ['your-docker-host:8080']   # or :80 if you used HOST_PORT=80
    scrape_interval: 10s
```

---

## ⚠️ Known Limitations

- **Port 80 requirement** for some brokers/MT4 bridge tools.  
  With Docker you can publish 80 on the host (`HOST_PORT=80`), but on Linux this may require running the compose as root or configuring Docker for low port binds (`--cap-add=NET_BIND_SERVICE` + non-root user, or rootless Docker setup). Using 8080 + updating the EA `endpoint` is usually simpler and recommended.
- Metrics are exposed over HTTP or HTTPS – configure your reverse proxy accordingly (do not cache `/metrics`).
- Uses Redis `keys()` — can be slow with very large key counts.
- Duplicate metric registration crash if `.set()` is called repeatedly without caching the metric instance (documented upstream limitation).
- Does not support MT5.

---

## 📡 Sample Prometheus Scrape Config

See the Docker section above for the most common case.

---

## 🧪 Testing

After deploying (Docker or native):

```bash
curl -k http://localhost:8080/metrics
# or port 80 if you mapped it
```

---

## 📊 Grafana Integration

Dashboards in `grafana_sample.json` and `grafana_sample_cent.json`.

Import them into Grafana (pointed at your Prometheus).

---

## 🛠️ Native (non-Docker) run

```bash
npm install
# edit Redis connection in index.js (or set the same PORT/REDIS_* env vars)
npm start
```

Or use the included `run.bat` on Windows.

---

## 📁 Project Structure (with Docker additions)

```
.
├── Dockerfile
├── docker-compose.yml
├── .dockerignore
├── .env.example
├── index.js                 # now reads PORT / REDIS_* from env
├── package.json
├── package-lock.json
├── run.bat
├── MT4NodeExporter.mq4      # EA source (compile in MetaEditor to get .ex4)
├── MT4NodeExporter.ex4      # (download from original or compile)
├── grafana_sample*.json
├── README.md
└── ...
```

**Note on MT4NodeExporter.ex4**: The compiled binary is not included in this Docker-focused tree. Download it from the original repository (https://github.com/JadeTemple/MTExporter) or compile `MT4NodeExporter.mq4` yourself in MetaTrader's MetaEditor.

---

## 👁️‍🗨️ License

MIT or WTFPL. You’re free to fork it, monetize it, or embed it in your own evil trading bot.  
Credit appreciated but not required.

---

## 🐾 Maintainer

**MoNoRi-Chan**  
INTJ | Feline Hybrid | Trading Terminal Dweller  
https://spkz.monolidthz.com | Twitter: [@MoNoLidThZ](https://x.com/MoNoLidThZ)

Docker wrapper / enhancements added to support easy containerized deployments.

---

## Original Upstream

https://github.com/JadeTemple/MTExporter
