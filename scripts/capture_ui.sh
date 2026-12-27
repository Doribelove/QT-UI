#!/usr/bin/env bash
set -euo pipefail
UI_WS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROS_SETUP="${ROS_SETUP:-/opt/ros/noetic/setup.bash}"
if [[ ! -f "$ROS_SETUP" ]]; then
  echo "Missing ROS setup: $ROS_SETUP" >&2
  exit 2
fi

source "$ROS_SETUP"
source "$UI_WS/devel/setup.bash"
export QT_QPA_PLATFORM=offscreen
exec "$UI_WS/devel/lib/autolabor_operator_gui/qt_ui_capture" \
  "${1:-$UI_WS/docs/screenshots}"
