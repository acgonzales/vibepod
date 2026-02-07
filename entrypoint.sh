#!/bin/bash

if [ -n "$DEFAULT_USER_PASSWORD" ]; then
    echo "vibepod:$DEFAULT_USER_PASSWORD" | sudo chpasswd
    echo "Password for user 'vibepod' set"
else
    echo "No PASSWORD set"
fi

sudo /usr/sbin/sshd

if [ ! -f /etc/caddy/Caddyfile ]; then
    echo "Caddyfile not found, copying default Caddyfile..."
    sudo cp /etc/caddy/Caddyfile.default /etc/caddy/Caddyfile
fi

sudo chown -R vibepod:vibepod /etc/caddy
sudo chown -R vibepod:vibepod /home/vibepod/.local/share/opencode

echo "Starting opencode web..."
cd /home/vibepod/workspace && opencode web --port 8000 --hostname 0.0.0.0 &

echo "Vibepod is ready"

echo "Starting Caddy..."
sudo caddy run --config /etc/caddy/Caddyfile