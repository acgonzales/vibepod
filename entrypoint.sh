#!/bin/bash

if [ -n "$DEFAULT_USER_PASSWORD" ]; then
    echo "vibepod:$DEFAULT_USER_PASSWORD" | chpasswd
    echo "Password for user 'vibepod' set"
else
    echo "No PASSWORD set"
fi

# echo "Fixing workspace permissions..."
# chown -R vibepod:vibepod /home/vibepod/workspace

/usr/sbin/sshd

if [ ! -f /etc/caddy/Caddyfile ]; then
    echo "Caddyfile not found, copying default Caddyfile..."
    cp /etc/caddy/Caddyfile.default /etc/caddy/Caddyfile
fi

echo "Starting Caddy..."
caddy start --config /etc/caddy/Caddyfile

echo "Vibepod is ready"

opencode web --port 8000 --hostname 0.0.0.0