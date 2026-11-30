BASE_NAME ?= cb
DESCRIPTION ?= "Official Cloudbreak image"
STACK_VERSION ?= ""
ATLAS_PROJECT ?= "cloudbreak"
ENABLE_POSTPROCESSORS ?= ""
FIPS_MODE ?= false
STIG_ENABLED ?= false
OSCAP_SCAN_ENABLED ?= false
TRIVY_SCAN_ENABLED ?= false
OWNER_TAG ?= "cloudbreak-dev"
IMAGE_OWNER_TAG ?= "cloudbreak-dev"
RELEASE_ID_TAG ?= ""
CLOUDERA_USAGE_TYPE_TAG = $(shell ./scripts/get-cloudera-usage-type-tag.sh "$(IMAGE_OWNER_TAG)" "$(RELEASE_ID_TAG)")
OPTIONAL_STATES ?= ""
# for splitting image copy (test and prod phases)
IMAGE_COPY_PHASE ?= ""
ARCHITECTURE ?= x86_64

# Openstack parameters specification
ifeq ($(CLOUD_PROVIDER),Openstack)
    OPENSTACK_NETWORK_UUID ?= "6df0e3b6-7aa4-4eb3-9c8e-22703a57dbcc"
    OPENSTACK_INSTANCE_TYPE ?= "m1.large"
	OPENSTACK_REGION_NAME ?= "iopscloud"
	OPENSTACK_PROJECT_NAME ?= "cloudbreak"
	OPENSTACK_PROJECT_DOMAIN_ID ?= "default"
	OPENSTACK_USER_DOMAIN_ID ?= "default"
	OPENSTACK_AUTH_URL ?= "https://cloudera-iopscloud.platform9.net/keystone/v3"
	OPENSTACK_SOURCE_IMAGE_UUID ?= $(shell ./scripts/get-source-image-property.py imageId OpenStack "$(OS)" _ _ _ _ )
endif

# Azure VM image specifications
ifeq ($(CLOUD_PROVIDER),Azure)
	PRIVATE_VIRTUAL_NETWORK_WITH_PUBLIC_IP ?= false
	AZURE_INITIAL_COPY ?= true

	ifdef BUILD_RESOURCE_GROUP_NAME
		ifdef ARM_BUILD_REGION
$(error BUILD_RESOURCE_GROUP_NAME and ARM_BUILD_REGION should not be set together)
		endif
	else
		ARM_BUILD_REGION ?= northeurope
	endif

	ifeq ($(OS),centos7)
		AZURE_IMAGE_PUBLISHER ?= OpenLogic
		AZURE_IMAGE_OFFER ?= CentOS
		AZURE_IMAGE_SKU ?= 7.6
	else ifeq ($(OS),redhat10)
		AZURE_IMAGE_PUBLISHER ?= RedHat
		AZURE_IMAGE_OFFER ?= RHEL
		AZURE_IMAGE_SKU ?= $(shell ./scripts/get-source-image-property.py imageId Azure "$(OS)" _ x86_64 "$(IMAGE_TYPE)" "$(STACK_VERSION)" )
	else
		AZURE_IMAGE_PUBLISHER ?= RedHat
		AZURE_IMAGE_OFFER ?= rhel-byos
		AZURE_IMAGE_SKU ?= $(shell ./scripts/get-source-image-property.py imageId Azure "$(OS)" _ x86_64 "$(IMAGE_TYPE)" "$(STACK_VERSION)" )
	endif

	ifdef OS_VERSION
		PLAN_NAME ?= $(shell ./scripts/get-source-image-property.py planName Azure "$(OS)" "$(OS_VERSION)" _ _ _ )
	endif

	ifeq ($(AZURE_HYPER_V_GENERATION),2)
		ifeq ($(origin AZURE_IMAGE_SKU),file)
			AZURE_IMAGE_SKU := $(AZURE_IMAGE_SKU)-gen2
		endif
	endif
endif

# AWS source ami and instance type specification
ifeq ($(CLOUD_PROVIDER),AWS)
	ifeq ($(ARCHITECTURE),arm64)
		AWS_INSTANCE_TYPE ?= r7gd.2xlarge
	else
		AWS_INSTANCE_TYPE ?= t3.2xlarge
	endif
	ifeq ($(OS),centos7)
		AWS_SOURCE_AMI ?= ami-098f55b4287a885ba
	else
		AWS_SOURCE_AMI ?= $(shell ./scripts/get-source-image-property.py imageId AWS "$(OS)" _ "$(ARCHITECTURE)" "$(IMAGE_TYPE)" "$(STACK_VERSION)" )
	endif
endif

# AWS_GOV source ami specification
ifeq ($(CLOUD_PROVIDER),AWS_GOV)
	AWS_INSTANCE_TYPE ?= t3.2xlarge
	AWS_GOV_SOURCE_AMI ?= $(shell ./scripts/get-source-image-property.py imageId AWS_GOV "$(OS)" _ "$(ARCHITECTURE)" "$(IMAGE_TYPE)" "$(STACK_VERSION)" )
endif

# GCP source image specification
ifeq ($(CLOUD_PROVIDER),GCP)
	ifeq ($(OS),centos7)
		GCP_SOURCE_IMAGE ?= centos-7-v20200811
	else
		GCP_SOURCE_IMAGE ?= $(shell ./scripts/get-source-image-property.py imageId GCP "$(OS)" _ "$(ARCHITECTURE)" "$(IMAGE_TYPE)" "$(STACK_VERSION)" )
	endif
endif

DOCKER_REPOSITORY ?= docker-sandbox.infra.cloudera.com
DOCKER_REPO_USERNAME ?= ""
DOCKER_REPO_PASSWORD ?= ""

# This needs to be changed if there is a version change in fluent components. See usage in the salt files in the Cloudbreak repo.
# Deprecated: do not increase it anymore, but it can be removed only if no images in use with date before this line is committed.
FLUENT_PREWARM_TAG ?= "fluent_prewarmed_v5"
# This needs to be changed if there is a version change in cdp-telemetry cli component. See usage in the salt files in the Cloudbreak repo.
# Deprecated: do not increase it anymore, but it can be removed only if no images in use with date before this line is committed.
CDP_TELEMETRY_PREWARM_TAG ?= "cdp_telemetry_prewarmed_v12"
# This needs to be changed if there is a version change in components other than fluent, or if there are relevant changes to the salt scripts in Cloudbreak.
PREWARM_TAG ?= "prewarmed_v1"

###############################
# DO NOT EDIT BELOW THIS LINE #
###############################

## https://github.com/hashicorp/packer/issues/6536
AWS_MAX_ATTEMPTS ?= 300
PACKAGE_VERSIONS ?= ""
SALT_VERSION ?= $(shell ./scripts/get-salt-version.sh $(BASE_NAME) $(STACK_VERSION) $(OS))
SALT_PATH ?= /opt/salt_$(SALT_VERSION)
SALT_NEWER_PYZMQ = $(shell echo "$(SALT_VERSION)>=3006.4" | bc)
ifeq ($(SALT_NEWER_PYZMQ),1)
	PYZMQ_VERSION ?= 25.0.2
