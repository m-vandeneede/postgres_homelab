ARG pg_version=latest
FROM postgres:${pg_version}

ARG pg_version

RUN apt-get update \
 && pg_major="${pg_version%%.*}" \
 && apt-get install -y postgresql-${pg_major}-cron \
 && rm -rf /var/lib/apt/lists/*