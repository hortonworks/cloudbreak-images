#!/bin/bash

set -ex

echo "FIPS mode setup"

# RHEL 10 has no fips-mode-setup tool: the kernel ships with FIPS support built in,
# so enabling FIPS means installing the FIPS validated crypto provider, setting the
# FIPS crypto policy, persisting the kernel FIPS sysctl and rebooting.
function enable_fips_redhat10() {
    dnf install -y openssl-fips-provider
    update-crypto-policies --set FIPS
    echo 'kernel.fips_enabled=1' > /etc/sysctl.d/99-fips.conf
    sysctl -w kernel.fips_enabled=1
}

if [ "${FIPS_MODE}" == "true" ]; then
    echo "Set FIPS enabled and then reboot..."
    if [ "${OS}" == "redhat10" ]; then
        enable_fips_redhat10
    else
        fips-mode-setup --enable
    fi
    reboot
fi
