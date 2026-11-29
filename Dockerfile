FROM ubuntu:24.04

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl openssh-server tar git \
    && rm -rf /var/lib/apt/lists/* \
    && useradd -m -s /bin/bash agent \
    && mkdir -p /home/agent/.ssh \
    && chmod 700 /home/agent/.ssh \
    && chown -R agent:agent /home/agent/.ssh \
    && printf 'PasswordAuthentication no\nPubkeyAuthentication yes\n' \
       > /etc/ssh/sshd_config.d/agent.conf

RUN curl -fsSL https://releases.herdr.dev/core/install.sh \
    | HC_INSTALL_DIR=/usr/local/bin sh

EXPOSE 22
CMD ["sh", "-c", "mkdir -p /run/sshd && ssh-keygen -A && exec /usr/sbin/sshd -D -e"]