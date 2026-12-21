#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
# Put files under system_files/ at the path you want them on the installed system,
# e.g. system_files/usr/lib/sysctl.d/90-custom.conf -> /usr/lib/sysctl.d/90-custom.conf
cp -avf "/ctx/system_files"/. /

### Install packages
# Packages come from the Fedora repos plus the repos enabled in Bazzite (including RPM Fusion).
# Add or remove names here; each push to main rebuilds the image.
# Packages Bazzite already ships are skipped, so listing one twice is harmless.
dnf5 install -y \
	btop \
	fastfetch \
	htop \
	tmux

# Package from a COPR, for example:
#
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# Disable COPRs so they don't end up enabled on the final image:
# dnf5 -y copr disable ublue-os/staging

### Services
# Enable a systemd unit, for example:
#
# systemctl enable podman.socket
