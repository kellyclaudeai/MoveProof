#!/bin/bash
# Generate iOS mockup using Gemini API (Nano Banana 3)

PROMPT=$1
OUTPUT_FILE=$2

if [ -z "$GEMINI_API_KEY" ]; then
    echo "❌ GEMINI_API_KEY not set"
    exit 1
fi

if [ -z "$PROMPT" ] || [ -z "$OUTPUT_FILE" ]; then
    echo "Usage: $0 <prompt> <output_file>"
    exit 1
fi

echo "🎨 Generating: $OUTPUT_FILE"

# Create JSON payload
JSON_PAYLOAD=$(cat <<EOF
{
  "contents": [{
    "parts": [
      {"text": "$PROMPT"}
    ]
  }],
  "generationConfig": {
    "responseModalities": ["IMAGE", "TEXT"]
  }
}
EOF
)

# Call Gemini API
RESPONSE=$(curl -s -X POST \
  "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-flash-image-preview:generateContent" \
  -H "x-goog-api-key: $GEMINI_API_KEY" \
  -H "Content-Type: application/json" \
  -d "$JSON_PAYLOAD")

# Extract base64 image data and save
echo "$RESPONSE" | python3 -c "
import sys
import json
import base64

data = json.load(sys.stdin)
if 'candidates' in data and len(data['candidates']) > 0:
    parts = data['candidates'][0].get('content', {}).get('parts', [])
    for part in parts:
        if 'inlineData' in part:
            mime_type = part['inlineData'].get('mimeType', '')
            if mime_type.startswith('image/'):
                image_data = part['inlineData']['data']
                with open('$OUTPUT_FILE', 'wb') as f:
                    f.write(base64.b64decode(image_data))
                print('✅ Saved to: $OUTPUT_FILE')
                sys.exit(0)
print('⚠️ No image data found in response')
print('Response:', json.dumps(data, indent=2)[:500])
sys.exit(1)
"

if [ $? -eq 0 ]; then
    echo "✅ Success!"
else
    echo "❌ Failed to extract image"
    exit 1
fi
