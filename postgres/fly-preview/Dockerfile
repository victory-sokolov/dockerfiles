FROM postgres:18-alpine

RUN apk add --no-cache bash util-linux

COPY create-database.sh /usr/local/bin/create-preview-database
RUN chmod 0755 /usr/local/bin/create-preview-database