else
	PYZMQ_VERSION ?= 19.0
endif
SALTBOOT_VERSION ?= "0.14.8"
ifneq ($(CLOUD_PROVIDER),YARN)
	ifneq ($(OS),centos7)
		SALTBOOT_MINOR_VERSION = $(shell echo $(SALTBOOT_VERSION) | cut -d. -f2)
		SALTBOOT_PATCH_VERSION = $(shell echo $(SALTBOOT_VERSION) | cut -d. -f3)
		ifeq ($(shell [[ ($(SALTBOOT_MINOR_VERSION) -eq 14 && $(SALTBOOT_PATCH_VERSION) -ge 3) || $(SALTBOOT_MINOR_VERSION) -ge 15 ]] && echo true),true)
			SALTBOOT_HTTPS_ENABLED ?= true
		else
			SALTBOOT_HTTPS_ENABLED ?= false
		endif
	endif
endif

ifndef IMAGE_NAME
    LONG_EPOCH := $(shell date +%s%3N)
    ifeq ($(BASE_NAME),freeipa)
        # Case 1: freeipa
        export IMAGE_NAME := freeipa-$(LONG_EPOCH)
    else ifeq ($(STACK_VERSION),)
        # Case 2: STACK_VERSION is empty (Base Image)
        export IMAGE_NAME := base-$(LONG_EPOCH)
    else
        # Case 3: STACK_VERSION exists (CDP Image)
        # We lowercase the version and strip dots
        V_SHORT := $(shell echo $(STACK_VERSION) | tr -d . | cut -c1-4 | tr '[:upper:]' '[:lower:]')
        export IMAGE_NAME := cdp-$(V_SHORT)-$(LONG_EPOCH)
    endif
    $(echo IMAGE_NAME was not defined. Generated value: $(IMAGE_NAME))
endif

IMAGE_SIZE=$(shell ./scripts/get-image-size.sh $(CLOUD_PROVIDER) $(OS) $(STACK_VERSION) $(ARCHITECTURE))

ifeq ($(MAKE_PUBLIC_SNAPSHOTS),yes)
	AWS_SNAPSHOT_GROUPS = "all"
endif

ifeq ($(MAKE_PUBLIC_AMIS),yes)
	AWS_AMI_GROUPS = "all"
endif

TAG_CUSTOMER_DELIVERED ?= "No"
INCLUDE_FLUENT ?= "Yes"
INCLUDE_CDP_TELEMETRY ?= "Yes"
USE_TELEMETRY_ARCHIVE ?= "Yes"

ENVS=METADATA_FILENAME_POSTFIX=$(METADATA_FILENAME_POSTFIX) DESCRIPTION=$(DESCRIPTION) STACK_TYPE=$(STACK_TYPE) MPACK_URLS=$(MPACK_URLS) HDP_VERSION=$(HDP_VERSION) BASE_NAME=$(BASE_NAME) IMAGE_NAME=$(IMAGE_NAME) IMAGE_SIZE=$(IMAGE_SIZE) INCLUDE_CDP_TELEMETRY=$(INCLUDE_CDP_TELEMETRY) INCLUDE_FLUENT=$(INCLUDE_FLUENT) USE_TELEMETRY_ARCHIVE=$(USE_TELEMETRY_ARCHIVE) ENABLE_POSTPROCESSORS=$(ENABLE_POSTPROCESSORS) IMAGE_TYPE=$(IMAGE_TYPE) OPTIONAL_STATES=$(OPTIONAL_STATES) PREINSTALLED_JAVA_HOME=${PREINSTALLED_JAVA_HOME} OWNER_TAG=${OWNER_TAG} CLOUDERA_USAGE_TYPE_TAG=${CLOUDERA_USAGE_TYPE_TAG} REPOSITORY_TYPE=${REPOSITORY_TYPE} PACKAGE_VERSIONS=$(PACKAGE_VERSIONS) SALT_VERSION=$(SALT_VERSION) SALT_PATH=$(SALT_PATH) PYZMQ_VERSION=$(PYZMQ_VERSION) PYTHON_APT_VERSION=$(PYTHON_APT_VERSION) AWS_MAX_ATTEMPTS=$(AWS_MAX_ATTEMPTS) TRACE=1 AWS_SNAPSHOT_GROUPS=$(AWS_SNAPSHOT_GROUPS) AWS_SNAPSHOT_USER=$(AWS_SNAPSHOT_USER) AWS_AMI_GROUPS=$(AWS_AMI_GROUPS) AWS_AMI_ORG_ARN=$(AWS_AMI_ORG_ARN) TAG_CUSTOMER_DELIVERED=$(TAG_CUSTOMER_DELIVERED) VERSION=$(VERSION) PARCELS_NAME=$(PARCELS_NAME) PARCELS_ROOT=$(PARCELS_ROOT) SUBNET_ID=$(SUBNET_ID) VPC_ID=$(VPC_ID) VIRTUAL_NETWORK_RESOURCE_GROUP_NAME=$(VIRTUAL_NETWORK_RESOURCE_GROUP_NAME) ARM_BUILD_REGION=$(ARM_BUILD_REGION) PRE_WARM_PARCELS=$(PRE_WARM_PARCELS) PRE_WARM_CSD=$(PRE_WARM_CSD) PRE_WARM_RPMS=$(PRE_WARM_RPMS) SLES_REGISTRATION_CODE=$(SLES_REGISTRATION_CODE) FLUENT_PREWARM_TAG=$(FLUENT_PREWARM_TAG) CDP_TELEMETRY_PREWARM_TAG=$(CDP_TELEMETRY_PREWARM_TAG) PREWARM_TAG=$(PREWARM_TAG) CLOUD_PROVIDER=$(CLOUD_PROVIDER) SSH_PUBLIC_KEY="$(SSH_PUBLIC_KEY)" FIPS_MODE=$(FIPS_MODE) STIG_ENABLED=$(STIG_ENABLED) OSCAP_SCAN_ENABLED=$(OSCAP_SCAN_ENABLED) TRIVY_SCAN_ENABLED=$(TRIVY_SCAN_ENABLED) SALTBOOT_VERSION=$(SALTBOOT_VERSION) SALTBOOT_HTTPS_ENABLED=$(SALTBOOT_HTTPS_ENABLED)

GITHUB_ORG ?= hortonworks
GITHUB_REPO ?= cloudbreak-images-metadata

# it testing, atlas uploads should go to mocking artifact slush
#PACKER_VARS=
GIT_REV=$(shell git rev-parse HEAD)
GIT_BRANCH=$(shell git rev-parse --abbrev-ref HEAD)
GIT_TAG=$(shell git describe --exact-match --tags 2>/dev/null)

