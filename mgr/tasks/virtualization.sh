#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/helpers.sh"

function virtualization_manual() {
  glow <<EOF

# Short virt-manager manual

## Enabling User Session

It’s very simple, in the main VMM window, click on File -> Add Connection... and in the Hypervisor: dropdown menu, select QEMU/KVM user session.
From now on run VMs in user mode.

## Enabling 3D acceleration

- Display Splice
Type: Spice server, everything else disabled

- Add Hardware
Choose Graphics and set 'type="egl-headless"' instead of 'type="spice"' in XML tab

- 'Video *' (it's above 'watchdow' in the left menu)
Tick on 3D Acceleration

- Enjoy!

EOF
}

function virtualization_install() {
  log_info "installing virtualization group"

  # This will install the needed packages (note the "Windows 11" note below):
  pkg_install qemu-full virt-manager swtpm
  # Force libvirt to use iptables
  echo 'firewall_backend = "iptables"' | sudo tee -a /etc/libvirt/network.conf
  # This will add the user to the "libvirt" group so they can use it:
  sudo usermod -aG libvirt "$USER"
  # LXC backend (optional, for linux containers, enabling both backends does not conflict):
  sudo systemctl enable --now libvirtd.service
  # QEMU backend (for VMs):
  sudo systemctl enable --now libvirtd.socket
  # This will bring Internet up in a VM whenever one starts:
  sudo virsh net-autostart default
  # And to enable the entire VM network to have unfettered transit: (You should consider if you need more granular firewall rules based on your use case and security posture)
  sudo ufw route allow from 192.168.122.0/24

  virtualization_manual
}

case "$1" in
manual | help | h | -h | --help)
  virtualization_manual
  ;;
*)
  virtualization_install
  ;;
esac
