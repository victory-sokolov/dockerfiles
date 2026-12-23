FROM edoburu/pgbouncer:v1.26.2-p0

COPY --chown=postgres:postgres userlist.txt pgbouncer.ini /etc/pgbouncer/
RUN chmod 0600 /etc/pgbouncer/userlist.txt /etc/pgbouncer/pgbouncer.ini

CMD ["pgbouncer", "/etc/pgbouncer/pgbouncer.ini"]