ifdef DOCKER_VERSION
	PACKER_VARS+=-var yum_version_docker=$(DOCKER_VERSION)
endif

ifeq ($(MOCK),true)
	PACKER_OPTS=$(PACKER_VARS) -var atlas_artifact=mock
else
	PACKER_OPTS+=$(PACKER_VARS)
endif

ifeq ($(IMAGE_TYPE),freeipa)
	BASE_NAME=freeipa
endif

GCP_STORAGE_BUNDLE ?= cloudera-$(BASE_NAME)-images
GCP_STORAGE_BUNDLE_LOG ?= cloudera-$(BASE_NAME)-images

# AWS AMI region definitions for the different states
define AWS_AMI_REGIONS_TEST_PHASE
us-west-1,us-west-2,eu-central-1,eu-west-1
endef

# AWS region me-south-1 has been temporarily removed due to a data center outage.
# https://cloudera.atlassian.net/browse/CB-32397
define AWS_AMI_REGIONS_ALL
ap-northeast-1,ap-northeast-2,ap-south-1,ap-south-2,ap-southeast-1,ap-southeast-2,ap-southeast-3,ca-central-1,ca-west-1,eu-central-1,eu-west-1,eu-west-2,eu-west-3,sa-east-1,us-east-1,us-east-2,us-west-1,us-west-2,eu-north-1,eu-south-1,af-south-1,ap-east-1,eu-south-2,eu-central-2,me-central-1,il-central-1,ap-northeast-3,ap-southeast-4,ap-southeast-5,ap-southeast-7,mx-central-1,ap-east-2,ap-southeast-6
endef

ifndef AWS_AMI_REGIONS
AWS_AMI_REGIONS=$(AWS_AMI_REGIONS_ALL)
ifeq ($(IMAGE_COPY_PHASE),test)
	AWS_AMI_REGIONS=$(AWS_AMI_REGIONS_TEST_PHASE)
else ifeq ($(IMAGE_COPY_PHASE),internal-test)
	AWS_AMI_REGIONS=$(AWS_AMI_REGIONS_TEST_PHASE)
endif
endif

# Azure storage account definitions for the different states
define AZURE_STORAGE_ACCOUNTS_TEST_PHASE
West US:cldrwestus,\
West US 2:cldrwestus2,\
East US:cldreastus,\
East US 2:cldreastus2,\
Central US:cldrcentralus
endef

define AZURE_STORAGE_ACCOUNTS_INTERNAL_TEST_PHASE
West US:cldrwestus,\
West US 2:cldrwestus2,\
East US 2:cldreastus2,\
Central US:cldrcentralus
endef

define AZURE_STORAGE_ACCOUNTS_ALL
East Asia:cldreastasia,\
East US:cldreastus,\
Central US:cldrcentralus,\
North Europe:cldrnortheurope,\
South Central US:cldrsouthcentralus,\
North Central US:cldrnorthcentralus,\
East US 2:cldreastus2,\
Japan East:cldrjapaneast,\
Japan West:cldrjapanwest,\
Southeast Asia:cldrsoutheastasia,\
West US:cldrwestus,\
West Europe:cldrwesteurope,\
Brazil South:cldrbrazilsouth,\
Canada East:cldrcanadaeast,\
Canada Central:cldrcanadacentral,\
Australia East:cldraustraliaeast,\
Australia Southeast:cldraustralisoutheast,\
Central India:cldrcentralindia,\
Korea Central:cldrkoreacentral,\
Korea South:cldrkoreasouth,\
South India:cldrsouthindia,\
UK South:cldruksouth,\
West Central US:cldrwestcentralus,\
UK West:cldrukwest,\
West US 2:cldrwestus2,\
West India:cldrwestindia,\
Australia Central:cldraustraliacentral,\
UAE North:cldruaenorth,\
South Africa North:cldrsouthafricanorth,\
France Central:cldrfrancecentral,\
Switzerland North:cldrswitzerlandnorth,\
Germany West Central:cldrgermanywestcentral,\
Norway East:cldrnorwayeast,\
Qatar Central:cldrqatarcentral
endef

ifndef AZURE_STORAGE_ACCOUNTS
AZURE_STORAGE_ACCOUNTS=$(AZURE_STORAGE_ACCOUNTS_ALL)
ifeq ($(IMAGE_COPY_PHASE),test)
	AZURE_STORAGE_ACCOUNTS=$(AZURE_STORAGE_ACCOUNTS_TEST_PHASE)
else ifeq ($(IMAGE_COPY_PHASE),internal-test)
	AZURE_STORAGE_ACCOUNTS=$(AZURE_STORAGE_ACCOUNTS_INTERNAL_TEST_PHASE)
endif
endif

ifndef AWS_GOV_AMI_REGIONS
define AWS_GOV_AMI_REGIONS
us-gov-west-1,us-gov-east-1
endef
endif

AZURE_BUILD_STORAGE_ACCOUNT ?= "West US:cldrwestus"

S3_TARGET ?= "s3://public-repo-1.hortonworks.com/HDP/cloudbreak"

# Every make target is appended with await-docker as a dependency.
ifdef DOCKER_HOST
SPECIFIED_TARGETS := $(MAKECMDGOALS)
$(SPECIFIED_TARGETS): await-docker
endif

# Exponential back-off is implemented. Read await-docker-daemon.sh
.PHONY: await-docker
await-docker:
	MAX_BACKOFF_WAIT_TIME_SECONDS=16 ./scripts/await-docker-daemon.sh

show-image-name:
	@echo IMAGE_NAME=$(IMAGE_NAME)

build-openstack-redhat9:
	$(ENVS) \
	OS=redhat9 \
	OS_TYPE=redhat9 \
	ARCHITECTURE=$(ARCHITECTURE) \
	OPENSTACK_SOURCE_IMAGE_UUID=$(OPENSTACK_SOURCE_IMAGE_UUID) \
    OPENSTACK_NETWORK_UUID=$(OPENSTACK_NETWORK_UUID) \
    OPENSTACK_INSTANCE_TYPE=$(OPENSTACK_INSTANCE_TYPE) \
	OPENSTACK_REGION_NAME=$(OPENSTACK_REGION_NAME) \
	OPENSTACK_PROJECT_NAME=$(OPENSTACK_PROJECT_NAME) \
	OPENSTACK_PROJECT_DOMAIN_ID=$(OPENSTACK_PROJECT_DOMAIN_ID) \
	OPENSTACK_USER_DOMAIN_ID=$(OPENSTACK_USER_DOMAIN_ID) \
	OPENSTACK_AUTH_URL=$(OPENSTACK_AUTH_URL) \
	ATLAS_ARTIFACT_TYPE=Openstack \
	SALT_INSTALL_OS=redhat \
	./scripts/packer.sh build -only=openstack-redhat9 $(PACKER_OPTS)
	IMAGE_NAME=$(IMAGE_NAME) \
	OPENSTACK_AUTH_URL=$(OPENSTACK_AUTH_URL) \
	OPENSTACK_REGION_NAME=$(OPENSTACK_REGION_NAME) \
	OPENSTACK_PROJECT_NAME=$(OPENSTACK_PROJECT_NAME) \
	OPENSTACK_PROJECT_DOMAIN_ID=$(OPENSTACK_PROJECT_DOMAIN_ID) \
	OPENSTACK_USER_DOMAIN_ID=$(OPENSTACK_USER_DOMAIN_ID) \
	CB_OPENSTACK_CLI_TOOLS_VERSION="1.0.0" \
	./scripts/openstack-post-burn-steps.sh

