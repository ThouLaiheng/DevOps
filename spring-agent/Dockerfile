FROM jenkins/ssh-agent:jdk21

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    postgresql \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh \
    && sed -ri "s|^#?listen_addresses\\s*=.*|listen_addresses = '*'|" /etc/postgresql/17/main/postgresql.conf \
    && echo "host all all 0.0.0.0/0 trust" >> /etc/postgresql/17/main/pg_hba.conf

EXPOSE 22 5432

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]