#!/usr/bin/env bash
set -euo pipefail

OUT_DIR="${1:-captures_out}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ "${CI:-}" == "true" && -d "/Applications/Xcode_27.2.app" ]]; then
  echo "==> Selecting Xcode 27.2 (/Applications/Xcode_27.2.app)"
  sudo xcode-select -s /Applications/Xcode_27.2.app
fi

echo "==> Host Environment"
sw_vers
xcodebuild -version
swift --version

mkdir -p "$OUT_DIR"
ABS_OUT_DIR="$(cd "$OUT_DIR" && pwd)"

SCREENS=(
  "01_liquid_glass"
  "02_system_settings"
  "03_controls_and_menus"
  "04_search_and_inputs"
  "05_collections"
  "06_indicators_and_empty"
  "07_presentations"
)
APPEARANCES=("light" "dark")

echo "==> [1/3] Capturing native macOS 27 screens (@2x Retina)"
swift run -c release HigMacCapture --output "$ABS_OUT_DIR/macos-27"

echo "==> [2/3] Generating Xcode project & building TesseraHigApp for iOS Simulator"
if ! command -v xcodegen >/dev/null 2>&1; then
  brew install xcodegen
fi
xcodegen generate

DERIVED_DATA="$ROOT_DIR/build/DerivedData"
xcodebuild build \
  -project TesseraHigReference.xcodeproj \
  -scheme TesseraHigApp \
  -destination "generic/platform=iOS Simulator" \
  -configuration Release \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY=""

APP_PATH="$(find "$DERIVED_DATA/Build/Products/Release-iphonesimulator" -maxdepth 1 -name "TesseraHigApp.app" | head -n 1)"
if [[ -z "$APP_PATH" || ! -d "$APP_PATH" ]]; then
  echo "ERROR: Built TesseraHigApp.app not found!" >&2
  exit 1
fi
echo "==> Built simulator app: $APP_PATH"

select_simulator() {
  local family="$1"
  python3 - "$family" <<'PY'
import json, subprocess, sys

family = sys.argv[1]
raw = subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "-j"], text=True)
data = json.loads(raw)

candidates = []
for runtime, devices in data.get("devices", {}).items():
    if "iOS-27" not in runtime and "iOS 27" not in runtime:
        continue
    # Prefer 27.2 > 27.0 > others
    rt_score = 30 if "27-2" in runtime else (20 if "27-0" in runtime else 10)
    for d in devices:
        if not d.get("isAvailable", False):
            continue
        name = d.get("name", "")
        if family == "iphone" and "iPhone" in name and "Duo" not in name:
            name_score = (
                100 if name == "iPhone 18 Pro" else
                90 if "iPhone 18 Pro" in name else
                80 if name == "iPhone 17 Pro" else
                70 if "Pro" in name else
                50
            )
            candidates.append((rt_score + name_score, name, runtime, d["udid"]))
        elif family == "ipad" and "iPad" in name:
            name_score = (
                100 if "iPad Pro 11-inch" in name else
                90 if "iPad Air 11-inch" in name else
                80 if "iPad Pro" in name else
                50
            )
            candidates.append((rt_score + name_score, name, runtime, d["udid"]))

if not candidates:
    # Fallback to any available iOS runtime
    for runtime, devices in data.get("devices", {}).items():
        if "iOS" not in runtime:
            continue
        for d in devices:
            if not d.get("isAvailable", False):
                continue
            name = d.get("name", "")
            if family == "iphone" and "iPhone" in name:
                candidates.append((1, name, runtime, d["udid"]))
            elif family == "ipad" and "iPad" in name:
                candidates.append((1, name, runtime, d["udid"]))

if not candidates:
    sys.exit(f"No available simulator found for {family}")

candidates.sort(key=lambda item: item[0], reverse=True)
best = candidates[0]
print(f"{best[3]}|{best[1]}|{best[2]}")
PY
}

