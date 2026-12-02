#!/usr/bin/env bash

params=(
  # "selinux=0"                      # hate selinux
  # "clearcpuid=514"                 # for gaming
  # "split_lock_detect=off"          # for gaming
  "usbcore.quirks=057e:2009:ik"    # fixes my gamepad
  # "usb-storage.quirks=0bc2:ab80:u" # fixes my 20TB drive
)

set_kernel_params_arch() {
  local file="/etc/cmdline.d/90-custom.conf"

  sudo mkdir -p "$(dirname "$file")"
  printf '%s\n' "$*" | sudo tee "$file" > /dev/null
  sudo mkinitcpio -P
}

set_kernel_params_cachy() {
  local file="/etc/sdboot-manage.conf.d/90-custom.conf"

  sudo mkdir -p "$(dirname "$file")"
  printf 'LINUX_OPTIONS="${LINUX_OPTIONS} %s"\n' "$*" | sudo tee "$file" > /dev/null
  sudo sdboot-manage gen
}

echo "Applying kernel params: ${params[*]}"

if grep 'NAME="CachyOS Linux"' /etc/os-release >/dev/null; then
  set_kernel_params_cachy "${params[@]}"
else
  set_kernel_params_arch "${params[@]}"
fi