build-aws-centos7-base:
	$(ENVS) \
	AWS_AMI_REGIONS="us-west-1" \
	AWS_SOURCE_AMI=$(AWS_SOURCE_AMI) \
	AWS_INSTANCE_TYPE=$(AWS_INSTANCE_TYPE) \
	OS=centos7 \
	OS_TYPE=redhat7 \
	ATLAS_ARTIFACT_TYPE=amazon \
	SALT_INSTALL_OS=centos \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	./scripts/packer.sh build -color=false -only=aws-centos7 $(PACKER_OPTS)

build-aws-centos7:
	@ METADATA_FILENAME_POSTFIX=$(METADATA_FILENAME_POSTFIX) make build-aws-centos7-base
	$(ENVS) \
	AWS_AMI_REGIONS="$(AWS_AMI_REGIONS)" \
	AWS_SOURCE_AMI=$(AWS_SOURCE_AMI) \
	AWS_INSTANCE_TYPE=$(AWS_INSTANCE_TYPE) \
	ATLAS_ARTIFACT_TYPE=amazon \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	./scripts/sparseimage/packer.sh build -color=false -force $(PACKER_OPTS)

build-aws-redhat8:
	$(ENVS) \
	AWS_AMI_REGIONS="us-west-1" \
	AWS_SOURCE_AMI=$(AWS_SOURCE_AMI) \
	AWS_INSTANCE_TYPE=$(AWS_INSTANCE_TYPE) \
	OS=redhat8 \
	OS_TYPE=redhat8 \
	ARCHITECTURE=$(ARCHITECTURE) \
	ATLAS_ARTIFACT_TYPE=amazon \
	SALT_INSTALL_OS=redhat \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	./scripts/packer.sh build -color=false -only=aws-redhat8 $(PACKER_OPTS)

build-aws-redhat9:
	$(ENVS) \
	AWS_AMI_REGIONS="us-west-1" \
	AWS_SOURCE_AMI=$(AWS_SOURCE_AMI) \
	AWS_INSTANCE_TYPE=$(AWS_INSTANCE_TYPE) \
	OS=redhat9 \
	OS_TYPE=redhat9 \
	ARCHITECTURE=$(ARCHITECTURE) \
	ATLAS_ARTIFACT_TYPE=amazon \
	SALT_INSTALL_OS=redhat \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	./scripts/packer.sh build -color=false -only=aws-redhat9 $(PACKER_OPTS)

build-aws-redhat10:
	$(ENVS) \
	AWS_AMI_REGIONS="us-west-1" \
	AWS_SOURCE_AMI=$(AWS_SOURCE_AMI) \
	AWS_INSTANCE_TYPE=$(AWS_INSTANCE_TYPE) \
	OS=redhat10 \
	OS_TYPE=redhat10 \
	ARCHITECTURE=$(ARCHITECTURE) \
	ATLAS_ARTIFACT_TYPE=amazon \
	SALT_INSTALL_OS=redhat \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	./scripts/packer.sh build -color=false -only=aws-redhat10 $(PACKER_OPTS)

build-azure-redhat8:
	$(ENVS) \
	AZURE_STORAGE_ACCOUNTS=$(AZURE_BUILD_STORAGE_ACCOUNT) \
	OS=redhat8 \
	OS_TYPE=redhat8 \
	ATLAS_ARTIFACT_TYPE=azure-arm \
	SALT_INSTALL_OS=redhat \
	AZURE_IMAGE_VHD=$(AZURE_IMAGE_VHD) \
	AZURE_IMAGE_PUBLISHER=$(AZURE_IMAGE_PUBLISHER) \
	AZURE_IMAGE_OFFER=$(AZURE_IMAGE_OFFER) \
	AZURE_IMAGE_SKU=$(AZURE_IMAGE_SKU) \
	BUILD_RESOURCE_GROUP_NAME=$(BUILD_RESOURCE_GROUP_NAME) \
	PRIVATE_VIRTUAL_NETWORK_WITH_PUBLIC_IP=$(PRIVATE_VIRTUAL_NETWORK_WITH_PUBLIC_IP) \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	./scripts/packer.sh build -color=false -only=arm-redhat8 $(PACKER_OPTS)
ifeq ($(AZURE_INITIAL_COPY),true)
	TRACE=1 AZURE_STORAGE_ACCOUNTS=$(AZURE_BUILD_STORAGE_ACCOUNT) ./scripts/azure-managed-image-to-blob.sh
endif

build-azure-redhat9:
	$(ENVS) \
	AZURE_STORAGE_ACCOUNTS=$(AZURE_BUILD_STORAGE_ACCOUNT) \
	OS=redhat9 \
	OS_TYPE=redhat9 \
	ATLAS_ARTIFACT_TYPE=azure-arm \
	SALT_INSTALL_OS=redhat \
	AZURE_IMAGE_VHD=$(AZURE_IMAGE_VHD) \
	AZURE_IMAGE_PUBLISHER=$(AZURE_IMAGE_PUBLISHER) \
	AZURE_IMAGE_OFFER=$(AZURE_IMAGE_OFFER) \
	AZURE_IMAGE_SKU=$(AZURE_IMAGE_SKU) \
	BUILD_RESOURCE_GROUP_NAME=$(BUILD_RESOURCE_GROUP_NAME) \
	PRIVATE_VIRTUAL_NETWORK_WITH_PUBLIC_IP=$(PRIVATE_VIRTUAL_NETWORK_WITH_PUBLIC_IP) \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	./scripts/packer.sh build -color=false -only=arm-redhat9 $(PACKER_OPTS)
ifeq ($(AZURE_INITIAL_COPY),true)
	TRACE=1 AZURE_STORAGE_ACCOUNTS=$(AZURE_BUILD_STORAGE_ACCOUNT) ./scripts/azure-managed-image-to-blob.sh
endif

