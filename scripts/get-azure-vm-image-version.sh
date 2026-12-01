#!/bin/bash

set -ex

AZURE_IMAGE_PUBLISHER=$1
AZURE_IMAGE_OFFER=$2
AZURE_IMAGE_SKU=$3

if [[ "${AZURE_IMAGE_SKU}" == "10-lvm" ]]; then
  echo "10.2.2026102709" # We need this hardcoded, because having the "latest" pulls in non-LTS versions too...
else
  docker run -i --rm \
    -v $PWD:/work \
    -w /work \
    -e TRACE=$TRACE \
    -e ARM_CLIENT_ID=$ARM_CLIENT_ID \
    -e ARM_CLIENT_SECRET=$ARM_CLIENT_SECRET \
    -e ARM_TENANT_ID=$ARM_TENANT_ID \
    -e AZURE_IMAGE_PUBLISHER=$AZURE_IMAGE_PUBLISHER \
    -e AZURE_IMAGE_OFFER=$AZURE_IMAGE_OFFER \
    -e AZURE_IMAGE_SKU=$AZURE_IMAGE_SKU \
    --entrypoint azure-get-latest-vm-image-version \
    docker-sandbox.infra.cloudera.com/cloudbreak-tools/cloudbreak-azure-cli-tools:1.26.0 1>&2

  cat azure_get_latest_vm_image_version.out
fi