#!/usr/bin/env bash
# ============================================================================
#  Pi-3B full setup — Pi-hole + Honeygain (Docker) + optional EarnApp
#  Idempotent-ish, copy-paste friendly. Run from the repo root:
#
#      cp .env.example .env   # then edit .env
#      bash scripts/setup.sh                 # Pi-hole + Honeygain
#      bash scripts/setup.sh --with-earnapp  # also installs EarnApp (interactive)
#      bash scripts/setup.sh --yes           # skip the interactive ToS checklist
#
#  Run it as your normal Pi user (NOT with sudo — the script uses sudo itself).
#  Re-running is safe: compose files are regenerated and containers are only
#  recreated when their config actually changed.
#
#  What this script does NOT do:
#    - It does NOT bypass Honeygain/EarnApp anti-cheat or detection.
#      Bypassing those systems violates their Terms of Service and gets
#      accounts and IPs banned. The checklist below is the legitimate way
#      to keep your IP in good standing.
# ============================================================================

# Refuse to run under sh/dash (needs bash for arrays, [[ ]], process substitution)
if [ -z "${BASH_VERSION:-}" ]; then
  printf 'Run this script with bash:  bash scripts/setup.sh\n' >&2
  exit 1
fi
set -euo pipefail

WITH_EARNAPP=0
ASSUME_YES=0
for arg in "$@"; do
  case "$arg" in
    --with-earnapp) WITH_EARNAPP=1 ;;
    --yes|-y)       ASSUME_YES=1 ;;
    -h|--help)      sed -n '2,24p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg (try --help)" >&2; exit 1 ;;
  esac
done

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