build-azure-redhat10:
	$(ENVS) \
	AZURE_STORAGE_ACCOUNTS=$(AZURE_BUILD_STORAGE_ACCOUNT) \
	OS=redhat10 \
	OS_TYPE=redhat10 \
	ATLAS_ARTIFACT_TYPE=azure-arm \
	SALT_INSTALL_OS=redhat \
	AZURE_IMAGE_VHD=$(AZURE_IMAGE_VHD) \
	AZURE_IMAGE_PUBLISHER=$(AZURE_IMAGE_PUBLISHER) \
	AZURE_IMAGE_OFFER=$(AZURE_IMAGE_OFFER) \
	AZURE_IMAGE_SKU=$(AZURE_IMAGE_SKU) \
	BUILD_RESOURCE_GROUP_NAME=$(BUILD_RESOURCE_GROUP_NAME) \
	PRIVATE_VIRTUAL_NETWORK_WITH_PUBLIC_IP=$(PRIVATE_VIRTUAL_NETWORK_WITH_PUBLIC_IP) \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	./scripts/packer.sh build -color=false -only=arm-redhat10 $(PACKER_OPTS)
ifeq ($(AZURE_INITIAL_COPY),true)
	TRACE=1 AZURE_STORAGE_ACCOUNTS=$(AZURE_BUILD_STORAGE_ACCOUNT) ./scripts/azure-managed-image-to-blob.sh
endif

build-gc-redhat8:
	@ METADATA_FILENAME_POSTFIX=$(METADATA_FILENAME_POSTFIX)
	$(ENVS) \
	OS=redhat8 \
	OS_TYPE=redhat8 \
	GCP_SOURCE_IMAGE=$(GCP_SOURCE_IMAGE) \
	ATLAS_ARTIFACT_TYPE=google \
	GCP_STORAGE_BUNDLE=$(GCP_STORAGE_BUNDLE) \
	GCP_STORAGE_BUNDLE_LOG=$(GCP_STORAGE_BUNDLE_LOG) \
	SALT_INSTALL_OS=redhat \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	./scripts/packer.sh build -color=false -only=gc-redhat8 $(PACKER_OPTS)

build-gc-redhat9:
	@ METADATA_FILENAME_POSTFIX=$(METADATA_FILENAME_POSTFIX)
	$(ENVS) \
	OS=redhat9 \
	OS_TYPE=redhat9 \
	GCP_SOURCE_IMAGE=$(GCP_SOURCE_IMAGE) \
	ATLAS_ARTIFACT_TYPE=google \
	GCP_STORAGE_BUNDLE=$(GCP_STORAGE_BUNDLE) \
	GCP_STORAGE_BUNDLE_LOG=$(GCP_STORAGE_BUNDLE_LOG) \
	SALT_INSTALL_OS=redhat \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	./scripts/packer.sh build -color=false -only=gc-redhat9 $(PACKER_OPTS)

build-gc-redhat10:
	@ METADATA_FILENAME_POSTFIX=$(METADATA_FILENAME_POSTFIX)
	$(ENVS) \
	OS=redhat10 \
	OS_TYPE=redhat10 \
	GCP_SOURCE_IMAGE=$(GCP_SOURCE_IMAGE) \
	ATLAS_ARTIFACT_TYPE=google \
	GCP_STORAGE_BUNDLE=$(GCP_STORAGE_BUNDLE) \
	GCP_STORAGE_BUNDLE_LOG=$(GCP_STORAGE_BUNDLE_LOG) \
	SALT_INSTALL_OS=redhat \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	./scripts/packer.sh build -color=false -only=gc-redhat10 $(PACKER_OPTS)

copy-aws-images:
	docker run -i --rm \
		-v "${PWD}/scripts:/scripts" \
		-w /scripts \
		-e AWS_ACCESS_KEY_ID=$(AWS_ACCESS_KEY_ID) \
		-e AWS_SECRET_ACCESS_KEY=$(AWS_SECRET_ACCESS_KEY) \
		-e AWS_AMI_REGIONS=$(AWS_AMI_REGIONS) \
		-e IMAGE_NAME=$(IMAGE_NAME) \
		-e SOURCE_LOCATION=$(SOURCE_LOCATION) \
		-e MAKE_PUBLIC_AMIS=$(MAKE_PUBLIC_AMIS) \
		-e MAKE_PUBLIC_SNAPSHOTS=$(MAKE_PUBLIC_SNAPSHOTS) \
		-e AWS_AMI_ORG_ARN=$(AWS_AMI_ORG_ARN) \
		-e AWS_SNAPSHOT_USER=$(AWS_SNAPSHOT_USER) \
		--entrypoint="/bin/bash" \
		amazon/aws-cli -c "./aws-copy.sh"

build-aws-gov-redhat8:
	$(ENVS) \
	AWS_AMI_REGIONS="us-gov-west-1" \
	AWS_GOV_SOURCE_AMI=$(AWS_GOV_SOURCE_AMI) \
	AWS_INSTANCE_TYPE=$(AWS_INSTANCE_TYPE) \
	OS=redhat8 \
	OS_TYPE=redhat8 \
	ATLAS_ARTIFACT_TYPE=amazon-gov \
	SALT_INSTALL_OS=redhat \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	PACKER_VERSION="1.8.3" \
	./scripts/packer.sh build -color=false -only=aws-gov-redhat8 $(PACKER_OPTS)

build-aws-gov-redhat9:
	$(ENVS) \
	AWS_AMI_REGIONS="us-gov-west-1" \
	AWS_GOV_SOURCE_AMI=$(AWS_GOV_SOURCE_AMI) \
	AWS_INSTANCE_TYPE=$(AWS_INSTANCE_TYPE) \
	OS=redhat9 \
	OS_TYPE=redhat9 \
	ATLAS_ARTIFACT_TYPE=amazon-gov \
	SALT_INSTALL_OS=redhat \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	PACKER_VERSION="1.8.3" \
	./scripts/packer.sh build -color=false -only=aws-gov-redhat9 $(PACKER_OPTS)

copy-aws-gov-images:
	docker run -i --rm \
		-v "${PWD}/scripts:/scripts" \
		-w /scripts \
		-e AWS_ACCESS_KEY_ID=$(AWS_ACCESS_KEY_ID) \
		-e AWS_SECRET_ACCESS_KEY=$(AWS_SECRET_ACCESS_KEY) \
		-e AWS_AMI_REGIONS=$(AWS_GOV_AMI_REGIONS) \
		-e IMAGE_NAME=$(IMAGE_NAME) \
		-e SOURCE_LOCATION=$(SOURCE_LOCATION) \
		-e MAKE_PUBLIC_AMIS=$(MAKE_PUBLIC_AMIS) \
		-e MAKE_PUBLIC_SNAPSHOTS=$(MAKE_PUBLIC_SNAPSHOTS) \
		-e AWS_AMI_ORG_ARN=$(AWS_AMI_ORG_ARN) \
		-e AWS_SNAPSHOT_USER=$(AWS_SNAPSHOT_USER) \
		--entrypoint="/bin/bash" \
		amazon/aws-cli -c "./aws-copy.sh"

