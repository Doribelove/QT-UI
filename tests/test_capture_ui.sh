#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
sandbox="$(mktemp -d "${TMPDIR:-/tmp}/qt-ui-capture.XXXXXX")"
trap 'rm -rf -- "$sandbox"' EXIT

ws="$sandbox/fake workspace"
install="$sandbox/alternate ROS installation"
out="$sandbox/output with spaces"
mkdir -p "$ws/scripts" "$ws/devel/lib/autolabor_operator_gui" "$install"
cp "$repo/scripts/capture_ui.sh" "$ws/scripts/"
cat > "$install/setup.bash" <<'EOF'
export CAPTURE_TEST_ROS=alternate-ros
EOF
cat > "$ws/devel/setup.bash" <<'EOF'
[[ "${CAPTURE_TEST_ROS:-}" == alternate-ros ]] || exit 91
export CAPTURE_TEST_WS=workspace
EOF
cat > "$ws/devel/lib/autolabor_operator_gui/qt_ui_capture" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
[[ "$#" == 1 ]]
printf '%s\n' "$CAPTURE_TEST_ROS" "$CAPTURE_TEST_WS" "$QT_QPA_PLATFORM" "$1"
EOF
chmod +x "$ws/devel/lib/autolabor_operator_gui/qt_ui_capture"

capture="$ws/scripts/capture_ui.sh"
assert_capture() {
  local destination="$1" actual
  shift
  if ! actual="$(ROS_SETUP="$install/setup.bash" QT_QPA_PLATFORM=xcb bash "$capture" "$@")"; then
    echo "capture launcher failed with ROS_SETUP=$install/setup.bash" >&2
    return 1
  fi
  [[ "$actual" == "$(printf '%s\n' alternate-ros workspace offscreen "$destination")" ]]
}

assert_capture "$out" "$out"
assert_capture "$ws/docs/screenshots"

# A missing explicitly selected setup must be reported, not silently replaced.
missing="$sandbox/missing ROS/setup.bash"
status=0
error="$(ROS_SETUP="$missing" bash "$capture" "$out" 2>&1)" || status=$?
[[ "$status" == 2 ]]
[[ "$error" == *"Missing ROS setup: $missing"* ]]
echo "capture launcher override, default destination, and missing setup checks passed"

