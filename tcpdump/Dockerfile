FROM alpine:3.25

RUN apk add --no-cache tcpdump libcap \
    && adduser -D -H -s /sbin/nologin tcpdump \
    && setcap cap_net_raw+ep /usr/bin/tcpdump

# Runs as an unprivileged user with only CAP_NET_RAW granted via file capabilities.
USER tcpdump

CMD ["tcpdump", "-i", "any"]
