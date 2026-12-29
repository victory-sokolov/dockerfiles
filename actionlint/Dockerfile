FROM alpine:3.23 AS download
ARG TARGETARCH
RUN case "$TARGETARCH" in \
      amd64) sha=8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8 ;; \
      arm64) sha=325e971b6ba9bfa504672e29be93c24981eeb1c07576d730e9f7c8805afff0c6 ;; \
      *) exit 1 ;; \
    esac \
    && wget -O /tmp/actionlint.tar.gz "https://github.com/rhysd/actionlint/releases/download/v1.7.12/actionlint_1.7.12_linux_${TARGETARCH}.tar.gz" \
    && echo "$sha  /tmp/actionlint.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/actionlint.tar.gz -C /tmp actionlint

FROM alpine:3.23
RUN apk add --no-cache shellcheck
COPY --from=download /tmp/actionlint /usr/local/bin/actionlint
WORKDIR /workspace
USER 1000:1000
ENTRYPOINT ["actionlint"]
