FROM ubuntu:24.04

USER root

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    openssh-server \
    sudo \
    curl \
    wget \
    git \
    nano \
    htop \
    tmux \
    iputils-ping \
    net-tools \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && rm -f /etc/ssh/ssh_host_*

RUN mkdir -p /run/sshd /root/.ssh /data \
    && chmod 700 /root/.ssh

RUN printf '%s\n' \
    'Port 2222' \
    'PermitRootLogin prohibit-password' \
    'PubkeyAuthentication yes' \
    'PasswordAuthentication no' \
    'KbdInteractiveAuthentication no' \
    'UsePAM yes' \
    'HostKey /data/ssh_host_ed25519_key' \
    'Subsystem sftp internal-sftp' \
    > /etc/ssh/sshd_config

EXPOSE 2222

CMD ["bash", "-ec", "mkdir -p /run/sshd; echo \"${SSH_PUBLIC_KEY:?Missing SSH_PUBLIC_KEY}\" > /root/.ssh/authorized_keys; chmod 600 /root/.ssh/authorized_keys; if [ ! -f /data/ssh_host_ed25519_key ]; then ssh-keygen -q -t ed25519 -N '' -f /data/ssh_host_ed25519_key; fi; exec /usr/sbin/sshd -D -e"]
