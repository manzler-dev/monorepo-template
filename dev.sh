#!/usr/bin/env bash
# dev.sh — start the stack in its own tmux session.
#
#   backend   docker logs | api
#   frontend  web         | mobile
#
# Starts detached — it never moves you. Jump there yourself:
#   tmux switch-client -t '=template:'

set -uo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
COMPOSE=(docker compose --env-file "$ROOT/.env.ports" -f "$ROOT/docker/docker-compose.yml")

step() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }
info() { printf '  %s\n' "$*"; }
die()  { printf '\033[31mdev: %s\033[0m\n' "$*" >&2; exit 1; }

jump_hint() {
  if [ -n "${TMUX:-}" ]; then
    info "jump there with: tmux switch-client -t '=$SESSION:'"
  else
    info "attach with:     tmux attach -t '=$SESSION:'"
  fi
}

command -v tmux >/dev/null || die "tmux not found"

step "Ports"
"$ROOT/ports.sh" || die "could not write .env.ports"
# shellcheck source=/dev/null
. "$ROOT/.env.ports"
info "block $WEB_PORT-$S3_PORT"
SESSION="${TEMPLATE_SESSION:-$COMPOSE_PROJECT_NAME}"

# A session target needs both the '=' and the trailing ':'. Bare -t
# prefix-matches, and '=' alone can lose to a window of the same name.
if tmux has-session -t "=$SESSION:" 2>/dev/null; then
  info "session '$SESSION' is already up"
  jump_hint
  exit 0
fi

MAIN=$(dirname "$(git -C "$ROOT" rev-parse --path-format=absolute --git-common-dir)")
if [ "$MAIN" != "$ROOT" ]; then
  step "Env files"
  # Keep a file that the worktree already has. ports.sh makes the generated
  # files.
  while IFS= read -r src; do
    rel="${src#"$MAIN"/}"
    [ -e "$ROOT/$rel" ] && continue
    cp "$src" "$ROOT/$rel" || die "could not copy $rel"
    info "copied $rel"
  done < <(find "$MAIN" \( -name node_modules -o -name .git -o -path "$MAIN/.claude" \) -prune -o -type f \
    -name '.env*' ! -name .env.example ! -name .env.ports \
    ! -name .env.development.local -print)
fi

if [ ! -e "$ROOT/node_modules/.modules.yaml" ] \
  || [ "$ROOT/pnpm-lock.yaml" -nt "$ROOT/node_modules/.modules.yaml" ]; then
  step "Dependencies"
  (cd "$ROOT" && pnpm install --frozen-lockfile) || die "pnpm install failed"
fi

step "Containers"
docker info >/dev/null 2>&1 || die "Docker is not responding"
# --wait blocks until the database healthcheck passes, so the api never starts
# against a database that does not accept connections yet.
"${COMPOSE[@]}" up --wait --wait-timeout 120 -d \
  || die "containers did not come up — check '${COMPOSE[*]} ps'"
info "database healthy"

# A new worktree starts with an empty database, and the api stops at startup
# without its tables. A new project has no migrations yet.
if [ -d "$ROOT/packages/api/drizzle" ]; then
  step "Migrations"
  (cd "$ROOT/packages/api" && pnpm exec drizzle-kit migrate) \
    || die "migrations failed"
fi

step "Session"
tmux new-session -d -s "$SESSION" -c "$ROOT" -n backend \
  || die "could not create session '$SESSION'"

p_docker=$(tmux list-panes -t "=$SESSION:backend" -F '#{pane_id}' | head -1)
p_api=$(tmux split-window -h -t "$p_docker" -c "$ROOT/packages/api" -P -F '#{pane_id}')
p_web=$(tmux new-window -d -t "=$SESSION:" -n frontend -c "$ROOT/apps/web" -P -F '#{pane_id}')
p_mobile=$(tmux split-window -h -t "$p_web" -c "$ROOT/apps/mobile" -P -F '#{pane_id}')

tmux select-layout -t "=$SESSION:backend"  even-horizontal
tmux select-layout -t "=$SESSION:frontend" even-horizontal

# send-keys rather than a pane command, so each server runs in a real
# interactive shell and keeps the PATH you normally develop with.
tmux send-keys -t "$p_docker" "${COMPOSE[*]} logs -f" Enter
tmux send-keys -t "$p_api"    "pnpm dev" Enter
tmux send-keys -t "$p_web"    "pnpm dev" Enter
tmux send-keys -t "$p_mobile" "pnpm dev" Enter

info "web       http://localhost:$WEB_PORT"
info "api       http://localhost:$PORT"
info "metro     http://localhost:$RCT_METRO_PORT"
info "postgres  localhost:$PG_PORT"
info "pgadmin   http://localhost:$PGADMIN_PORT"
info "mailpit   http://localhost:$MAIL_PORT"
info "s3        http://localhost:$S3_PORT"

step "Ready"
info "running detached in session '$SESSION'"
jump_hint
info "stop it with:    pnpm down"
