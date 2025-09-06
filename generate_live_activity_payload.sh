#!/usr/bin/env bash
# Generates a JSON body for a Live Activity push-to-start APNs request (iOS 17.2+)
# Usage:
#   ./generate_live_activity_payload.sh [name] [emoji]
# Defaults:
#   name  -> World
#   emoji -> 🤩
# Output is copied to clipboard (macOS pbcopy) and echoed to stdout.
#
# Updated to match Apple's official payload structure with attributes inside aps object.
# Remember to use correct topic: com.takasurazeem.LiceActivityPOCApp.live-activity.push-type.liveactivity

set -euo pipefail

NAME=${1:-World}
EMOJI=${2:-🤩}
TIMESTAMP=$(date +%s)

# You may adjust attributes-type / type names below if your ActivityAttributes name differs.
ATTRIBUTES_TYPE="live_activityAttributes"  # Must match your Swift ActivityAttributes type name

json=$(cat <<JSON
{
  "aps": {
    "timestamp": ${TIMESTAMP},
    "event": "start",
    "content-state": {
      "emoji": "${EMOJI}"
    },
    "attributes-type": "${ATTRIBUTES_TYPE}",
    "attributes": {
      "name": "${NAME}"
    },
    "alert": {
      "title": "Live Activity Started",
      "body": "Tracking for ${NAME}"
    }
  }
}
JSON
)

echo "$json" | pbcopy
echo "Generated Live Activity start payload (copied to clipboard):"
echo "$json"
echo ""
echo "📋 Payload copied to clipboard"
echo "🎯 Use topic: com.takasurazeem.LiceActivityPOCApp.live-activity.push-type.liveactivity"
echo "🔑 Use push-to-start token from app logs"
