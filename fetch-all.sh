#!/bin/bash
# Fetch all itshover.com animated icon sources

cd "$(dirname "$0")"

# --curves replaces OpenSSL's default group list. Other TLS backends are not
# accepted here because their group enforcement has not been verified.
if ! curl_version=$(curl --disable --version) || [[ "$curl_version" != *" OpenSSL/"* ]]; then
  echo "Imports require an OpenSSL-backed curl with TLS 1.3 and X25519MLKEM768 support." >&2
  exit 1
fi

TLS_OPTIONS=(--tlsv1.3 --tls-max 1.3 --curves X25519MLKEM768 --proto '=https' --proto-redir '=https')
if ! curl --disable "${TLS_OPTIONS[@]}" --version >/dev/null; then
  echo "curl does not support the required TLS policy options." >&2
  exit 1
fi

ICONS=(
accessibility-icon
airplane-icon
alarm-clock-plus-icon
align-center-icon
align-vertical-space-around-icon
ambulance-icon
ampersand-icon
angry-icon
annoyed-icon
apple-brand-logo
arrow-back-icon
arrow-back-up-icon
arrow-big-down-dash-icon
arrow-big-down-icon
arrow-big-left-dash-icon
arrow-big-left-icon
arrow-big-right-dash-icon
arrow-big-right-icon
arrow-big-up-dash-icon
arrow-big-up-icon
arrow-down-0-1-icon
arrow-down-1-0-icon
arrow-down-a-z-icon
arrow-narrow-down-dashed-icon
arrow-narrow-down-icon
arrow-narrow-left-dashed-icon
arrow-narrow-left-icon
arrow-narrow-right-dashed-icon
arrow-narrow-right-icon
arrow-narrow-up-dashed-icon
arrow-narrow-up-icon
at-sign-icon
banana-icon
battery-charging-icon
battery-icon
battery-pause-icon
bell-off-icon
bluetooth-connected-icon
book-icon
bookmark-icon
brain-circuit-icon
brand-aistudio-icon
brand-anthropic-icon
brand-aws-icon
brand-bags-fm-icon
brand-chrome-icon
brand-cursor-icon
brand-gemini-icon
brand-google-icon
brand-grok-icon
brand-lmstudio-icon
brand-midjourney-icon
brand-nextjs-icon
brand-notion-icon
brand-ollama-icon
brand-openai-icon
brand-paypal-icon
brand-qwen-icon
brand-railway-icon
brand-react-icon
brand-react-native-icon
brand-stripe-icon
brand-telegram-icon
brand-threads-icon
brand-twitch-icon
brand-vercel-icon
brand-windows-icon
brand-wordpress-icon
brand-xai-icon
brand-zoom-icon
brightness-down-icon
bug-icon
bulb-svg
camera-icon
camera-off-icon
candy-cane-icon
cart-icon
chart-bar-icon
chart-covariate-icon
chart-histogram-icon
chart-line-icon
chart-pie-icon
checked-icon
clock-icon
cloud-1-icon
cloud-2-icon
cloud-3-icon
code-icon
code-xml-icon
coffee-icon
coin-bitcoin-icon
copy-icon
copy-off-icon
copyright-icon
cpu-icon
credit-card
currency-bitcoin-icon
currency-dollar-icon
currency-ethereum-icon
currency-euro-icon
currency-rupee-icon
device-airpods-icon
dialpad-icon
dino-icon
discord-icon
docker-icon
dots-horizontal-icon
dots-vertical-icon
double-check-icon
down-chevron
download-icon
drum-icon
expand-icon
external-link-icon
eye-icon
eye-off-icon
facebook-icon
figma-icon
file-description-icon
filled-bell-icon
filled-checked-icon
filter-icon
flame-icon
focus-icon
gamepad-icon
gauge-icon
gear-icon
ghost-icon
github-copilot-icon
github-icon
gitlab-icon
globe-icon
gmail-icon
golang-icon
hand-heart-icon
hashtag-icon
heart-icon
history-circle-icon
home-icon
hotel-icon
info-circle-icon
instagram-icon
javascript-icon
keyframes-icon
layers-icon
layout-bottombar-collapse-icon
layout-dashboard-icon
layout-sidebar-right-collapse-icon
layout-sidebar-right-icon
letter-a-icon
letter-b-icon
letter-c-icon
letter-d-icon
letter-e-icon
letter-f-icon
letter-g-icon
letter-h-icon
letter-i-icon
letter-j-icon
letter-k-icon
letter-l-icon
letter-m-icon
letter-n-icon
letter-o-icon
letter-p-icon
letter-q-icon
letter-r-icon
letter-s-icon
letter-t-icon
letter-u-icon
letter-v-icon
letter-w-icon
letter-x-icon
letter-y-icon
letter-z-icon
library-icon
like-icon
link-icon
linkedin-icon
locate-icon
lock-icon
logout-icon
magnifier-icon
mail-filled-icon
map-pin-icon
meh-icon
message-circle-icon
moon-icon
mouse-pointer-2-icon
mysql-icon
nodejs-icon
paint-icon
party-popper-icon
passport-icon
paw-print-icon
pen-icon
phone-volume
pinterest-icon
player-icon
plug-connected-icon
plug-connected-x-icon
python-icon
qrcode-icon
question-mark
radio-icon
rainbow-icon
refresh-icon
right-chevron
rocket-icon
rosette-discount-check-icon
rosette-discount-icon
router-icon
satellite-dish-icon
save-icon
scan-barcode-icon
scan-heart-icon
send-horizontal-icon
send-icon
shield-check
shopping-cart-icon
simple-checked-icon
skull-emoji
slack-icon
sliders-horizontal-icon
snapchat-icon
soup-icon
sparkles-icon
spotify-icon
stack-3-icon
stack-icon
star-icon
subscript-icon
target-icon
telephone-icon
terminal-icon
toggle-icon
trash-icon
travel-bag
triangle-alert-icon
trophy-icon
truck-electric-icon
twitter-icon
twitter-x-icon
typescript-icon
unlink-icon
unordered-list-icon
upload-icon
user-check-icon
user-icon
user-plus-icon
users-group-icon
users-icon
vinyl-icon
volume-2-icon
volume-x-icon
wallet-icon
washing-machine-icon
whatsapp-icon
wifi-icon
wifi-off-icon
world-icon
x-icon
youtube-icon
)

mkdir -p registry icons

echo "Fetching ${#ICONS[@]} icons..."

SUCCESS=0
FAIL=0

for icon in "${ICONS[@]}"; do
  url="https://itshover.com/r/${icon}.json"
  outfile="registry/${icon}.json"

  if curl --disable "${TLS_OPTIONS[@]}" -fsSL "$url" -o "$outfile"; then
    count=$(jq '.files | length' "$outfile" 2>/dev/null)
    if [ "$count" ] && [ "$count" -gt 0 ]; then
      for i in $(seq 0 $((count - 1))); do
        filepath=$(jq -r ".files[$i].path" "$outfile")
        content=$(jq -r ".files[$i].content" "$outfile")
        mkdir -p "$(dirname "$filepath")"
        printf '%s\n' "$content" > "$filepath"
      done
    fi
    ((SUCCESS++))
  else
    ((FAIL++))
    echo "  FAIL: $icon (requires TLS 1.3 and X25519MLKEM768; no classical retry)" >&2
    rm -f "$outfile"
  fi
done

echo "Done: $SUCCESS succeeded, $FAIL failed out of ${#ICONS[@]} total"
((FAIL == 0))