capture_simulator_target() {
  local family="$1"
  local target_subdir="$2"
  local target_out="$ABS_OUT_DIR/$target_subdir"
  mkdir -p "$target_out"

  xcrun simctl shutdown all >/dev/null 2>&1 || true

  local info
  info="$(select_simulator "$family")"
  local udid="${info%%|*}"
  local rest="${info#*|}"
  local sim_name="${rest%%|*}"
  local sim_runtime="${rest#*|}"

  echo "==> Booting $sim_name ($udid) on $sim_runtime -> $target_subdir"
  xcrun simctl boot "$udid" || true
  xcrun simctl bootstatus "$udid" -b

  xcrun simctl status_bar "$udid" override \
    --time "9:41" \
    --dataNetwork wifi \
    --wifiMode active \
    --wifiBars 3 \
    --cellularMode active \
    --cellularBars 4 \
    --batteryState charged \
    --batteryLevel 100 >/dev/null 2>&1 || true

  xcrun simctl install "$udid" "$APP_PATH"
  local data_dir
  data_dir="$(xcrun simctl get_app_container "$udid" com.tessera.hig.reference data)"
  local ipc_dir="$data_dir/Documents/hig_ipc"
  rm -rf "$ipc_dir"
  mkdir -p "$ipc_dir"

  xcrun simctl ui "$udid" appearance light || true
  SIMCTL_CHILD_HIG_AUTOMATION=1 xcrun simctl launch "$udid" com.tessera.hig.reference

  echo "    Waiting for TesseraHigApp automation handshake..."
  local waited=0
  while [[ ! -f "$ipc_dir/booted.ok" ]]; do
    sleep 0.2
    waited=$((waited + 1))
    if [[ $waited -ge 150 ]]; then
      echo "ERROR: Timeout waiting for booted.ok in $ipc_dir" >&2
      exit 1
    fi
  done

  if [[ -f "$ipc_dir/design_tokens.json" ]]; then
    cp "$ipc_dir/design_tokens.json" "$target_out/design_tokens.json"
  fi

  local seq=1
  for appearance in "${APPEARANCES[@]}"; do
    xcrun simctl ui "$udid" appearance "$appearance" || true
    sleep 0.35
    for screen in "${SCREENS[@]}"; do
      local tmp_req="$ipc_dir/request.json.tmp"
      printf '{"seq":%d,"screen":"%s","appearance":"%s"}\n' "$seq" "$screen" "$appearance" > "$tmp_req"
      mv "$tmp_req" "$ipc_dir/request.json"

      local ack_wait=0
      while [[ ! -f "$ipc_dir/ack_${seq}.txt" ]]; do
        sleep 0.1
        ack_wait=$((ack_wait + 1))
        if [[ $ack_wait -ge 150 ]]; then
          echo "ERROR: Timeout waiting for ack_${seq}.txt ($screen $appearance)" >&2
          exit 1
        fi
      done

      # Allow backboardd compositor one extra beat before reading IOSurface screenshot
      sleep 0.2
      local base="${screen}_${appearance}"
      xcrun simctl io "$udid" screenshot --type=png "$target_out/${base}.png" >/dev/null
      if [[ -f "$ipc_dir/layout_${seq}.json" ]]; then
        cp "$ipc_dir/layout_${seq}.json" "$target_out/${base}.json"
      fi
      echo "    [$target_subdir] Captured ${base}.png"
      seq=$((seq + 1))
    done
  done

  xcrun simctl status_bar "$udid" clear >/dev/null 2>&1 || true
  xcrun simctl terminate "$udid" com.tessera.hig.reference >/dev/null 2>&1 || true
  xcrun simctl shutdown "$udid" >/dev/null 2>&1 || true
}

capture_simulator_target "iphone" "ios-27-iphone"
capture_simulator_target "ipad" "ipados-27-ipad"

echo "==> [3/3] Building capture index & visual gallery"
python3 "$ROOT_DIR/scripts/build_gallery.py" "$ABS_OUT_DIR"
echo "==> Done! All reference captures written to $ABS_OUT_DIR"
