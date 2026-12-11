FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl build-essential git python3 zstd && rm -rf /var/lib/apt/lists/*
ENV ELAN_HOME=/opt/elan
ENV PATH=/opt/elan/bin:$PATH
COPY lean-toolchain /tmp/lean-toolchain
RUN curl --proto '=https' --tlsv1.2 -sSf https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -o /tmp/elan-init.sh \
    && sh /tmp/elan-init.sh -y --default-toolchain "$(cat /tmp/lean-toolchain)"
WORKDIR /opt/cjrminus
COPY lakefile.toml lake-manifest.json lean-toolchain Cjr.lean ./
COPY Cjr ./Cjr
COPY terminal-bench/constraints-scheduling ./terminal-bench/constraints-scheduling
RUN lake build Scheduling schedule
RUN mkdir -p /app && cp terminal-bench/constraints-scheduling/upstream/environment/inputs/* /app/
WORKDIR /app
