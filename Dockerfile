FROM ghcr.io/postgresml/postgresml:2.10.0

USER root

# Install dependencies required for compiling extensions
# PostgresML 2.10.0 runs on Ubuntu and packages PostgreSQL 15.
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    git \
    bison \
    flex \
    postgresql-server-dev-15 \
    && rm -rf /var/lib/apt/lists/*

# 1. Compile and install pgvector 0.8.0 from source to guarantee the requested version
RUN git clone --branch v0.8.0 https://github.com/pgvector/pgvector.git /tmp/pgvector \
    && cd /tmp/pgvector \
    && make \
    && make install \
    && rm -rf /tmp/pgvector

# 2. Compile and install Apache AGE (graph database engine matching PostgreSQL 15)
RUN git clone --depth 1 --branch PG15 https://github.com/apache/age.git /tmp/age \
    && cd /tmp/age \
    && make PG_CONFIG=/usr/lib/postgresql/15/bin/pg_config install \
    && rm -rf /tmp/age

# Return to default non-root user if specified by base image,
# or let postgres-entrypoint run normally.
USER postgres
