# Server Deployment

This repository intentionally excludes API keys, provider configuration, login
state, generated media, canvas data, logs, and local Python environments.

## Install

```bash
git clone <private-repository-url> infinite-canvas
cd infinite-canvas

python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt "uvicorn[standard]"

mkdir -p API assets data output logs
cp API/.env.example API/.env
```

Configure provider keys through the API settings page after startup, or edit
`API/.env` directly on the server. Never commit that file.

## Run

```bash
HOST=0.0.0.0 PORT=3001 SKIP_STATIC_HTML_SYNC=1 .venv/bin/python main.py
```

The application will be available at `http://SERVER_IP:3001/`.

## systemd

Create `/etc/systemd/system/infinite-canvas.service`:

```ini
[Unit]
Description=Infinite Canvas
After=network.target

[Service]
Type=simple
User=www-data
Group=www-data
WorkingDirectory=/opt/infinite-canvas
Environment=HOST=0.0.0.0
Environment=PORT=3001
Environment=SKIP_STATIC_HTML_SYNC=1
ExecStart=/opt/infinite-canvas/.venv/bin/python /opt/infinite-canvas/main.py
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
```

Then enable it:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now infinite-canvas
sudo systemctl status infinite-canvas
```

Persist and back up these local paths separately:

- `API/.env`
- `assets/`
- `data/`
- `output/`
- `history.json`
- `global_config.json`

## Reverse Proxy

When using Nginx, proxy HTTP and WebSocket headers:

```nginx
location / {
    proxy_pass http://127.0.0.1:3001;
    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";
}
```

Use HTTPS when exposing the service publicly.
