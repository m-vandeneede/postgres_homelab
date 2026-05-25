ARG pg_version=latest
FROM postgres:${pg_version}

ARG pg_version
ARG vchord_version=1.1.1

RUN apt-get update \
 && pg_major="${pg_version%%.*}" \
 && apt-get install -y postgresql-${pg_major}-cron postgresql-${pg_major}-pgvector wget \
 && wget https://github.com/tensorchord/VectorChord/releases/download/${vchord_version}/postgresql-${pg_major}-vchord_${vchord_version}-1_$(dpkg --print-architecture).deb \
 && apt-get install ./postgresql-${pg_major}-vchord_${vchord_version}-1_$(dpkg --print-architecture).deb \
 && rm postgresql-${pg_major}-vchord_1.1.1-1_$(dpkg --print-architecture).deb \
 && apt-get remove -y wget \
 && rm -rf /var/lib/apt/lists/*
