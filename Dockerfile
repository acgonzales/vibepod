FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    openssh-server \
    curl \
    wget \ 
    git \
    tmux \
    sudo \
    vim \
    nano \
    build-essential \
    python3 \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

COPY --from=caddy:latest /usr/bin/caddy /usr/local/bin/caddy

RUN useradd -m -s /bin/bash vibepod && \
    adduser vibepod sudo && \
    echo "vibepod ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

RUN mkdir -p /var/run/sshd && \ 
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config && \
    sed -i 's/#PubkeyAuthentication yes/PubkeyAuthentication yes/' /etc/ssh/sshd_config

RUN mkdir -p /home/vibepod/.ssh && \
    chmod 700 /home/vibepod/.ssh && \
    chown vibepod:vibepod /home/vibepod/.ssh

RUN mkdir -p /home/vibepod/workspace && \
    chown vibepod:vibepod /home/vibepod/workspace

RUN mkdir -m 0755 /nix && chown vibepod:vibepod /nix

USER vibepod

RUN curl -L https://nixos.org/nix/install | sh -s -- --no-daemon

RUN mkdir -p /home/vibepod/.config/nix && \
    echo "experimental-features = nix-command flakes" >> /home/vibepod/.config/nix/nix.conf && \
    echo "sandbox = false" >> /home/vibepod/.config/nix/nix.conf

RUN uv python install --default

RUN curl -fsSL https://opencode.ai/install | bash

ENV PATH="/home/vibepod/.nix-profile/bin:/home/vibepod/.opencode/bin:${PATH}"

USER root

COPY Caddyfile.default /etc/caddy/Caddyfile.default
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 22 80
WORKDIR /home/vibepod/workspace

USER vibepod

ENTRYPOINT ["/entrypoint.sh"]