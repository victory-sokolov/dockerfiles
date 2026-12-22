FROM alpine:3.25

RUN apk add --no-cache tcpdump

# Needs CAP_NET_RAW / root; run with --net=container:<target>.
USER root

CMD ["tcpdump", "-i", "any"]
