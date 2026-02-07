#!/bin/bash

if [ -n "$DEFAULT_USER_PASSWORD" ]; then
    echo "vibepod:$DEFAULT_USER_PASSWORD" | chpasswd
    echo "Password for user 'vibepod' set"
else
    echo "No PASSWORD set"
fi

/usr/sbin/sshd

if [ ! -f /etc/caddy/Caddyfile ]; then
    echo "Caddyfile not found, copying default Caddyfile..."
    cp /etc/caddy/Caddyfile.default /etc/caddy/Caddyfile
fi

chown -R vibepod:vibepod /etc/caddy
chown -R vibepod:vibepod ~/.local/share/opencode

echo "Starting opencode web..."
opencode web --port 8000 --hostname 0.0.0.0 &

echo "Vibepod is ready"

echo "Starting Caddy..."
caddy run --config /etc/caddy/Caddyfile