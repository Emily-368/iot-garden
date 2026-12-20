#!/usr/bin/env bash
# Pull the latest code from GitHub and apply whatever changed.
#
#   ./update.sh         update only what changed since the last successful update
#   ./update.sh --all   reinstall everything and reflash the Arduino
#
# - Pi code changed      -> restart the bridge service
# - Service file changed -> reinstall it into systemd
# - Arduino sketch changed -> compile and flash it over USB from the Pi
#   (skipped when the bridge reads the ESP32 instead: GARDEN_INPUT=mqtt)
# - KiCad and SolidWorks files -> never downloaded (see SKIP_DIRS)
#
# Run this on the Pi only: it removes the SKIP_DIRS folders from the clone it
# runs in. They stay on GitHub and on the Mac.
#
# If a run fails part-way (e.g. the flash), just run it again: it picks up
# where the last successful update left off.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKETCH_DIR="$REPO_DIR/arduino/iot_garden"
FQBN="arduino:avr:uno"
SERVICE="garden-bridge"
ENV_FILE="/etc/default/garden-bridge"
APPLIED_FILE="$REPO_DIR/.git/garden-applied"   # the commit the last successful update applied
export PATH="$HOME/.local/bin:$PATH"   # where arduino-cli is installed

# Top-level folders the Pi doesn't need. Names must match the repo exactly,
# including capitals.
SKIP_DIRS=("KiCad" "SolidWorks")

cd "$REPO_DIR"

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "update.sh is for the Pi. On this computer, use: git pull"
  exit 1
fi

FORCE=0
[[ "${1:-}" == "--all" ]] && FORCE=1

# Use the same serial port and input as the bridge
PORT="/dev/ttyACM0"
INPUT="serial"
if [[ -r "$ENV_FILE" ]]; then
  PORT="$(sed -n 's/^GARDEN_SERIAL_PORT=//p' "$ENV_FILE" | tail -n1)"
  PORT="${PORT:-/dev/ttyACM0}"
  INPUT="$(sed -n 's/^GARDEN_INPUT=//p' "$ENV_FILE" | tail -n1)"
  INPUT="${INPUT:-serial}"
fi

BEFORE_PULL="$(git rev-parse HEAD)"

# Keep SKIP_DIRS out of the working folder (Git calls this a sparse checkout).
# Everything else in the repo, including new folders, is still checked out.
git config core.sparseCheckout true
git config core.sparseCheckoutCone false
{ echo "/*"; printf '!/%s/\n' "${SKIP_DIRS[@]}"; } | git sparse-checkout set --stdin

# The filter makes Git download a file's contents only when it is checked out,
# so skipped folders aren't downloaded either. Git remembers it for later
# fetches. The change summary is off because it would read every changed file,
# which would download the skipped ones after all.
git config merge.stat false
echo "Pulling from GitHub..."
git fetch --filter=blob:none origin
git merge --ff-only '@{upstream}'
NEW="$(git rev-parse HEAD)"

# Compare against the last commit that was fully applied, not the last pull.
# Otherwise a run that failed after pulling would look "up to date" next time.
if [[ ! -s "$APPLIED_FILE" ]]; then
  echo "$BEFORE_PULL" > "$APPLIED_FILE"
fi
OLD="$(cat "$APPLIED_FILE")"
if ! git cat-file -e "${OLD}^{commit}" 2>/dev/null; then
  echo "Can't find the last applied version; applying everything."
  FORCE=1
  OLD="$NEW"
fi

if [[ $FORCE == 0 && "$OLD" == "$NEW" ]]; then
  echo "Already up to date."
  exit 0
fi

# True if any of the given paths changed in this pull (or --all was used)
changed() { [[ $FORCE == 1 ]] || ! git diff --quiet "$OLD" "$NEW" -- "$@"; }

# Python environment
if [[ ! -x venv/bin/python ]]; then
  echo "Creating Python environment..."
  python3 -m venv venv
  FORCE_REQS=1
fi
if [[ ${FORCE_REQS:-0} == 1 ]] || changed pi/requirements.txt; then
  echo "Installing Python packages..."
  ./venv/bin/pip install -q -r pi/requirements.txt
fi

# systemd service
if changed pi/garden-bridge.service; then
  echo "Installing $SERVICE service..."
  sed -e "s|CHANGE_ME_USER|$USER|g" -e "s|CHANGE_ME_DIR|$REPO_DIR|g" \
    pi/garden-bridge.service | sudo tee "/etc/systemd/system/$SERVICE.service" > /dev/null
  sudo systemctl daemon-reload
  sudo systemctl enable "$SERVICE"
fi

# Arduino sketch (the bridge must release the serial port while flashing)
if [[ "$INPUT" == "mqtt" ]]; then
  if changed arduino/; then
    echo "Skipping the Arduino flash: the bridge reads the ESP32 (GARDEN_INPUT=mqtt)."
  fi
elif changed arduino/; then
  echo "Flashing Arduino on $PORT..."
  sudo systemctl stop "$SERVICE" || true
  if ! arduino-cli compile --upload --fqbn "$FQBN" -p "$PORT" "$SKETCH_DIR"; then
    echo "Arduino upload failed. Restarting the bridge with the old sketch still running."
    sudo systemctl start "$SERVICE"
    exit 1
  fi
fi

# Restart the bridge if anything it depends on changed
if changed pi/ arduino/; then
  echo "Restarting $SERVICE..."
  sudo systemctl restart "$SERVICE"
fi

echo "$NEW" > "$APPLIED_FILE"
echo "Done. Now running: $(git log -1 --format='%h %s')"
