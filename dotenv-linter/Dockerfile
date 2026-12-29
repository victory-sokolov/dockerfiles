FROM alpine:3.23 AS download
ARG TARGETARCH
RUN case "$TARGETARCH" in \
      amd64) arch=x86_64; sha=88a9f2ccfbfea621e5b4691246c419de71d79c7596def888849496695cd8a082 ;; \
      arm64) arch=aarch64; sha=819153e4f43ce016ebd076653e611431d5207e4fa5623a83028dfca92b1c3201 ;; \
      *) exit 1 ;; \
    esac \
    && wget -O /tmp/dotenv-linter.tar.gz "https://github.com/dotenv-linter/dotenv-linter/releases/download/v4.0.0/dotenv-linter-alpine-${arch}.tar.gz" \
    && echo "$sha  /tmp/dotenv-linter.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/dotenv-linter.tar.gz -C /tmp

FROM alpine:3.23
COPY --from=download /tmp/dotenv-linter /usr/local/bin/dotenv-linter
WORKDIR /workspace
USER 1000:1000
ENTRYPOINT ["dotenv-linter"]
