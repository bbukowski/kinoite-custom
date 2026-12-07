#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /
# git only keeps 644/755; sudo wants sudoers files not readable by everyone
chmod 0640 /etc/sudoers.d/99-default-editor

# Only accept updates of this image signed with cosign.pub (the public half
# of SIGNING_SECRET). Without this rule, the policy's catch-all accepts
# unsigned images. Fetching the signatures is enabled in
# system_files/etc/containers/registries.d/kinoite-custom.yaml
install -Dm644 /ctx/cosign.pub /etc/pki/containers/kinoite-custom.pub
jq '.transports.docker["ghcr.io/bbukowski/kinoite-custom"] = [{
      "type": "sigstoreSigned",
      "keyPath": "/etc/pki/containers/kinoite-custom.pub",
      "signedIdentity": {"type": "matchRepository"}
    }]' /etc/containers/policy.json > /etc/containers/policy.json.tmp
mv /etc/containers/policy.json.tmp /etc/containers/policy.json

### Install packages

# Packages can be installed from any enabled yum repo on the image.
# RPMfusion repos are available by default in ublue main images
# List of rpmfusion packages can be found here:
# https://mirrors.rpmfusion.org/mirrorlist?path=free/fedora/updates/43/x86_64/repoview/index.html&protocol=https&redirect=1

# this installs a package from fedora repos
dnf5 install -y \
    tmux \
    ripgrep \
    fd-find \
    distrobox \
    stow \
    ksshaskpass \
    colordiff \
    iotop \
    distrobox \
    powertop \
    plasma-login-manager \
    kcm-plasmalogin \
    kup-backup \
    crun-krun \
    bat

dnf5 remove -y \
    firefox \
    firefox-langpacks \
    sddm \
    kwrite

# Use a COPR Example:
#
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# Disable COPRs so they don't end up enabled on the final image:
# dnf5 -y copr disable ublue-os/staging

# Install topgrade
#dnf5 -y copr enable lilay/topgrade
#dnf5 -y install topgrade
#dnf5 -y copr disable lilay/topgrade

#### Example for enabling a System Unit File

# systemctl enable podman.socket

systemctl mask rpm-ostree-countme.timer
systemctl mask ModemManager.service
systemctl enable --force plasmalogin.service
systemctl enable battery-charge-threshold.service

