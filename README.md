# Dockerfiles
Dockerfiles that I use for development

## Install images locally

Run `make install` from the repository root with Docker and `fzf` installed. Search for a Dockerfile or Compose file, press Enter to select it, or press Esc to cancel.

A Dockerfile builds locally with the tag `dockerfiles/<directory>:latest`, using hyphens for nested directory separators and the Dockerfile suffix as the tag for variants such as `Dockerfile.prod`. A Compose file requires the Docker Compose plugin and pulls registry images and builds local service images without starting containers. Templates that depend on application files or environment settings still need those inputs.

## On-demand CLI tools

Build a CLI image from this repository's root. Set `tool` to `actionlint`,
`dotenv-linter`, `img2pdf`, or `tokei`.

```bash
tool=actionlint
docker build -t "dockerfiles/$tool" "$tool"
```

Run the tools from the project or input directory. Use a writable mount for PDF
output. The container runs with your user and group IDs so you can edit the
generated file on the host.

```bash
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/workspace:ro" dockerfiles/actionlint
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/workspace:ro" dockerfiles/dotenv-linter check .env.example
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/workspace:ro" dockerfiles/tokei .
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/workspace" dockerfiles/img2pdf scan.jpg -o scan.pdf
```

## Node.js / Next.js Fly.io PR previews

The [node/fly-preview](node/fly-preview) bundle runs a normal Node.js or Bun application without a Cloudflare adapter. It leaves existing Dockerfiles and production deployments unchanged.

### One-time setup

1. Install flyctl and sign in with `fly auth login`.
2. Create a dedicated preview organization in Fly.io, configure billing and inspect current quotas. Automatic stop reduces compute usage, but storage, builds and traffic may still incur charges.
3. Create an organization-scoped token using `fly tokens create org --help` and the appropriate organization/expiry options. App-scoped deploy tokens cannot create arbitrary review apps. Store the token securely.
4. In each consuming repository, configure Actions secret FLY_API_TOKEN and Actions variable FLY_PREVIEW_ORG (the organization slug). For example:

```bash
REPO=your-owner/your-project
gh secret set FLY_API_TOKEN --repo "$REPO"
gh variable set FLY_PREVIEW_ORG --body your-preview-org --repo "$REPO"
gh label create preview --repo "$REPO" --color 0E8A16
```

Use the generic scripts repository secret CLI to distribute credentials to explicitly selected trusted repositories. Never share production tokens with previews.

### Add to a project

