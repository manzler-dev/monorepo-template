#!/usr/bin/env bash
# ports.sh — write the local addresses of the stack to .env.ports.
#
# devports (from the dotfiles) gives each checkout a fixed block of ports.
# Each service has a fixed offset in the block. A worktree gets its own block,
# compose project and tmux session, so it can run next to the main checkout.
# Expo reads only its own directory, so the mobile values also go to
# apps/mobile/.env.development.local, which release builds do not read.
#
# Precedence in every app: the shell, then these files, then the app's .env.

set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)

command -v devports >/dev/null || {
  printf '\033[31mports: devports not found — install it from the dotfiles\033[0m\n' >&2
  exit 1
}
base=$(devports "$ROOT")

# Compose and tmux accept only some characters in a name.
name=template
if [ "$(dirname "$(git -C "$ROOT" rev-parse --path-format=absolute --git-common-dir)")" != "$ROOT" ]; then
  name="template-$(basename "$ROOT" | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9_\n' '-')"
fi

web=$base
api=$((base + 1))
metro=$((base + 2))
pg=$((base + 3))
pgadmin=$((base + 4))
smtp=$((base + 5))
mail=$((base + 6))
s3=$((base + 7))

header="# Made by ports.sh. Do not edit: the next run writes it again."

cat > "$ROOT/.env.ports" <<EOF
$header

COMPOSE_PROJECT_NAME=$name

WEB_PORT=$web
PORT=$api
RCT_METRO_PORT=$metro
PG_PORT=$pg
PGADMIN_PORT=$pgadmin
SMTP_PORT=$smtp
MAIL_PORT=$mail
S3_PORT=$s3

BETTER_AUTH_URL=http://localhost:$api
CLIENT_ORIGIN=http://localhost:$web
DATABASE_URL=postgresql://template:template@localhost:$pg/template
BUCKET_ENDPOINT=http://localhost:$s3
BUCKET_URL=http://localhost:$s3/template-local
EOF

cat > "$ROOT/apps/mobile/.env.development.local" <<EOF
$header

RCT_METRO_PORT=$metro
EXPO_PUBLIC_API_URL=http://localhost:$api
EOF
