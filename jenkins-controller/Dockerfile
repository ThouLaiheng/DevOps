FROM jenkins/jenkins:lts

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    tar \
    gzip \
    && rm -rf /var/lib/apt/lists/*

ARG JDK25_URL=https://api.adoptium.net/v3/binary/latest/25/ga/linux/x64/jdk/hotspot/normal/eclipse

RUN mkdir -p /opt && \
    curl -fsSL "$JDK25_URL" -o /tmp/jdk25.tar.gz && \
    tar -xzf /tmp/jdk25.tar.gz -C /opt && \
    rm -f /tmp/jdk25.tar.gz && \
    ls -la /opt/ && \
    for dir in /opt/jdk-*; do [ -d "$dir" ] && mv "$dir" /opt/jdk25 && break; done

ENV JAVA_HOME=/opt/jdk25
ENV PATH="${JAVA_HOME}/bin:${PATH}"

USER jenkins