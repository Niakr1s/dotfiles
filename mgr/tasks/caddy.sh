#!/usr/bin/env bash
# Add the current user to all groups listed in GROUPS_TO_ADD.

log_info "Adding caddy local proxies..."
caddy-proxy add syncthing.localhost 8384
caddy-proxy add comfyui.localhost 8188
caddy-proxy add windows.localhost 8006
caddy-proxy add mcp-proxy.localhost 9930
caddy-proxy add llama.localhost 9931
caddy-proxy add kiwix.localhost 37104
caddy-proxy add searxng.localhost 8888