build-gc-tar-file:
	$(ENVS) \
	GCP_STORAGE_BUNDLE=$(GCP_STORAGE_BUNDLE) \
	GCP_STORAGE_BUNDLE_LOG=$(GCP_STORAGE_BUNDLE_LOG) \
	STACK_VERSION=$(STACK_VERSION) \
	GCP_LABELS="cloudera-usage-type:$(CLOUDERA_USAGE_TYPE_TAG)" \
	./scripts/bundle-gcp-image.sh

build-gc-centos7:
	@ METADATA_FILENAME_POSTFIX=$(METADATA_FILENAME_POSTFIX)
	$(ENVS) \
	OS=centos7 \
	OS_TYPE=redhat7 \
    GCP_SOURCE_IMAGE=$(GCP_SOURCE_IMAGE) \
	ATLAS_ARTIFACT_TYPE=google \
	GCP_STORAGE_BUNDLE=$(GCP_STORAGE_BUNDLE) \
	GCP_STORAGE_BUNDLE_LOG=$(GCP_STORAGE_BUNDLE_LOG) \
	SALT_INSTALL_OS=centos \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	./scripts/packer.sh build -color=false -only=gc-centos7 $(PACKER_OPTS)

build-azure-centos7:
	$(ENVS) \
	AZURE_STORAGE_ACCOUNTS=$(AZURE_BUILD_STORAGE_ACCOUNT) \
	OS=centos7 \
	OS_TYPE=redhat7 \
	ATLAS_ARTIFACT_TYPE=azure-arm \
	SALT_INSTALL_OS=centos \
	AZURE_IMAGE_VHD=$(AZURE_IMAGE_VHD) \
	AZURE_IMAGE_PUBLISHER=$(AZURE_IMAGE_PUBLISHER) \
	AZURE_IMAGE_OFFER=$(AZURE_IMAGE_OFFER) \
	AZURE_IMAGE_SKU=$(AZURE_IMAGE_SKU) \
	BUILD_RESOURCE_GROUP_NAME=$(BUILD_RESOURCE_GROUP_NAME) \
	PRIVATE_VIRTUAL_NETWORK_WITH_PUBLIC_IP=$(PRIVATE_VIRTUAL_NETWORK_WITH_PUBLIC_IP) \
	GIT_REV=$(GIT_REV) \
	GIT_BRANCH=$(GIT_BRANCH) \
	GIT_TAG=$(GIT_TAG) \
	./scripts/packer.sh build -color=false -only=arm-centos7 $(PACKER_OPTS)
ifeq ($(AZURE_INITIAL_COPY),true)
	TRACE=1 AZURE_STORAGE_ACCOUNTS=$(AZURE_BUILD_STORAGE_ACCOUNT) ./scripts/azure-copy.sh
endif

generate-aws-centos7-changelog:
ifdef IMAGE_UUID
ifdef SOURCE_IMAGE
	$(ENVS) \
	OS=centos \
	IMAGE_UUID=$(IMAGE_UUID) \
	SOURCE_IMAGE=$(SOURCE_IMAGE) \
	AWS_INSTANCE_TYPE=$(AWS_INSTANCE_TYPE) \
	./scripts/changelog/packer.sh build -color=false -only=aws-centos7 -force $(PACKER_OPTS)
endif
endif

generate-aws-redhat8-changelog:
ifdef IMAGE_UUID
ifdef SOURCE_IMAGE
	$(ENVS) \
	OS=redhat8 \
	IMAGE_UUID=$(IMAGE_UUID) \
	SOURCE_IMAGE=$(SOURCE_IMAGE) \
	AWS_INSTANCE_TYPE=$(AWS_INSTANCE_TYPE) \
	./scripts/changelog/packer.sh build -color=false -only=aws-redhat8 -force $(PACKER_OPTS)
endif
endif

generate-aws-redhat9-changelog:
ifdef IMAGE_UUID
ifdef SOURCE_IMAGE
	$(ENVS) \
	OS=redhat9 \
	IMAGE_UUID=$(IMAGE_UUID) \
	SOURCE_IMAGE=$(SOURCE_IMAGE) \
	AWS_INSTANCE_TYPE=$(AWS_INSTANCE_TYPE) \
	./scripts/changelog/packer.sh build -color=false -only=aws-redhat9 -force $(PACKER_OPTS)
endif
endif

generate-aws-redhat10-changelog:
ifdef IMAGE_UUID
ifdef SOURCE_IMAGE
	$(ENVS) \
	OS=redhat10 \
	IMAGE_UUID=$(IMAGE_UUID) \
	SOURCE_IMAGE=$(SOURCE_IMAGE) \
	AWS_INSTANCE_TYPE=$(AWS_INSTANCE_TYPE) \
	./scripts/changelog/packer.sh build -color=false -only=aws-redhat10 -force $(PACKER_OPTS)
endif
endif

generate-azure-centos7-changelog:
ifdef IMAGE_UUID
ifdef SOURCE_IMAGE
	$(ENVS) \
	OS=centos \
	IMAGE_UUID=$(IMAGE_UUID) \
	SOURCE_IMAGE=$(SOURCE_IMAGE) \
	./scripts/changelog/packer.sh build -color=false -only=arm-centos7 -force $(PACKER_OPTS)
endif
endif

generate-azure-redhat8-changelog:
ifndef PLAN_NAME
	$(error PLAN_NAME parameter is mandatory for azure redhat8 related changelog generation)
endif

ifdef IMAGE_UUID
ifdef SOURCE_IMAGE
	$(ENVS) \
	OS=redhat8 \
	IMAGE_UUID=$(IMAGE_UUID) \
	SOURCE_IMAGE=$(SOURCE_IMAGE) \
	PLAN_NAME=$(PLAN_NAME) \
	./scripts/changelog/packer.sh build -color=false -only=arm-redhat8 -force $(PACKER_OPTS)
endif
endif

generate-azure-redhat9-changelog:
ifndef PLAN_NAME
	$(error PLAN_NAME parameter is mandatory for azure redhat9 related changelog generation)
endif

ifdef IMAGE_UUID
ifdef SOURCE_IMAGE
	$(ENVS) \
	OS=redhat9 \
	IMAGE_UUID=$(IMAGE_UUID) \
	SOURCE_IMAGE=$(SOURCE_IMAGE) \
	PLAN_NAME=$(PLAN_NAME) \
	./scripts/changelog/packer.sh build -color=false -only=arm-redhat9 -force $(PACKER_OPTS)
endif
endif

generate-azure-redhat10-changelog:
ifndef PLAN_NAME
	$(error PLAN_NAME parameter is mandatory for azure redhat10 related changelog generation)
endif

ifdef IMAGE_UUID
ifdef SOURCE_IMAGE
	$(ENVS) \
	OS=redhat10 \
	IMAGE_UUID=$(IMAGE_UUID) \
	SOURCE_IMAGE=$(SOURCE_IMAGE) \
	PLAN_NAME=$(PLAN_NAME) \
	./scripts/changelog/packer.sh build -color=false -only=arm-redhat10 -force $(PACKER_OPTS)