log()  { printf '\033[0;32m[setup]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n'  "$*"; }
die()  { printf '\033[0;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

# Must run as the normal Pi user. `sudo bash scripts/setup.sh` would put the
# compose files and backups under /root instead of your home directory.
[ "$(id -u)" -ne 0 ] || die "Do not run with sudo/root — run as your Pi user: bash scripts/setup.sh"

# --- Load .env --------------------------------------------------------------
[ -f .env ] || die ".env not found. Run: cp .env.example .env  (then edit it)"
chmod 600 .env 2>/dev/null || true
set -a; # shellcheck disable=SC1091
# Strip trailing CR: .env may have CRLF endings if it was edited on Windows,
# which would otherwise silently corrupt every value (e.g. passwords).
source <(sed 's/\r$//' .env); set +a

TZ_VALUE="${TZ:-Asia/Dhaka}"
DEVICE_NAME="${DEVICE_NAME:-pi3b-server}"
: "${PIHOLE_PASSWORD:?Set PIHOLE_PASSWORD in .env}"
: "${HONEYGAIN_EMAIL:?Set HONEYGAIN_EMAIL in .env}"
: "${HONEYGAIN_PASS:?Set HONEYGAIN_PASS in .env}"
[[ "$PIHOLE_PASSWORD" != change-me* ]] || die "PIHOLE_PASSWORD is still the placeholder — edit .env first."
[[ "$HONEYGAIN_EMAIL" != you@example.com* && "$HONEYGAIN_EMAIL" != YOU@EMAIL.COM* ]] || die "HONEYGAIN_EMAIL is still the placeholder — edit .env first."
[[ "$HONEYGAIN_PASS" != your-honeygain-password* && "$HONEYGAIN_PASS" != YOUR_PASSWORD* ]] || die "HONEYGAIN_PASS is still the placeholder — edit .env first."
[[ "$HONEYGAIN_EMAIL" == *@*.* ]] || die "HONEYGAIN_EMAIL does not look like an email address: $HONEYGAIN_EMAIL"
[[ "$DEVICE_NAME" =~ ^[A-Za-z0-9._-]+$ ]] || die "DEVICE_NAME ('$DEVICE_NAME') may only contain letters, digits, dot, underscore and hyphen."
if [ "$DEVICE_NAME" = "pi3b-server" ]; then
  warn "DEVICE_NAME is still the example default 'pi3b-server'. If you run Honeygain on more than one device, give EACH device a UNIQUE name in .env (e.g. pi3b-bedroom, pi3b-livingroom) — duplicates get flagged."
fi

# Escape single quotes for safe inclusion in YAML single-quoted strings
yaml_sq() { printf "%s" "$1" | sed "s/'/''/g"; }
PIHOLE_PASSWORD_Y=$(yaml_sq "$PIHOLE_PASSWORD")
HONEYGAIN_EMAIL_Y=$(yaml_sq "$HONEYGAIN_EMAIL")
HONEYGAIN_PASS_Y=$(yaml_sq "$HONEYGAIN_PASS")
DEVICE_NAME_Y=$(yaml_sq "$DEVICE_NAME")
TZ_Y=$(yaml_sq "$TZ_VALUE")

# --- Legitimacy checklist (the honest anti-block strategy) ------------------
echo
echo "  Before deploying, confirm ALL of the following (Honeygain ToS):"
echo "    [1] This Pi is on a genuine residential internet connection"
echo "    [2] You are NOT behind a VPN, proxy, Tor or data-center/VPS IP"
echo "    [3] This Honeygain account is the only account on this IP, used by you"
echo "    [4] DEVICE_NAME ('$DEVICE_NAME') is unique — never reused on another device"
echo "    [5] You accept Honeygain/EarnApp Terms of Use (bandwidth sharing)"
echo
if [ "$ASSUME_YES" -ne 1 ]; then
  if ! read -r -p "  Confirm all of the above? [y/N] " reply; then
    die "Aborted — no confirmation received. Confirm the checklist above, or pass --yes if you already checked it."
  fi
  [[ "$reply" =~ ^[yY]$ ]] || die "Aborted — fix the above first, otherwise your IP/account will be blocked."
fi

# --- System packages ----------------------------------------------------------
log "Updating system packages…"
# DPkg::Lock::Timeout: on a freshly booted Pi, unattended-upgrades often holds
# the dpkg lock for a while — wait for it instead of failing immediately.
APT_OPTS=(-o DPkg::Lock::Timeout=180)
sudo apt-get "${APT_OPTS[@]}" update
sudo DEBIAN_FRONTEND=noninteractive apt-get "${APT_OPTS[@]}" full-upgrade -y
# qemu-user-static + binfmt-support: PERSISTENT amd64 emulation. The binfmt
# registration is restored at every boot by binfmt-support. (A one-off
# tonistiigi/binfmt registration alone is lost on reboot and Honeygain then
# dies with "exec format error" after every power cycle.)
sudo DEBIAN_FRONTEND=noninteractive apt-get "${APT_OPTS[@]}" install -y \
  curl ca-certificates wget qemu-user-static binfmt-support
sudo timedatectl set-timezone "$TZ_VALUE"
sudo timedatectl set-ntp true

# --- Docker -------------------------------------------------------------------
if ! command -v docker >/dev/null 2>&1; then
  log "Installing Docker…"
  curl -fsSL https://get.docker.com | sudo sh
fi
sudo usermod -aG docker "${USER:-$(id -un)}" || true
sudo systemctl enable --now docker

# Ensure the Compose v2 plugin exists (a docker.io apt install lacks it)
if ! docker compose version >/dev/null 2>&1 && ! sudo docker compose version >/dev/null 2>&1; then
  log "Installing Docker Compose plugin…"
  curl -fsSL https://get.docker.com | sudo sh
fi

# Prefer rootless docker if the current shell already has group access,
# otherwise fall back to sudo for this run. ($DOCKER is intentionally unquoted)
DOCKER="docker"
docker info >/dev/null 2>&1 || DOCKER="sudo docker"

# --- amd64 emulation for Honeygain (image is amd64-only) ---------------------
log "Enabling amd64 emulation (binfmt/QEMU)…"
$DOCKER run --privileged --rm tonistiigi/binfmt --install amd64
if $DOCKER run --rm --platform linux/amd64 hello-world >/dev/null 2>&1; then
  log "amd64 emulation verified (hello-world ran)."
else
  warn "amd64 hello-world test failed — Honeygain will NOT start. Make sure qemu-user-static + binfmt-support are installed, reboot once, then re-run this script."
fi

# --- Pi-hole ------------------------------------------------------------------
PIHOLE_DIR="$HOME/docker/pihole"
mkdir -p "$PIHOLE_DIR"
cat > "$PIHOLE_DIR/docker-compose.yml" <<YAML
services:
  pihole:
    container_name: pihole
    image: pihole/pihole:latest
    ports:
      - "53:53/tcp"
      - "53:53/udp"
      - "80:80/tcp"
    environment:
      TZ: '${TZ_Y}'
      FTLCONF_webserver_api_password: '${PIHOLE_PASSWORD_Y}'
      FTLCONF_dns_upstreams: '1.1.1.1;8.8.8.8'
      # Required on Docker's default bridge network, otherwise FTL refuses
      # DNS queries arriving via the published port from LAN clients.
      FTLCONF_dns_listeningMode: 'ALL'
    volumes:
      - './etc-pihole:/etc/pihole'
      - './etc-dnsmasq.d:/etc/dnsmasq.d'
    restart: unless-stopped
    logging:
      driver: json-file
      options:
        max-size: "10m"
        max-file: "3"
YAML

# --- Honeygain -----------------------------------------------------------------
HONEYGAIN_DIR="$HOME/docker/honeygain"
mkdir -p "$HONEYGAIN_DIR"
cat > "$HONEYGAIN_DIR/docker-compose.yml" <<YAML
services:
  honeygain:
    container_name: honeygain
    image: honeygain/honeygain:latest
    platform: linux/amd64
    # argv list — robust against special characters in passwords
    command:
      - '-tou-accept'
      - '-email'
      - '${HONEYGAIN_EMAIL_Y}'
      - '-pass'
      - '${HONEYGAIN_PASS_Y}'
      - '-device'
      - '${DEVICE_NAME_Y}'
    restart: unless-stopped
    logging:
      driver: json-file
      options:
        max-size: "10m"
        max-file: "3"
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 512M
YAML

# Compose files contain credentials (Pi-hole password, Honeygain -pass argv)
chmod 600 "$PIHOLE_DIR/docker-compose.yml" "$HONEYGAIN_DIR/docker-compose.yml"

# Fail fast if the generated compose files are invalid, before touching containers
( cd "$PIHOLE_DIR"   && $DOCKER compose config -q ) || die "Generated Pi-hole compose is invalid — check ~/docker/pihole/docker-compose.yml"
( cd "$HONEYGAIN_DIR" && $DOCKER compose config -q ) || die "Generated Honeygain compose is invalid — check ~/docker/honeygain/docker-compose.yml"

log "Starting Pi-hole…"
( cd "$PIHOLE_DIR"   && $DOCKER compose up -d )
log "Starting Honeygain…"
( cd "$HONEYGAIN_DIR" && $DOCKER compose up -d )

# --- EarnApp (optional, interactive) -------------------------------------------
if [ "$WITH_EARNAPP" -eq 1 ]; then
  log "Installing EarnApp (official installer — follow the prompts)…"
  wget -qO /tmp/earnapp.sh https://brightdata.com/static/earnapp/install.sh
  sudo bash /tmp/earnapp.sh
  log "Pair the device with:  earnapp register"
fi

# --- Verification ---------------------------------------------------------------
echo
log "Done. Status:"
$DOCKER ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'
echo
PI_IP="$(hostname -I 2>/dev/null | awk '{print $1}' || true)"
[ -n "$PI_IP" ] || PI_IP="$(hostname).local"
echo "  Pi-hole admin : http://${PI_IP}/admin"
echo "  Honeygain     : check your dashboard — device '${DEVICE_NAME}' should appear as running"
[ "$WITH_EARNAPP" -eq 1 ] && echo "  EarnApp       : earnapp status   /   pair with: earnapp register"
echo
warn "If Pi-hole fails with port 53 in use: sudo ss -tulpn | grep ':53'"
warn "Re-login (or 'newgrp docker') so 'docker' works without sudo."