Copy only [caller.yml](node/fly-preview/caller.yml) to .github/workflows/fly-preview.yml in the application repository. The centralized [github-actions workflow](https://github.com/victory-sokolov/github-actions/pull/60) downloads the other templates automatically at deployment time. No Dockerfile, Fly TOML or preview ignore file needs to be committed to applications that use the defaults.

| Central template | Temporary runner filename |
| --- | --- |
| node/fly-preview/Dockerfile | Dockerfile.preview |
| node/fly-preview/fly.toml | fly.preview.toml |
| node/fly-preview/dockerignore.example | Dockerfile.preview.dockerignore |

Merge this Dockerfiles PR before github-actions PR #60. The caller uses the centralized workflow on main. To pin the template version, set templates-ref to a reviewed commit SHA in the caller's with block. Existing project-owned files at these paths are not overwritten. The workflow merges existing .dockerignore rules into a generated preview ignore file and reapplies common credential exclusions. Review all project-specific credential filenames and exclude them; an existing Dockerfile.preview.dockerignore is a complete override. For custom infrastructure, commit only fly.preview.toml. For entirely project-owned deployment files, set use-templates to false.

Do not copy production secrets into the build context.

The app must have package.json, a Bun lockfile and a start script that listens on 0.0.0.0:3000 (or adjust both PORT and internal_port in Fly config). The default build script is build. No changes to next.config are needed for a normal Next.js server. The template retains installed dependencies and build output, deliberately favoring compatibility over minimum image size.

Bun is the only package manager. Node defaults to the latest Node.js 24 patch release in the bookworm-slim image and can be overridden. Bun is pinned to oven/bun:1.5.0 and should be bumped deliberately. Node's floating minor tag requires a fresh base-image pull to pick up updates; use docker build --pull for local builds. For apps without a build step, set BUILD_SCRIPT to an empty string. Override START_SCRIPT to select another package script. These settings can be supplied under [build.args] in fly.preview.toml, e.g.:

```toml
[build.args]
  BUILD_SCRIPT = "build"
  START_SCRIPT = "start"
  NODE_VERSION = "24"
```

This is not a universal Dockerfile for Python, native system dependencies, all monorepos or apps that require special build-time configuration. Such apps can provide their own Dockerfile and still use the reusable Fly workflow. The config input allows a different Fly configuration file. Do not place secrets in build args. Build-time secrets are not automated in this initial template; apps that require them need a reviewed BuildKit secret-mount strategy before rollout.

### Runtime environment

For a Bun/Turborepo monorepo, opt in to workspace pruning and choose the existing package scripts in the application-owned Fly config:

```toml
[build.args]
BUN_VERSION = "1.5.0"
PREVIEW_WORKSPACES = "@example/api @example/web"
NEXT_CACHE_DIR = "/app/apps/web/.next/cache"
BUILD_SCRIPT = "build:preview"
START_SCRIPT = "start:preview"
```

The workspace names are space-separated Turbo package names. Turbo prunes the selected packages and their dependencies before frozen installation. With no workspace names, the existing single-package build remains unchanged. Bun defaults to 1.5.0, and the Next cache directory defaults to /app/.next/cache. Both can be overridden per project.

Optional repository Actions secret FLY_PREVIEW_SECRETS uses the upstream review action's space-separated KEY=VALUE format. For example, with placeholder values and no spaces:

```text
DATABASE_URL=postgresql://preview_user:REPLACE@preview-db.example.com/preview BETTER_AUTH_SECRET=REPLACE
```

Do not use this format for values containing whitespace or shell metacharacters without verifying upstream handling. Use preview-only database accounts and synthetic data; provision and migrate the database independently. Per-PR auth origins, OAuth callbacks and build-time public URLs are application-specific and not injected automatically.

### Preview lifecycle

Open a trusted same-repository PR and add the preview label. The reusable workflow calls [superfly/fly-pr-review-apps](https://github.com/superfly/fly-pr-review-apps), which creates/updates a uniquely named Fly app and destroys it on close. The fly.toml template requests one shared CPU, 1 GB RAM, Frankfurt, automatic start/stop and HTTPS; the action disables high availability. Check actual machine count after deployment. The GitHub deployment environment shows the URL in the PR interface; the workflow does not post a custom comment. The environment record may remain after the Fly app is destroyed. Removing the label does not destroy the app. Fork/Dependabot PRs are excluded. The label is not a security boundary: PR code can access preview secrets. Keep preview URLs private or add access control if needed; default Fly URLs are public.

### Validate before rollout

For optional local validation only, download the templates from a reviewed revision into a disposable checkout of the consuming project. Then run:

```bash
docker build -f Dockerfile.preview -t app-preview .
docker run --rm -p 3000:3000 app-preview
# In another terminal:
curl -I http://localhost:3000
fly config validate --config fly.preview.toml
```

Supply preview-only runtime variables with docker run --env-file if necessary. Check the first PR's build, HTTP response, auth/database behavior, memory, sleep/wake, redeployment and deletion on close. If cleanup fails, verify the preview name and organization before manually destroying it. No Fly deployment or Docker build has been executed as part of this initial template.

### Automatic GHCR publishing

The caller workflow [.github/workflows/publish-fly-preview.yml](.github/workflows/publish-fly-preview.yml) delegates to the existing reusable [docker-ghcr.yml](https://github.com/victory-sokolov/github-actions/blob/main/.github/workflows/docker-ghcr.yml). It publishes exactly one image: `ghcr.io/victory-sokolov/fly-preview`, with linux/amd64 and linux/arm64 variants under the same image name. On main it publishes latest and a commit-specific sha tag using the shared workflow's default tagging policy.

The published target is the Dockerfile's `base` stage (Node.js 24 and Bun 1.5.0), not the final application runner. The final stage requires a consuming application's package.json, lockfile, source and build output, which are not present in the dockerfiles repository. The publishing job therefore needs no dummy app and never builds the other Dockerfiles. The image is a reusable base, not a standalone web application. Fly preview deployments continue to retrieve the centralized Dockerfile and build each application's own image; they do not depend on the GHCR package yet.

Publishing triggers on main when node/fly-preview/Dockerfile or the publishing workflow changes. To refresh the floating Node base image without a source change, run the workflow manually on main from the Actions tab. The job uses GITHUB_TOKEN with contents: read and packages: write; no Fly token or extra registry token is needed. If the GHCR package already exists, grant this repository Actions write access to it. Newly created packages may be private; explicitly configure package visibility/access before consuming the image from other projects.

Example after publishing and granting read access:

```bash
docker pull ghcr.io/victory-sokolov/fly-preview:latest
docker run --rm ghcr.io/victory-sokolov/fly-preview:latest node --version
docker run --rm ghcr.io/victory-sokolov/fly-preview:latest bun --version
```

The publishing workflow has not yet been executed; verify the package, tags and both platforms after merging.

### Optional dotenvx local environment

The shared workflow can opt into a fully encrypted root `.env.local` and pass `DOTENV_PRIVATE_KEY_LOCAL` via a BuildKit secret mount during build and a Fly runtime secret. Never copy `.env.keys` or plaintext credentials. Use explicit dotenvx `-f .env.local` build/start scripts and preview-only remote service endpoints; localhost database URLs are not suitable. The workflow validates the encrypted file before allowing it into the build context. Existing generic runtime secret support remains optional for other consumers.

### Preview build caching

The default single-package Dockerfile copies package.json and bun.lock before application source, preserving the dependency layer across source-only changes. Bun downloads use a locked BuildKit cache mount. Next.js uses a separate locked cache mount at /app/.next/cache; the reusable workflow passes PREVIEW_CACHE_SCOPE as the unique Fly app name to isolate compilation caches between PRs. Keep DOTENV_BUILD_CACHE_KEY as a nonsecret per-run invalidator for the secret-dependent build step. The private key remains a BuildKit secret, not a build argument. Cache persistence depends on the remote builder; no guaranteed speedup or measured timing is claimed. Projects needing workspace manifests, patches or source-dependent install scripts should provide their own Dockerfile. The template requires the text bun.lock file.
