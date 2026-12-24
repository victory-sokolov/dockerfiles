# syntax=docker/dockerfile:1
ARG ALPINE_VERSION=3.20

FROM alpine:${ALPINE_VERSION} AS downloader
ARG TARGETARCH
ARG TERRAFORM_VERSION=1.9.8
ARG TFLINT_VERSION=0.53.0
ARG TERRAFORM_DOCS_VERSION=0.19.0
ARG TRIVY_VERSION=0.77.0
RUN apk add --no-cache curl unzip tar
WORKDIR /out

RUN curl -fsSL -o tf.zip "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_${TARGETARCH}.zip" \
    && unzip tf.zip terraform

RUN curl -fsSL -o tflint.zip "https://github.com/terraform-linters/tflint/releases/download/v${TFLINT_VERSION}/tflint_linux_${TARGETARCH}.zip" \
    && unzip tflint.zip tflint

RUN curl -fsSL "https://github.com/terraform-docs/terraform-docs/releases/download/v${TERRAFORM_DOCS_VERSION}/terraform-docs-v${TERRAFORM_DOCS_VERSION}-linux-${TARGETARCH}.tar.gz" \
    | tar -xz terraform-docs

RUN case "${TARGETARCH}" in amd64) T=64bit;; arm64) T=ARM64;; *) exit 1;; esac \
    && curl -fsSL "https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/trivy_${TRIVY_VERSION}_Linux-${T}.tar.gz" \
    | tar -xz trivy

FROM alpine:${ALPINE_VERSION}
RUN apk add --no-cache bash git openssh-client ca-certificates jq make curl \
    && adduser -D -u 1000 tf
COPY --from=downloader /out/terraform /out/tflint /out/terraform-docs /out/trivy /usr/local/bin/

ENV TF_IN_AUTOMATION=1 \
    TF_PLUGIN_CACHE_DIR=/home/tf/.terraform.d/plugin-cache
RUN mkdir -p "$TF_PLUGIN_CACHE_DIR" && chown -R tf:tf /home/tf
USER tf
WORKDIR /workspace
CMD ["bash"]

# Included: terraform (incl. `terraform fmt`/`validate`), tflint (linter),
# trivy (security scan, successor to tfsec), terraform-docs, git, jq, make.
# Usage:
#   docker build -t tf-tools .
#   docker run --rm -v "$PWD":/workspace tf-tools terraform fmt -check -recursive
#   docker run --rm -v "$PWD":/workspace tf-tools sh -c 'tflint --init && tflint'
#   docker run --rm -v "$PWD":/workspace tf-tools trivy config .
