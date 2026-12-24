# Terraform tools image

Lightweight Alpine image with Terraform (`fmt`, `validate`), TFLint, Trivy
(security scan), terraform-docs, git, jq and make. Runs as non-root user `tf`.

```sh
docker build -t tf-tools .
docker run --rm -v "$PWD":/workspace tf-tools terraform fmt -check -recursive
docker run --rm -v "$PWD":/workspace tf-tools sh -c 'tflint --init && tflint'
docker run --rm -v "$PWD":/workspace tf-tools trivy config .
```

Tool versions are build args (`TERRAFORM_VERSION`, `TFLINT_VERSION`,
`TERRAFORM_DOCS_VERSION`, `TRIVY_VERSION`).
