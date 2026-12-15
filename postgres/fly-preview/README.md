# Shared preview PostgreSQL

Run the Deploy shared preview PostgreSQL workflow once in dockerfiles with a globally unique preview-only app name and the same Fly organization as the previews. Configure the repository/environment FLY_API_TOKEN secret first. The workflow provisions a single persistent volume, initialization password and PostgreSQL 18 Alpine machine. No public services are declared. Keep the machine running; use a dedicated preview organization. Do not reuse existing production apps or volumes.

The reusable Fly preview workflow calls create-preview-database via Fly SSH with the immutable numeric GitHub repository ID. The script provisions a restricted role and database, persists its random password on the database volume, and serializes concurrent provisioning. The app receives only its own DATABASE_URL. Database and role names are preview_<repository-id>. PR cleanup never removes this server, database or credentials. All PRs of one repo share data and migration state. Other repositories have separate databases and roles.

This is single-machine infrastructure with no HA. Back up or discard preview data as appropriate. Do not log the provisioning command output, which contains a password. Do not expose port 5432 publicly. The Fly org token is privileged; only trusted PRs are supported. Verify private IPv6 networking, SSH, role isolation, repeated provisioning, volume persistence and release migrations before wider use. No live provisioning has been performed.

The image uses postgres:18-alpine with Bash and util-linux for the provisioning script and file locking. The script uses the Alpine image's su-exec utility to run psql as postgres. Deploy onto a fresh preview volume; do not assume Debian-to-Alpine data directory migration is safe.
