#!/bin/bash

set -ex -o pipefail

AZURE_GALLERY_IMAGE_ID_FILE=azure_gallery_image_id

azure_acg_publish_enabled() {
  [[ "$AZURE_ACG_PUBLISH" == "true" || "$AZURE_ACG_PUBLISH" == "1" ]]
}

# Adds the gallery image version id to the metadata file which is pushed to the metadata repo,
# the image catalog cli turns it into the "gallery" entry of the Azure images.
add_gallery_image_to_metadata() {
  if [[ ! -s "$AZURE_GALLERY_IMAGE_ID_FILE" ]]; then
    echo "Gallery image version id file is missing or empty: ${AZURE_GALLERY_IMAGE_ID_FILE}"
    exit 1
  fi
  local gallery_image_id metadata_file metadata_image_name
  gallery_image_id=$(cat "$AZURE_GALLERY_IMAGE_ID_FILE")

  metadata_file=$(ls -1tr *_manifest.json | tail -1 | sed "s/_manifest//")
  if [[ ! -f "$metadata_file" ]]; then
    echo "Metadata file not found: ${metadata_file}"
    exit 1
  fi

  metadata_image_name=$(jq -r '.image_name' "$metadata_file")
  if [[ "$metadata_image_name" != "$AZURE_IMAGE_NAME" ]]; then
    echo "Metadata file ${metadata_file} belongs to image ${metadata_image_name} instead of ${AZURE_IMAGE_NAME}"
    exit 1
  fi

  jq --arg gallery_image_id "$gallery_image_id" '. + {"azure_gallery_image": $gallery_image_id}' "$metadata_file" > "${metadata_file}.tmp"
  mv "${metadata_file}.tmp" "$metadata_file"
  echo "Gallery image version id added to ${metadata_file}: ${gallery_image_id}"
}

if [ -z "$AZURE_IMAGE_NAME" ]; then
  AZURE_IMAGE_NAME=$(ls *_manifest.json | grep -q -E '_[0-9]*_manifest.json' && ls *_manifest.json | sed 's/_[0-9]*_manifest.json//' || ls *_manifest.json | sed 's/_manifest.json//')
  if [ -z "$AZURE_IMAGE_NAME" ]; then
    echo "Image name was not provided and could not be guessed from manifest.json"
    exit 1
  fi
fi

if [ -z "$AZURE_HYPER_V_GENERATION" ]; then
  AZURE_HYPER_V_GENERATION=1
fi

docker run -i --rm \
    -v $PWD:/work \
    -w /work \
    -e TRACE=$TRACE \
    -e ARM_CLIENT_ID=$ARM_CLIENT_ID \
    -e ARM_CLIENT_SECRET=$ARM_CLIENT_SECRET \
    -e ARM_GROUP_NAME=$ARM_GROUP_NAME \
    -e ARM_STORAGE_ACCOUNT=$ARM_STORAGE_ACCOUNT \
    -e ARM_SUBSCRIPTION_ID=$ARM_SUBSCRIPTION_ID \
    -e ARM_TENANT_ID=$ARM_TENANT_ID \
    -e ARM_DESTINATION_IMAGE_PREFIX=$ARM_DESTINATION_IMAGE_PREFIX \
    -e ARM_USERNAME=$ARM_USERNAME \
    -e ARM_PASSWORD=$ARM_PASSWORD \
    -e AZURE_STORAGE_ACCOUNTS="$AZURE_STORAGE_ACCOUNTS" \
    -e AZURE_IMAGE_NAME="$AZURE_IMAGE_NAME" \
    -e AZURE_HYPER_V_GENERATION="$AZURE_HYPER_V_GENERATION" \
    -e AZURE_ACG_PUBLISH="$AZURE_ACG_PUBLISH" \
    -e AZURE_ACG_NAME="$AZURE_ACG_NAME" \
    -e AZURE_ACG_RG="$AZURE_ACG_RG" \
    -e AZURE_GALLERY_IMAGE_ID_FILE="$AZURE_GALLERY_IMAGE_ID_FILE" \
    --entrypoint azure-managed-image-to-blob \
    docker-sandbox.infra.cloudera.com/cloudbreak-tools/cloudbreak-azure-cli-tools:1.32.0

if azure_acg_publish_enabled; then
  add_gallery_image_to_metadata
fi
