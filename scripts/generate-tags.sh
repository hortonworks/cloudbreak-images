#!/bin/bash

set -ex

if [[ -z "$TAGS" ]]; then
    TAGS="{}"
fi

FIPSMODE=enabled
# RHEL 10 has no fips-mode-setup tool, so check the kernel FIPS sysctl directly
# (the same signal fips-mode-setup --is-enabled reports on RHEL 8/9)
if [ "${OS}" == "redhat10" ]; then
    [ "$(cat /proc/sys/kernel/fips_enabled 2>/dev/null)" == "1" ] || FIPSMODE=disabled
else
    fips-mode-setup --is-enabled || FIPSMODE=disabled
fi
TAGS=$(echo $TAGS | jq --arg fipsmode $FIPSMODE -r '. + {"fips-mode": $fipsmode}')

if [ -f /var/log/hardening ]; then
    HARDENING=$(cat /var/log/hardening)
    TAGS=$(echo $TAGS | jq -r --arg hardening "$HARDENING" '. + {"hardening": $hardening}')
fi

if [[ "$CLOUD_PROVIDER" == "Azure" ]]; then
    HYPERV_GEN=1
    # Azure/MS Hyper-V Gen 2 (V2) is essentially UEFI boot + newer peripherals/platform.
    if [ -d /sys/firmware/efi ]; then
        HYPERV_GEN=2
    fi
    TAGS=$(echo $TAGS | jq -r --arg hyperVGen "$HYPERV_GEN" '. + {"azure-hyper-v-generation": $hyperVGen}')
fi

echo $TAGS > /tmp/tags.json

chmod 644 /tmp/tags.json