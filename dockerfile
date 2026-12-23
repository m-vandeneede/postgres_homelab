ARG pg_version=latest
FROM postgres:${pg_version}

ARG pg_version
ARG vchord_version=1.1.1
ARG cron_package_version=1.6.7-2.pgdg13+1
ARG pgvector_package_version=0.8.2-1.pgdg13+1
ARG postgis_package_version=3.6.4+dfsg-2.pgdg13+1

# Use the signed PGDG archive for extension packages compatible with PostgreSQL 18.4.
# Hold the base server packages so incompatible extension dependencies fail the build.
RUN apt-get update --error-on=any \
 && apt-get install -y --no-install-recommends ca-certificates \
 && printf '%s\n' 'deb [signed-by=/usr/local/share/keyrings/postgres.gpg.asc] https://apt-archive.postgresql.org/pub/repos/apt trixie-pgdg-archive main' \
      > /etc/apt/sources.list.d/pgdg-archive.list \
 && printf '%s\n' 'Package: *' 'Pin: origin apt-archive.postgresql.org' 'Pin-Priority: 1' \
      > /etc/apt/preferences.d/pgdg-archive \
 && apt-get update --error-on=any \
 && pg_major="${pg_version%%.*}" \
 && apt-mark hold "postgresql-${pg_major}" "postgresql-${pg_major}-jit" "postgresql-client-${pg_major}" \
 && apt-get install -y "postgresql-${pg_major}-cron=${cron_package_version}" \
      "postgresql-${pg_major}-pgvector=${pgvector_package_version}" \
      "postgresql-${pg_major}-postgis-3=${postgis_package_version}" \
      "postgresql-${pg_major}-postgis-3-scripts=${postgis_package_version}" \
      wget \
 && wget https://github.com/tensorchord/VectorChord/releases/download/${vchord_version}/postgresql-${pg_major}-vchord_${vchord_version}-1_$(dpkg --print-architecture).deb \
 && apt-get install ./postgresql-${pg_major}-vchord_${vchord_version}-1_$(dpkg --print-architecture).deb \
 && rm postgresql-${pg_major}-vchord_1.1.1-1_$(dpkg --print-architecture).deb \
 && apt-get remove -y wget \
 && apt-mark unhold "postgresql-${pg_major}" "postgresql-${pg_major}-jit" "postgresql-client-${pg_major}" \
 && rm /etc/apt/sources.list.d/pgdg-archive.list /etc/apt/preferences.d/pgdg-archive \
 && rm -rf /var/lib/apt/lists/*
