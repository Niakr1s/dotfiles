#!/usr/bin/env bash

log_info "Preparing to install comfyui..."
log_info "Select all defaults except for pytorch version, choose 'modern'"
curl -fsSL https://get.umeai.art/comfyui.sh | sh
