#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/helpers.sh"

PKGS=(
  snapper
  btrfs-assistant
  snap-pac
)

pkg_install "${PKGS[@]}"

log_info "snapper: creating root config"
sudo snapper -c root create-config /

log_info "snapper: setting config"
sudo snapper -c root set-config \
  TIMELINE_CREATE=yes \
  TIMELINE_CLEANUP=yes \
  TIMELINE_MIN_AGE=1800 \
  TIMELINE_LIMIT_HOURLY=10 \
  TIMELINE_LIMIT_DAILY=3 \
  TIMELINE_LIMIT_WEEKLY=1 \
  TIMELINE_LIMIT_MONTHLY=1 \
  TIMELINE_LIMIT_QUARTERLY=0 \
  TIMELINE_LIMIT_YEARLY=0 \
  NUMBER_CLEANUP=yes \
  NUMBER_MIN_AGE=3600 \
  NUMBER_LIMIT=50 \
  NUMBER_LIMIT_IMPORTANT=4

log_info "snapper: creating home config"
sudo snapper -c home create-config /home

log_info "snapper: setting home config"
sudo snapper -c home set-config \
  ALLOW_USERS="$USER" \
  SYNC_ACL=yes \
  TIMELINE_CREATE=yes \
  TIMELINE_CLEANUP=yes \
  TIMELINE_MIN_AGE=1800 \
  TIMELINE_LIMIT_HOURLY=10 \
  TIMELINE_LIMIT_DAILY=3 \
  TIMELINE_LIMIT_WEEKLY=0 \
  TIMELINE_LIMIT_MONTHLY=0 \
  TIMELINE_LIMIT_QUARTERLY=0 \
  TIMELINE_LIMIT_YEARLY=0 \
  NUMBER_CLEANUP=yes \
  NUMBER_MIN_AGE=3600 \
  NUMBER_LIMIT=10 \
  NUMBER_LIMIT_IMPORTANT=2

log_info "snapper: creating current snapshot"
sudo snapper -c root create --description "mgr/task/snapper.sh run"
sudo snapper -c home create --description "mgr/task/snapper.sh run"

log_info "snapper: enabling snapper services"
sudo systemctl enable --now snapper-timeline.timer
sudo systemctl enable --now snapper-cleanup.timer
sudo systemctl enable --now snapper-boot.timer
