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

### CoolerControl (fan and pump control, with its desktop app)
# CoolerControl is not in Fedora's own repos. It comes from its developer's COPR,
# a third-party package source: https://copr.fedorainfracloud.org/coprs/codifryed/CoolerControl
#   coolercontrold = the background service that reads sensors and drives the fans
#   coolercontrol  = the desktop window
#   liquidctl      = support for USB liquid coolers (AIOs); from Fedora's own repos
#   lm_sensors     = motherboard temperature and fan sensors; from Fedora's own repos
#
# Safeguard for updates: if the COPR is unreachable, try again a few times, and if it
# still fails, stop the build. A stopped build publishes nothing, so the PC keeps the
# last good image (CoolerControl included) and the next daily build tries again.
# Do NOT change this to "carry on without it": that would publish an image with no
# fan control and the PC would update to it.
dnf5 -y copr enable codifryed/CoolerControl
cc_installed=0
for attempt in 1 2 3; do
	if dnf5 install -y coolercontrold coolercontrol liquidctl lm_sensors; then
		cc_installed=1
		break
	fi
	echo "CoolerControl install failed (attempt ${attempt} of 3), retrying in 30 seconds"
	dnf5 clean metadata || true
	sleep 30
done
# Disable the COPR so it doesn't end up enabled on the final image
dnf5 -y copr disable codifryed/CoolerControl
if [[ "${cc_installed}" -ne 1 ]]; then
	echo "CoolerControl could not be installed; failing the build on purpose" >&2
	exit 1
fi
rpm -q coolercontrold coolercontrol liquidctl lm_sensors
# CoolerControl talks to liquid coolers through liquidctl's Python module; make sure it is there
python3 -c 'import liquidctl'

# Package from another COPR, for example:
#
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# Disable COPRs so they don't end up enabled on the final image:
# dnf5 -y copr disable ublue-os/staging

### Services
# Enable a systemd unit, for example:
#
# systemctl enable podman.socket

# Start the CoolerControl service at every boot
systemctl enable coolercontrold.service