endif
endif

generate-gc-centos7-changelog:
ifdef IMAGE_UUID
ifdef SOURCE_IMAGE
	$(ENVS) \
	OS=centos \
	IMAGE_UUID=$(IMAGE_UUID) \
	SOURCE_IMAGE=$(SOURCE_IMAGE) \
	GCP_STORAGE_BUNDLE=$(GCP_STORAGE_BUNDLE) \
	GCP_STORAGE_BUNDLE_LOG=$(GCP_STORAGE_BUNDLE_LOG) \
	STACK_VERSION=$(STACK_VERSION) \
	./scripts/changelog/packer.sh build -color=false -only=gc-centos7 -force $(PACKER_OPTS)
endif
endif

generate-gc-redhat8-changelog:
ifdef IMAGE_UUID
ifdef SOURCE_IMAGE
	$(ENVS) \
	OS=redhat8 \
	IMAGE_UUID=$(IMAGE_UUID) \
	SOURCE_IMAGE=$(SOURCE_IMAGE) \
	GCP_STORAGE_BUNDLE=$(GCP_STORAGE_BUNDLE) \
	GCP_STORAGE_BUNDLE_LOG=$(GCP_STORAGE_BUNDLE_LOG) \
	STACK_VERSION=$(STACK_VERSION) \
	./scripts/changelog/packer.sh build -color=false -only=gc-redhat8 -force $(PACKER_OPTS)
endif
endif

generate-gc-redhat9-changelog:
ifdef IMAGE_UUID
ifdef SOURCE_IMAGE
	$(ENVS) \
	OS=redhat9 \
	IMAGE_UUID=$(IMAGE_UUID) \
	SOURCE_IMAGE=$(SOURCE_IMAGE) \
	GCP_STORAGE_BUNDLE=$(GCP_STORAGE_BUNDLE) \
	GCP_STORAGE_BUNDLE_LOG=$(GCP_STORAGE_BUNDLE_LOG) \
	STACK_VERSION=$(STACK_VERSION) \
	./scripts/changelog/packer.sh build -color=false -only=gc-redhat9 -force $(PACKER_OPTS)
endif
endif

generate-gc-redhat10-changelog:
ifdef IMAGE_UUID
ifdef SOURCE_IMAGE
	$(ENVS) \
	OS=redhat10 \
	IMAGE_UUID=$(IMAGE_UUID) \
	SOURCE_IMAGE=$(SOURCE_IMAGE) \
	GCP_STORAGE_BUNDLE=$(GCP_STORAGE_BUNDLE) \
	GCP_STORAGE_BUNDLE_LOG=$(GCP_STORAGE_BUNDLE_LOG) \
	STACK_VERSION=$(STACK_VERSION) \
	./scripts/changelog/packer.sh build -color=false -only=gc-redhat10 -force $(PACKER_OPTS)
endif
endif

generate-aws-gov-redhat8-changelog:
ifdef IMAGE_UUID
ifdef SOURCE_IMAGE
	$(ENVS) \
	OS=redhat8 \
	IMAGE_UUID=$(IMAGE_UUID) \
	SOURCE_IMAGE=$(SOURCE_IMAGE) \
	AWS_INSTANCE_TYPE=$(AWS_INSTANCE_TYPE) \
	./scripts/changelog/packer.sh build -color=false -only=aws-gov-redhat8 -force $(PACKER_OPTS)
endif
endif

generate-aws-gov-redhat9-changelog:
ifdef IMAGE_UUID
ifdef SOURCE_IMAGE
	$(ENVS) \
	OS=redhat9 \
	IMAGE_UUID=$(IMAGE_UUID) \
	SOURCE_IMAGE=$(SOURCE_IMAGE) \
	AWS_INSTANCE_TYPE=$(AWS_INSTANCE_TYPE) \
	./scripts/changelog/packer.sh build -color=false -only=aws-gov-redhat9 -force $(PACKER_OPTS)
endif
endif

get-azure-storage-accounts:
	@ AZURE_STORAGE_ACCOUNTS="$(AZURE_STORAGE_ACCOUNTS)" TARGET_LOCATIONS="$(TARGET_LOCATIONS)" ./scripts/get-azure-storage-accounts.sh

copy-azure-images:
	TRACE=1 AZURE_STORAGE_ACCOUNTS="$(AZURE_STORAGE_ACCOUNTS)" AZURE_IMAGE_NAME="$(AZURE_IMAGE_NAME)" ./scripts/azure-copy.sh

docker-build-centos79:
	echo "Building CentOS 7.9 image for YCloud"
	@ OS=centos7 OS_TYPE=redhat7 CLOUD_PROVIDER=YARN TAG=centos-79 DIR=centos7.9 make docker-build

docker-build-redhat88:
	echo "Building RHEL 8.8 image for YCloud"
	@ OS=redhat8 OS_TYPE=redhat8 CLOUD_PROVIDER=YARN TAG=redhat-88 DIR=redhat8 make docker-build

docker-build-redhat8:
	echo "Building RHEL 8.10 image for YCloud"
	@ OS=redhat8 OS_TYPE=redhat8 CLOUD_PROVIDER=YARN TAG=redhat-8 DIR=redhat8.10 make docker-build

docker-build-redhat9:
	echo "Building RHEL 9.6 image for YCloud"
	@ OS=redhat9 OS_TYPE=redhat9 CLOUD_PROVIDER=YARN TAG=redhat-9 DIR=redhat9.6 make docker-build

docker-build-yarn-loadbalancer:
	echo "Building loadbalancer image for YCloud"
	@ OS=centos7 OS_TYPE=redhat7 CLOUD_PROVIDER=YARN TAG=yarn-loadbalancer DIR=yarn-loadbalancer make docker-build

