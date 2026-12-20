#!/usr/bin/env bash
# NixOS-VM в Lima с конфигом .#lima; на маке нужен только brew.
#   install.sh [boot|switch]
# При создании VM: NAME (lima), CPUS (4), MEMORY (8), DISK (64), SSH_PORT (60022).
set -euo pipefail

NAME=${NAME:-lima}
CPUS=${CPUS:-4}
MEMORY=${MEMORY:-8}
DISK=${DISK:-64}
SSH_PORT=${SSH_PORT:-60022}
MODE=${1:-boot}
TEMPLATE=https://raw.githubusercontent.com/nixos-lima/nixos-lima/master/nixos.yaml
REPO=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)
GUEST_DIR=/tmp/dot-nix

case $MODE in
boot | switch) ;;
*)
  echo "usage: $0 [boot|switch]" >&2
  exit 2
  ;;
esac

log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
# /bin/sh: zsh из user.shell появится только после пересборки
guest() { limactl shell --shell /bin/sh --workdir / "$NAME" -- "$@"; }

if ! command -v limactl >/dev/null; then
  log "brew install lima"
  brew install lima
fi

# RDP-клиент для xrdp в госте
if ! brew list --cask windows-app >/dev/null 2>&1 && [ ! -d "/Applications/Windows App.app" ]; then
  log "brew install --cask windows-app"
  brew install --cask windows-app
fi

status=$(limactl list --format '{{.Status}}' "$NAME" 2>/dev/null || true)
case $status in
"")
  # /home/andrei вместо /home/andrei.linux; постоянный порт ssh для ~/.ssh/config
  log "создаю инстанс $NAME из образа nixos-lima"
  limactl start --yes --name="$NAME" \
    --cpus="$CPUS" --memory="$MEMORY" --disk="$DISK" \
    --set ".user.name = \"andrei\" | .user.uid = 501 | .user.home = \"/home/andrei\" | .user.shell = \"/run/current-system/sw/bin/zsh\" | .ssh.localPort = $SSH_PORT" \
    "$TEMPLATE"
  ;;
Running) ;;
*)
  log "запускаю $NAME"
  limactl start "$NAME"
  ;;
esac

# sudo в конфиге с паролем, а lima-init создаёт пользователя без него:
# задаём до пересборки, пока sudo из образа пускает без пароля
if ! guest sudo sh -c 'passwd -S andrei | grep -q "^andrei P "'; then
  log "у andrei нет пароля — задай его (понадобится для sudo)"
  until guest sudo passwd andrei; do :; done
fi

# без .git, чтобы sudo nix не ругался на владельца репо
log "копирую репозиторий в $NAME:$GUEST_DIR"
(cd "$REPO" && git ls-files -z --cached --others --exclude-standard |
  COPYFILE_DISABLE=1 tar --null -T - --no-mac-metadata --no-xattrs -cf -) |
  guest sh -c "rm -rf $GUEST_DIR && mkdir -p $GUEST_DIR && tar -xf - -C $GUEST_DIR"

log "nixos-rebuild $MODE --flake .#lima"
guest sudo env NIX_CONFIG='experimental-features = nix-command flakes' \
  nixos-rebuild "$MODE" --flake "path:$GUEST_DIR#lima"

# забрать lock, если он обновился в VM
guest cat "$GUEST_DIR/flake.lock" >"$REPO/flake.lock.lima"
if cmp -s "$REPO/flake.lock" "$REPO/flake.lock.lima"; then
  rm "$REPO/flake.lock.lima"
else
  mv "$REPO/flake.lock.lima" "$REPO/flake.lock"
  log "flake.lock обновлён — закоммить его"
fi

if [ "$MODE" = boot ]; then
  log "перезагружаю $NAME"
  limactl restart "$NAME"
fi

log "готово: limactl shell $NAME  (или ssh lima, см. README)"
