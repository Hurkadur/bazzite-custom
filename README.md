# bazzite-custom

My own Bazzite image: **KDE Plasma** with **NVIDIA open drivers** (RTX 20xx and newer),
built on `ghcr.io/ublue-os/bazzite-nvidia-open:stable`, with a few extra packages.

GitHub Actions builds it every day and on every push to `main`, then publishes it to
`ghcr.io/hurkadur/bazzite-custom:latest`. Each build picks up the latest Bazzite, so you
get Bazzite's updates plus your own changes.

## What to edit

| To change | Edit |
|---|---|
| Extra packages | `build_files/build.sh`: the `dnf5 install` list |
| The `update-quiet` command (updates with one progress line) | `system_files/usr/bin/update-quiet` |
| Config files shipped with the image | `system_files/`: a file there lands at the same path on the PC |
| Kernel settings (example, all off) | `system_files/usr/lib/sysctl.d/90-custom.conf` |
| Base image (desktop or GPU) | `Containerfile`: the `FROM ghcr.io/ublue-os/...` line |

Commit and push to `main`, wait for the green check in the **Actions** tab, then run
`sudo bootc upgrade` on your PC (or let automatic updates pick it up) and reboot.

## Switch your PC to this image

Once the first build has passed:

```bash
sudo bootc switch ghcr.io/hurkadur/bazzite-custom:latest
```

Reboot. Check with `sudo bootc status`. To go back to stock Bazzite:

```bash
sudo bootc switch ghcr.io/ublue-os/bazzite-nvidia-open:stable
```

Or pick the previous entry in the boot menu.

## Signing

Builds are signed with cosign. The private key lives only in the repository secret
`SIGNING_SECRET`; `cosign.pub` is the public half. Never commit `cosign.key`.

The full upstream template guide (local builds, ISOs, VMs) is in `TEMPLATE-README.md`.
