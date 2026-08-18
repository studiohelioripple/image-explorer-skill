#!/bin/bash
# vlm_query.sh — Query Ollama Vision Language Model with an image
# Usage: vlm_query.sh <image_path> "<question>"

set -euo pipefail

IMAGE_PATH="${1:?Usage: vlm_query.sh <image_path> \"<question>\"}"
PROMPT="${2:-Describe this image in detail.}"
SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"

# Determine model to use
MODEL="moondream"
if [ -f "$SKILL_DIR/.vlm_model" ]; then
    MODEL=$(cat "$SKILL_DIR/.vlm_model" | tr -d '[:space:]')
fi

# Validate image exists
if [ ! -f "$IMAGE_PATH" ]; then
    echo "Error: Image not found: $IMAGE_PATH" >&2
    exit 1
fi

# Check ollama is running
if ! curl -s http://localhost:11434/api/tags > /dev/null 2>&1; then
    echo "Starting Ollama..." >&2
    ollama serve &>/dev/null &
    sleep 2
fi

# Check model
MODELS=$(ollama list 2>/dev/null || true)
if ! echo "$MODELS" | grep -q "$MODEL"; then
    echo "Error: $MODEL model not found. Run: ollama pull $MODEL" >&2
    exit 1
fi

# Get absolute path
ABS_PATH="$(cd "$(dirname "$IMAGE_PATH")" && pwd)/$(basename "$IMAGE_PATH")"

# Convert HEIC to JPEG if needed
EXT="${ABS_PATH##*.}"
EXT_LOWER=$(echo "$EXT" | tr '[:upper:]' '[:lower:]')
TEMP_FILE=""

if [ "$EXT_LOWER" = "heic" ] || [ "$EXT_LOWER" = "heif" ]; then
    TEMP_FILE=$(mktemp /tmp/vlm_XXXXXX.jpg)
    sips -s format jpeg "$ABS_PATH" --out "$TEMP_FILE" > /dev/null 2>&1
    ABS_PATH="$TEMP_FILE"
fi

# Base64 encode the image
IMAGE_BASE64=$(base64 -i "$ABS_PATH")

# Query VLM via ollama API
RESPONSE=$(curl -s http://localhost:11434/api/generate \
    -d "{
        \"model\": \"$MODEL\",
        \"prompt\": \"$PROMPT\",
        \"images\": [\"$IMAGE_BASE64\"],
        \"stream\": false,
        \"options\": {
            \"temperature\": 0.2,
            \"num_predict\": 512
        }
    }" 2>/dev/null)

# Extract and print response
echo "$RESPONSE" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('response', 'No response received'))
except:
    print('Error parsing response')
" 2>/dev/null

# Cleanup temp file
if [ -n "$TEMP_FILE" ] && [ -f "$TEMP_FILE" ]; then
    rm -f "$TEMP_FILE"
fi
