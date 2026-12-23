FROM postgres:18-alpine

RUN apk add --no-cache aws-cli gzip

COPY config/backup/backup.sh /usr/local/bin/backup.sh
COPY config/backup/run-backups.sh /usr/local/bin/run-backups.sh
RUN chmod 0755 /usr/local/bin/backup.sh /usr/local/bin/run-backups.sh

USER postgres

ENTRYPOINT ["/usr/local/bin/run-backups.sh"]
