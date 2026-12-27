#!/bin/bash
set -e

# Git identity for repo init (required in CI)
git config --global user.name "${GIT_USER_NAME:-github-actions}"
git config --global user.email "${GIT_USER_EMAIL:-github-actions@github.com}"
git config --global color.ui false

# Exports
export VENDOR=xiaomi
export DEVICE=munch

# Twrp folder
mkdir -p twrp && cd twrp

# Repo init TWRP
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-12.1

# Sync repos
repo sync -c -j$(nproc --all) --force-sync --no-clone-bundle --no-tags

# Clone device repos (synced with olzhas0986/twrp_device_xiaomi_munch:new)
git clone --depth=1 "https://github.com/${GITHUB_REPOSITORY:-strong568/twrp_device_xiaomi_munch}.git" -b "${GITHUB_REF_NAME:-new}" device/${VENDOR}/${DEVICE}

rm -rf bootable/recovery
git clone --depth=1 https://github.com/olzhas0986/android_bootable_recovery.git bootable/recovery

# Build TWRP
set +e
source build/envsetup.sh
export ALLOW_MISSING_DEPENDENCIES=true
lunch twrp_${DEVICE}-eng
set -e
mka adbd bootimage -j$(nproc --all)