docker-build:
	$(eval DOCKER_IMAGE_NAME=cloudbreak/${TAG}:$(shell date +%Y-%m-%d-%H-%M-%S))
	$(eval DOCKER_ENVS="OS=$(OS) OS_TYPE=$(OS_TYPE) ARCHITECTURE=$(ARCHITECTURE) CLOUD_PROVIDER=$(CLOUD_PROVIDER) SALT_VERSION=$(SALT_VERSION) SALT_PATH=$(SALT_PATH) SALTBOOT_VERSION=$(SALTBOOT_VERSION) SALTBOOT_HTTPS_ENABLED=$(SALTBOOT_HTTPS_ENABLED) PYZMQ_VERSION=$(PYZMQ_VERSION) PYTHON_APT_VERSION=$(PYTHON_APT_VERSION) TRACE=1 IMAGE_TYPE=$(IMAGE_TYPE) DOCKER_IMAGE_NAME=$(DOCKER_IMAGE_NAME) DOCKER_REPOSITORY=$(DOCKER_REPOSITORY) IMAGE_UUID=$(IMAGE_UUID) TAG=$(TAG) IMAGE_NAME=$(IMAGE_NAME)" )
	$(eval DOCKER_BUILD_ARGS=$(shell echo ${DOCKER_ENVS} | xargs -n 1 echo "--build-arg " | xargs))
	docker build $(DOCKER_BUILD_ARGS) -t $(DOCKER_REPOSITORY)/$(DOCKER_IMAGE_NAME) -f docker/${DIR}/Dockerfile .
	docker run --rm -v $(PWD)/docker:/tmp/docker -w /tmp --entrypoint /bin/bash $(DOCKER_REPOSITORY)/$(DOCKER_IMAGE_NAME) -c "cp /tmp/manifest.json /tmp/docker/"
	$(eval MANIFEST_FILE="$(IMAGE_NAME)_$(METADATA_FILENAME_POSTFIX).json")
	mv "$(PWD)/docker/manifest.json" $(MANIFEST_FILE)
	make DOCKER_IMAGE_NAME=$(DOCKER_IMAGE_NAME) push-docker-image-to-hwx-registry

push-docker-image-to-hwx-registry:
	docker login --username=$(DOCKER_REPO_USERNAME) --password=$(DOCKER_REPO_PASSWORD) $(DOCKER_REPOSITORY) && docker push $(DOCKER_REPOSITORY)/${DOCKER_IMAGE_NAME}


build-in-docker:
	docker run -it \
		-v $(PWD):$(PWD) \
		-w $(PWD) \
		-e ATLAS_TOKEN=$(ATLAS_TOKEN) \
		-e MOCK=true \
		-v /var/run/docker.sock:/var/run/docker.sock \
		-v /usr/local/bin/docker:/usr/local/bin/docker \
		images:build make build-aws

cleanup-metadata-repo:
	rm -rf $(GITHUB_REPO)

push-to-metadata-repo: cleanup-metadata-repo
	GITHUB_ORG=$(GITHUB_ORG) GITHUB_REPO=$(GITHUB_REPO) CLOUD_PROVIDER=$(CLOUD_PROVIDER) IMAGE_NAME=$(IMAGE_NAME) ./scripts/push-to-metadata-repo.sh
	make cleanup-metadata-repo

upload-package-list:
ifneq ($(CLOUD_PROVIDER),YARN)
ifdef IMAGE_NAME
	$(eval UUID:=$(shell (cat $(IMAGE_NAME)_$(METADATA_FILENAME_POSTFIX).json | jq -r '.uuid // empty')))
	make UUID=${UUID} copy-manifest-to-s3-bucket
endif
endif

copy-manifest-to-s3-bucket:
ifneq ($(CLOUD_PROVIDER),YARN)
ifdef UUID
	cp -- installed-delta-packages.csv "${UUID}-manifest.csv"
	AWS_DEFAULT_REGION=eu-west-1
	aws s3 cp "${UUID}-manifest.csv" s3://cloudbreak-imagecatalog/image-manifests/ --acl public-read
endif
endif

copy-changelog-to-s3-bucket:
ifdef IMAGE_UUID_1
ifdef IMAGE_UUID_2
	AWS_DEFAULT_REGION=eu-west-1
	aws s3 cp "${IMAGE_UUID_1}-to-${IMAGE_UUID_2}-changelog.txt" s3://cloudbreak-imagecatalog/image-changelogs/ --acl public-read
endif
endif

generate-last-metadata-url-file:
ifdef IMAGE_NAME
	echo "METADATA_URL=https://raw.githubusercontent.com/$(GITHUB_ORG)/$(GITHUB_REPO)/master/$(IMAGE_NAME)_$(METADATA_FILENAME_POSTFIX).json" > last_md
	echo IMAGE_NAME=$(IMAGE_NAME) >> last_md
else
# This block remains here for backward compatibility reasons when the IMAGE_NAME is not defined as an env variable
	echo "METADATA_URL=https://raw.githubusercontent.com/$(GITHUB_ORG)/$(GITHUB_REPO)/master/$(shell (ls -1tr *_manifest.json | tail -1 | sed "s/_manifest//"))" > last_md
	echo "IMAGE_NAME=$(shell (ls -1tr *_manifest.json | tail -1 | sed "s/_.*_manifest.json//"))" >> last_md
endif

copy-oscap-results-to-s3-bucket:
ifneq ($(CLOUD_PROVIDER),YARN)
ifdef UUID
	AWS_DEFAULT_REGION=eu-west-1
	for file in "oscap_cve_report.html" "oscap_cis_l1_report.html" "oscap_stig_report.html"; do \
		if [ -f "$$file" ]; then \
			base_name=$$(basename "$$file" .html); \
			cp -- "$$file" "${UUID}_$${base_name}.html"; \
			aws s3 cp "${UUID}_$${base_name}.html" s3://cloudbreak-imagecatalog/image-scans/ --acl public-read; \
		fi \
	done
endif
endif

copy-trivy-results-to-s3-bucket:
ifneq ($(CLOUD_PROVIDER),YARN)
ifdef UUID
	AWS_DEFAULT_REGION=eu-west-1
	for file in "trivy_vuln_report.json"; do \
		if [ -f "$$file" ]; then \
			base_name=$$(basename "$$file" .json); \
			cp -- "$$file" "${UUID}_$${base_name}.json"; \
			aws s3 cp "${UUID}_$${base_name}.json" s3://cloudbreak-imagecatalog/image-scans/ --acl public-read; \
		fi \
	done
# Small summary next to the full report, so the image catalog viewer can show counts without downloading it.
# Uploaded after the report, so an existing summary always means the report exists too. Never fails the build.
	if [ -f "trivy_vuln_report.json" ]; then \
		if ./scripts/trivy-summary.sh "trivy_vuln_report.json" "${UUID}_trivy_summary.json"; then \
			aws s3 cp "${UUID}_trivy_summary.json" s3://cloudbreak-imagecatalog/image-scans/ --acl public-read --content-type application/json; \
		else \
			echo "WARNING: could not generate the Trivy summary, skipping its upload"; \
		fi \
	fi
endif
endif

generate-image-properties:
	BASE_NAME=$(BASE_NAME) \
	STACK_TYPE=$(STACK_TYPE) \
	STACK_VERSION=$(STACK_VERSION) \
	./scripts/generate-image-properties.sh

check-image-regions:
	AWS_AMI_REGIONS="$(AWS_AMI_REGIONS_ALL)" \
	AZURE_STORAGE_ACCOUNTS="$(AZURE_STORAGE_ACCOUNTS_ALL)" \
	CLOUD_PROVIDER=$(CLOUD_PROVIDER) \
	OS=$(OS) \
	IMAGE_REGIONS="$(IMAGE_REGIONS)" \
	./scripts/check-image-regions.sh
