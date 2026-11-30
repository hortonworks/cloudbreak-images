#!/bin/bash
set -ex -o pipefail -o errexit

function version { echo "$@" | awk -F. '{ printf("%d%03d%03d%03d\n", $1,$2,$3,$4); }'; }

packer_in_container() {
  local dockerOpts=""
  local packerFile="packer.json"
  : "${PACKER_VERSION:="1.10.2"}"
  echo "Using Packer version $PACKER_VERSION"

  if [[ "$ARCHITECTURE" == "arm64" ]]; then
    if [[ "$CLOUD_PROVIDER" != "AWS" ]]; then
      echo "Architecture arm64 is only supported for AWS"
      exit 1
    fi
  fi

  if [[ "$GCP_ACCOUNT_FILE" ]]; then
    dockerOpts="$dockerOpts -v $GCP_ACCOUNT_FILE:$GCP_ACCOUNT_FILE"
  fi

  if [[ "$AZURE_PUBLISH_SETTINGS" ]]; then
    dockerOpts="$dockerOpts -v $AZURE_PUBLISH_SETTINGS:$AZURE_PUBLISH_SETTINGS"
  fi

  TTY_OPTS="--tty"
  if [[ "$JENKINS_HOME" ]]; then
    ## dont try to use docker tty on jenkins
    TTY_OPTS=""
  fi

  : ${STACK_TYPE:=CDH}

  # Old RHEL 8 based Runtime or base images
  export DEFAULT_JAVA_MAJOR_VERSION=8
  # RHEL 8 ARM64 based Runtime or base images
  if [[ "$OS" == "redhat8" && "$ARCHITECTURE" == "arm64" ]]; then
    export DEFAULT_JAVA_MAJOR_VERSION=17
  # RHEL 9 has no support for JDK 8, not even for base images
  elif [[ "$OS" == "redhat9" ]]; then
    export DEFAULT_JAVA_MAJOR_VERSION=17
  # RHEL 10 has no support for JDK 8 or 17, not even for base images
  elif [[ "$OS" == "redhat10" ]]; then
    export DEFAULT_JAVA_MAJOR_VERSION=21
  fi

  # RHEL 9 + Runtime 7.3.6 (transitional combo)
  if [ -n "$STACK_VERSION" ] && [ $(version $STACK_VERSION) -gt $(version "7.3.5") ]; then
    export DEFAULT_JAVA_MAJOR_VERSION=21
  # RHEL 8 + Runtime 7.3.1 (transitional combo)
  elif [ -n "$STACK_VERSION" ] && [ $(version $STACK_VERSION) -gt $(version "7.3.0") ]; then
    export DEFAULT_JAVA_MAJOR_VERSION=17
  fi

  if [[ "$ENABLE_POSTPROCESSORS" ]]; then
    echo "Postprocessors are enabled"
  else
    echo "Postprocessors are disabled"
    rm -fv packer_no_pp.json
    jq 'del(."post-processors")' packer.json > packer_no_pp.json
    packerFile="packer_no_pp.json"
  fi

  # Jumpgate Agent
  if ! [[ $JUMPGATE_AGENT_RPM_URL =~ ^http.*rpm$ ]]; then
    JUMPGATE_AGENT_VERSION=3.16.3
    case "$ARCHITECTURE" in
      "arm64") ARCHPART=".aarch64" ;;
      *) ARCHPART="" ;;
    esac
    export JUMPGATE_AGENT_RPM_URL="https://archive.cloudera.com/ccm/${JUMPGATE_AGENT_VERSION}/jumpgate-agent${ARCHPART}.rpm"
  fi

  # FREEIPA / Base Image: CEM Agent
  if ! [[ "$IMAGE_TYPE" == "runtime" ]]; then
    if ! [[ $CEM_AGENT_RPM_URL =~ ^http.*rpm$ ]]; then
      if [[ "$ARCHITECTURE" == "arm64" ]]; then
        export CEM_AGENT_RPM_URL="https://cloudera-build-us-west-1.vpc.cloudera.com/s3/build/76334049/cem-agents/1.x/redhat8arm64/yum/tars/nifi-minifi-cpp/nifi-minifi-cpp-1.26.02-b30-arm64.rpm"
      else
        export CEM_AGENT_RPM_URL="https://cloudera-build-us-west-1.vpc.cloudera.com/s3/build/76334049/cem-agents/1.x/ubuntu24/apt/tars/nifi-minifi-cpp/nifi-minifi-cpp-1.26.02-b30-x86_64.rpm"
      fi
    fi
  fi

  # FREEIPA: Health Agent, LDAP Agent, FreeIPA plugin
  case "$OS" in
    "redhat8") OSPART="el8" ;;
    "redhat9") OSPART="el9" ;;
    "redhat10") OSPART="el10" ;;
  esac

  case "$ARCHITECTURE" in
    "arm64") ARCHPART="aarch64" ;;
    *) ARCHPART="x86_64" ;;
  esac

  if ! [[ $FREEIPA_PLUGIN_RPM_URL =~ ^http.*rpm$ ]]; then
    export FREEIPA_PLUGIN_RPM_URL="https://archive.cloudera.com/cdp-freeipa-artifacts/cdp-hashed-pwd-1.1.0.4-b656.${OSPART}.${ARCHPART}.rpm"
  fi
  if ! [[ $FREEIPA_HEALTH_AGENT_RPM_URL =~ ^http.*rpm$ ]]; then
    export FREEIPA_HEALTH_AGENT_RPM_URL="https://archive.cloudera.com/cdp-freeipa-artifacts/freeipa-health-agent-3.1.0.4-b656.${OSPART}.${ARCHPART}.rpm"
  fi
  if ! [[ $FREEIPA_LDAP_AGENT_RPM_URL =~ ^http.*rpm$ ]]; then
    export FREEIPA_LDAP_AGENT_RPM_URL="https://archive.cloudera.com/cdp-freeipa-artifacts/freeipa-ldap-agent-1.1.0.4-b656.${OSPART}.${ARCHPART}.rpm"
  fi

  #Fips mode is required for STIG
  if [[ "$STIG_ENABLED" == "true" ]]; then
    FIPS_MODE="true"
  fi

  if [ "$CLOUD_PROVIDER" == "Azure" ]; then
    AZURE_IMAGE_VERSION=$(./scripts/get-azure-vm-image-version.sh "$AZURE_IMAGE_PUBLISHER" "$AZURE_IMAGE_OFFER" "$AZURE_IMAGE_SKU")
    if [ -z "$AZURE_IMAGE_VERSION" ]; then
    	echo "Failed to query AZURE_IMAGE_VERSION"
    	exit 1
    fi
  fi

  if [ "$CLOUD_PROVIDER" == "AWS_GOV" ]; then
    HTTPS_PROXY=http://usgw1-egress.gov-dev.cloudera.com:3128
    HTTP_PROXY=http://usgw1-egress.gov-dev.cloudera.com:3128
    NO_PROXY=172.20.0.0/16,127.0.0.1,localhost,169.254.169.254,internal,local,s3.us-gov-west-1.amazonaws.com,us-gov-west-1.eks.amazonaws.com
  fi

  if [[ -n "$PACKER_GITHUB_API_TOKEN" ]]; then
    echo "PACKER_GITHUB_API_TOKEN is set: checking the validity of the token."
    # Retrieve the GH cat: it should fail on auth problems.
    # Testing/docs indicates that Bearer is absolutely needed (as it should be) and it's the preffered way to auth,
    # BUT without it the GH API disregards the header instead of generating an error.
    local gh_test_url="https://api.github.com/octocat" 
    local gh_token_check=$(curl -Ls --retry-connrefused --retry 6 -H "Authorization: Bearer $PACKER_GITHUB_API_TOKEN" -o /dev/null -w "%{response_code}" $gh_test_url)
    echo "Authentication check: GH API returned response with status code: $gh_token_check"
    if [[ "$gh_token_check" -eq "200" ]]; then
      echo "Github token looks valid."
    else
      echo "Error authenticating to Github."
      unset PACKER_GITHUB_API_TOKEN
    fi
  fi

  [[ "$TRACE" ]] && set -x
  ${DRY_RUN:+echo ===} docker run -i $TTY_OPTS --rm \
    -e MOCK=$MOCK \
    -e ORIG_USER=$USER \
    -e GIT_REV=$GIT_REV \
    -e GIT_BRANCH=$GIT_BRANCH \
    -e GIT_TAG=$GIT_TAG \
    -e ARCHITECTURE=$ARCHITECTURE \
    -e OS=$OS \
    -e OS_TYPE=$OS_TYPE \
    -e CHECKPOINT_DISABLE=1 \
    -e PACKER_LOG=$PACKER_LOG \
    -e PACKER_LOG_PATH=$PACKER_LOG_PATH \
    -e BASE_NAME=$BASE_NAME \
    -e IMAGE_TYPE=$IMAGE_TYPE \
    -e AWS_ACCESS_KEY_ID=$AWS_ACCESS_KEY_ID \
    -e AWS_SECURITY_TOKEN=$AWS_SECURITY_TOKEN \
    -e AWS_SESSION_TOKEN=$AWS_SESSION_TOKEN \
    -e AWS_SECRET_ACCESS_KEY=$AWS_SECRET_ACCESS_KEY \
    -e AWS_AMI_REGIONS="$AWS_AMI_REGIONS" \
    -e AWS_INSTANCE_PROFILE="$AWS_INSTANCE_PROFILE" \
    -e AWS_SNAPSHOT_USER="$AWS_SNAPSHOT_USER" \
    -e AWS_SNAPSHOT_GROUPS="$AWS_SNAPSHOT_GROUPS" \
    -e AWS_AMI_GROUPS="$AWS_AMI_GROUPS" \
    -e AWS_AMI_ORG_ARN="$AWS_AMI_ORG_ARN" \
    -e AWS_SOURCE_AMI="$AWS_SOURCE_AMI" \
    -e AWS_INSTANCE_TYPE="$AWS_INSTANCE_TYPE" \
    -e AWS_GOV_SOURCE_AMI="$AWS_GOV_SOURCE_AMI" \
    -e AZURE_IMAGE_VHD=$AZURE_IMAGE_VHD \
    -e AZURE_IMAGE_PUBLISHER=$AZURE_IMAGE_PUBLISHER \
    -e AZURE_IMAGE_OFFER=$AZURE_IMAGE_OFFER \
    -e AZURE_IMAGE_SKU=$AZURE_IMAGE_SKU \
    -e AZURE_IMAGE_VERSION=$AZURE_IMAGE_VERSION \
    -e AZURE_STORAGE_ACCOUNTS="$AZURE_STORAGE_ACCOUNTS" \
    -e ARM_CLIENT_ID=$ARM_CLIENT_ID \
    -e ARM_CLIENT_SECRET=$ARM_CLIENT_SECRET \
    -e ARM_GROUP_NAME=$ARM_GROUP_NAME \
    -e ARM_STORAGE_ACCOUNT=$ARM_STORAGE_ACCOUNT \
    -e ARM_SUBSCRIPTION_ID=$ARM_SUBSCRIPTION_ID \
    -e ARM_TENANT_ID=$ARM_TENANT_ID \
    -e VIRTUAL_NETWORK_RESOURCE_GROUP_NAME=$VIRTUAL_NETWORK_RESOURCE_GROUP_NAME \
    -e ARM_BUILD_REGION=$ARM_BUILD_REGION \
    -e GCP_ACCOUNT_FILE=$GCP_ACCOUNT_FILE \
    -e GCP_STORAGE_BUNDLE=$GCP_STORAGE_BUNDLE \
    -e GCP_SOURCE_IMAGE="$GCP_SOURCE_IMAGE" \
    -e OPENSTACK_IMAGE_NAME=$OPENSTACK_IMAGE_NAME \
    -e OPENSTACK_AUTH_URL=$OPENSTACK_AUTH_URL \
    -e OPENSTACK_PASSWORD=$OPENSTACK_PASSWORD \
    -e OPENSTACK_TENANT_NAME="$OPENSTACK_TENANT_NAME" \
    -e OPENSTACK_USERNAME=$OPENSTACK_USERNAME \
    -e OPENSTACK_USER_DOMAIN_ID=$OPENSTACK_USER_DOMAIN_ID \
    -e OPENSTACK_PROJECT_DOMAIN_ID=$OPENSTACK_PROJECT_DOMAIN_ID \
    -e OPENSTACK_PROJECT_NAME=$OPENSTACK_PROJECT_NAME \
    -e OPENSTACK_SOURCE_IMAGE_UUID=$OPENSTACK_SOURCE_IMAGE_UUID \
    -e OPENSTACK_NETWORK_UUID=$OPENSTACK_NETWORK_UUID \
    -e OPENSTACK_INSTANCE_TYPE=$OPENSTACK_INSTANCE_TYPE \
    -e OPENSTACK_REGION_NAME=$OPENSTACK_REGION_NAME \
    -e IMAGE_NAME_SUFFIX=$IMAGE_NAME_SUFFIX \
    -e STACK_TYPE=$STACK_TYPE \
    -e MPACK_URLS=$MPACK_URLS \
    -e STACK_VERSION=$STACK_VERSION \
    -e STACK_BASEURL=$STACK_BASEURL \
    -e STACK_REPOID=$STACK_REPOID \
    -e STACK_REPOSITORY_VERSION=$STACK_REPOSITORY_VERSION \
    -e IMAGE_NAME=$IMAGE_NAME \
    -e IMAGE_SIZE=$IMAGE_SIZE \
    -e PREWARM_TAG=$PREWARM_TAG \
    -e INCLUDE_FLUENT=$INCLUDE_FLUENT \
    -e INCLUDE_CDP_TELEMETRY=$INCLUDE_CDP_TELEMETRY \
    -e FLUENT_PREWARM_TAG=$FLUENT_PREWARM_TAG \
    -e CDP_TELEMETRY_PREWARM_TAG=$CDP_TELEMETRY_PREWARM_TAG \
    -e USE_TELEMETRY_ARCHIVE=$USE_TELEMETRY_ARCHIVE \
    -e HDPUTIL_VERSION=$HDPUTIL_VERSION \
    -e HDPUTIL_BASEURL=$HDPUTIL_BASEURL \
    -e HDPUTIL_REPOID=$HDPUTIL_REPOID \
    -e CLUSTERMANAGER_VERSION=$CLUSTERMANAGER_VERSION \
    -e CLUSTERMANAGER_BASEURL=$CLUSTERMANAGER_BASEURL \
    -e CLUSTERMANAGER_GPGKEY=$CLUSTERMANAGER_GPGKEY \
    -e ATLAS_TOKEN=$ATLAS_TOKEN \
    -e LOCAL_URL_AMBARI=$LOCAL_URL_AMBARI \
    -e LOCAL_URL_HDP=$LOCAL_URL_HDP \
    -e LOCAL_URL_HDP_UTILS=$LOCAL_URL_HDP_UTILS \
    -e SALT_INSTALL_OS=$SALT_INSTALL_OS \
    -e SALT_INSTALL_REPO=$SALT_INSTALL_REPO \
    -e ATLAS_ARTIFACT_TYPE=$ATLAS_ARTIFACT_TYPE \
    -e COPY_AWS_MARKETPLACE_EULA=$COPY_AWS_MARKETPLACE_EULA \
    -e IMAGE_TYPE=$IMAGE_TYPE \
    -e OWNER_TAG=$OWNER_TAG \
    -e CLOUDERA_USAGE_TYPE_TAG=$CLOUDERA_USAGE_TYPE_TAG \
    -e OPTIONAL_STATES=$OPTIONAL_STATES \
    -e PREINSTALLED_JAVA_HOME=$PREINSTALLED_JAVA_HOME \
    -e DESCRIPTION="$DESCRIPTION" \
    -e REPOSITORY_TYPE="$REPOSITORY_TYPE" \
    -e SLES_REGISTRATION_CODE="$SLES_REGISTRATION_CODE" \
    -e PACKAGE_VERSIONS="$PACKAGE_VERSIONS" \
    -e TAGS="$TAGS" \
    -e AWS_MAX_ATTEMPTS=$AWS_MAX_ATTEMPTS \
    -e SALT_VERSION="$SALT_VERSION" \
    -e SALT_PATH="$SALT_PATH" \
    -e PYZMQ_VERSION="$PYZMQ_VERSION" \
    -e PYTHON_APT_VERSION="$PYTHON_APT_VERSION" \
    -e SALT_REPO_FILE=$SALT_REPO_FILE \
    -e TAG_CUSTOMER_DELIVERED="$TAG_CUSTOMER_DELIVERED" \
    -e VERSION="$VERSION" \
    -e PARCELS_NAME="$PARCELS_NAME" \
    -e PARCELS_ROOT="$PARCELS_ROOT" \
    -e PRE_WARM_PARCELS="${PRE_WARM_PARCELS}" \
    -e PRE_WARM_CSD="${PRE_WARM_CSD}" \
    -e PRE_WARM_RPMS="${PRE_WARM_RPMS}" \
    -e VPC_ID="$VPC_ID" \
    -e SUBNET_ID="$SUBNET_ID" \
    -e BASE_AMI_ID="$BASE_AMI_ID" \
    -e CM_BUILD_NUMBER="$CM_BUILD_NUMBER" \
    -e STACK_BUILD_NUMBER="$STACK_BUILD_NUMBER" \
    -e COMPOSITE_GBN="$COMPOSITE_GBN" \
    -e PARCEL_LIST_WITH_VERSIONS="$PARCEL_LIST_WITH_VERSIONS" \
    -e METADATA_FILENAME_POSTFIX="$METADATA_FILENAME_POSTFIX" \
    -e CDP_TELEMETRY_VERSION="$CDP_TELEMETRY_VERSION" \
    -e CDP_LOGGING_AGENT_VERSION="$CDP_LOGGING_AGENT_VERSION" \
    -e JUMPGATE_AGENT_RPM_URL="$JUMPGATE_AGENT_RPM_URL" \
    -e CEM_AGENT_RPM_URL="$CEM_AGENT_RPM_URL" \
    -e FREEIPA_PLUGIN_RPM_URL="$FREEIPA_PLUGIN_RPM_URL" \
    -e FREEIPA_HEALTH_AGENT_RPM_URL="$FREEIPA_HEALTH_AGENT_RPM_URL" \
    -e FREEIPA_LDAP_AGENT_RPM_URL="$FREEIPA_LDAP_AGENT_RPM_URL" \
    -e IMAGE_UUID="$IMAGE_UUID" \
    -e CLOUD_PROVIDER="$CLOUD_PROVIDER" \
    -e SSH_PUBLIC_KEY="$SSH_PUBLIC_KEY" \
    -e FIPS_MODE="$FIPS_MODE" \
    -e STIG_ENABLED="$STIG_ENABLED" \
    -e OSCAP_SCAN_ENABLED="$OSCAP_SCAN_ENABLED" \
    -e TRIVY_SCAN_ENABLED="$TRIVY_SCAN_ENABLED" \
    -e PACKER_VERSION="$PACKER_VERSION" \
    -e DEFAULT_JAVA_MAJOR_VERSION="$DEFAULT_JAVA_MAJOR_VERSION" \
    -e SALTBOOT_VERSION="$SALTBOOT_VERSION" \
    -e SALTBOOT_HTTPS_ENABLED="$SALTBOOT_HTTPS_ENABLED" \
    -e PACKER_GITHUB_API_TOKEN="$PACKER_GITHUB_API_TOKEN" \
    -e CLOUDERA_ROOT_CA \
    -v /var/run/docker.sock:/var/run/docker.sock \
    -v $PWD:$PWD \
    -w $PWD \
    --entrypoint /bin/bash \
    $dockerOpts \
    hashicorp/packer:$PACKER_VERSION \
    -c "./scripts/packer-command.sh $* $packerFile"
}

main() {
  echo $IMAGE_NAME
  packer_in_container "$@"
}

[[ "$0" == "$BASH_SOURCE" ]] && main "$@"
