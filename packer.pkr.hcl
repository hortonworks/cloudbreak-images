packer {
  required_plugins {
    amazon = {
      version = ">= 1.0"
      source  = "github.com/hashicorp/amazon"
    }
    azure = {
      version = ">= 1.0"
      source  = "github.com/hashicorp/azure"
    }
    googlecompute = {
      version = ">= 1.0"
      source  = "github.com/hashicorp/googlecompute"
    }
    openstack = {
      version = ">= 1.0"
      source  = "github.com/hashicorp/openstack"
    }
  }
}

variable "base_name" {
  type    = string
  default = env("BASE_NAME")
}

variable "image_type" {
  type    = string
  default = env("IMAGE_TYPE")
}

variable "mock" {
  type    = string
  default = env("MOCK")
}

variable "description" {
  type    = string
  default = env("DESCRIPTION")
}

variable "cloudera_root_ca" {
  type    = string
  default = env("CLOUDERA_ROOT_CA")
}

variable "gcp_account_file" {
  type    = string
  default = env("GCP_ACCOUNT_FILE")
}

variable "gcp_storage_bundle" {
  type    = string
  default = env("GCP_STORAGE_BUNDLE")
}

variable "gcp_source_image" {
  type    = string
  default = env("GCP_SOURCE_IMAGE")
}

variable "openstack_auth_url" {
  type    = string
  default = env("OPENSTACK_AUTH_URL")
}

variable "openstack_region" {
  type    = string
  default = env("OPENSTACK_REGION_NAME")
}

variable "openstack_username" {
  type    = string
  default = env("OPENSTACK_USERNAME")
}

variable "openstack_password" {
  type    = string
  default = env("OPENSTACK_PASSWORD")
}

variable "openstack_tenant_name" {
  type    = string
  default = env("OPENSTACK_PROJECT_NAME")
}

variable "openstack_domain_id" {
  type    = string
  default = env("OPENSTACK_PROJECT_DOMAIN_ID")
}

variable "openstack_source_image_uuid" {
  type    = string
  default = env("OPENSTACK_SOURCE_IMAGE_UUID")
}

variable "openstack_network_uuid" {
  type    = string
  default = env("OPENSTACK_NETWORK_UUID")
}

variable "openstack_instance_type" {
  type    = string
  default = env("OPENSTACK_INSTANCE_TYPE")
}

variable "client_id" {
  type    = string
  default = env("ARM_CLIENT_ID")
}

variable "client_secret" {
  type    = string
  default = env("ARM_CLIENT_SECRET")
}

variable "subscription_id" {
  type    = string
  default = env("ARM_SUBSCRIPTION_ID")
}

variable "tenant_id" {
  type    = string
  default = env("ARM_TENANT_ID")
}

variable "resource_group_name" {
  type    = string
  default = env("ARM_GROUP_NAME")
}

variable "storage_account" {
  type    = string
  default = env("ARM_STORAGE_ACCOUNT")
}

variable "virtual_network_resource_group_name" {
  type    = string
  default = env("VIRTUAL_NETWORK_RESOURCE_GROUP_NAME")
}

variable "build_resource_group_name" {
  type    = string
  default = env("BUILD_RESOURCE_GROUP_NAME")
}

variable "private_virtual_network_with_public_ip" {
  type    = string
  default = env("PRIVATE_VIRTUAL_NETWORK_WITH_PUBLIC_IP")
}

variable "arm_build_region" {
  type    = string
  default = env("ARM_BUILD_REGION")
}

variable "clustermanager_version" {
  type    = string
  default = env("CLUSTERMANAGER_VERSION")
}

variable "clustermanager_baseurl" {
  type    = string
  default = env("CLUSTERMANAGER_BASEURL")
}

variable "clustermanager_gpgkey" {
  type    = string
  default = env("CLUSTERMANAGER_GPGKEY")
}

variable "pre_warm_parcels" {
  type    = string
  default = env("PRE_WARM_PARCELS")
}

variable "pre_warm_csd" {
  type    = string
  default = env("PRE_WARM_CSD")
}

variable "pre_warm_rpms" {
  type    = string
  default = env("PRE_WARM_RPMS")
}

variable "stack_type" {
  type    = string
  default = env("STACK_TYPE")
}

variable "mpack_urls" {
  type    = string
  default = env("MPACK_URLS")
}

variable "stack_version" {
  type    = string
  default = env("STACK_VERSION")
}

variable "stack_repoid" {
  type    = string
  default = env("STACK_REPOID")
}

variable "stack_baseurl" {
  type    = string
  default = env("STACK_BASEURL")
}

variable "repository_version" {
  type    = string
  default = env("STACK_REPOSITORY_VERSION")
}

variable "hdputil_version" {
  type    = string
  default = env("HDPUTIL_VERSION")
}

variable "hdputil_repoid" {
  type    = string
  default = env("HDPUTIL_REPOID")
}

variable "hdputil_baseurl" {
  type    = string
  default = env("HDPUTIL_BASEURL")
}

variable "copy_aws_marketplace_eula" {
  type    = string
  default = env("COPY_AWS_MARKETPLACE_EULA")
}

variable "git_rev" {
  type    = string
  default = env("GIT_REV")
}

variable "git_branch" {
  type    = string
  default = env("GIT_BRANCH")
}

variable "git_tag" {
  type    = string
  default = env("GIT_TAG")
}

variable "architecture" {
  type    = string
  default = env("ARCHITECTURE")
}

variable "os" {
  type    = string
  default = env("OS")
}

variable "os_type" {
  type    = string
  default = env("OS_TYPE")
}

variable "os_user" {
  type    = string
  default = "cloudbreak"
}

variable "ssh_password" {
  type    = string
  default = "S3cr3t"
}

variable "atlas_artifact" {
  type    = string
  default = "cloudbreak"
}

variable "atlas_artifact_type" {
  type    = string
  default = env("ATLAS_ARTIFACT_TYPE")
}

variable "image_name" {
  type    = string
  default = env("IMAGE_NAME")
}

variable "image_size" {
  type    = string
  default = env("IMAGE_SIZE")
}

variable "owner_tag" {
  type    = string
  default = env("OWNER_TAG")
}

variable "cloudera_usage_type_tag" {
  type    = string
  default = env("CLOUDERA_USAGE_TYPE_TAG")
}

variable "prewarm_tag" {
  type    = string
  default = env("PREWARM_TAG")
}

variable "include_fluent" {
  type    = string
  default = env("INCLUDE_FLUENT")
}

variable "fluent_prewarm_tag" {
  type    = string
  default = env("FLUENT_PREWARM_TAG")
}

variable "include_cdp_telemetry" {
  type    = string
  default = env("INCLUDE_CDP_TELEMETRY")
}

variable "cdp_telemetry_prewarm_tag" {
  type    = string
  default = env("CDP_TELEMETRY_PREWARM_TAG")
}

variable "use_telemetry_archive" {
  type    = string
  default = env("USE_TELEMETRY_ARCHIVE")
}

variable "azure_image_vhd" {
  type    = string
  default = env("AZURE_IMAGE_VHD")
}

variable "azure_image_publisher" {
  type    = string
  default = env("AZURE_IMAGE_PUBLISHER")
}

variable "azure_image_offer" {
  type    = string
  default = env("AZURE_IMAGE_OFFER")
}

variable "azure_image_sku" {
  type    = string
  default = env("AZURE_IMAGE_SKU")
}

variable "azure_image_version" {
  type    = string
  default = env("AZURE_IMAGE_VERSION")
}

variable "azure_storage_accounts" {
  type    = string
  default = env("AZURE_STORAGE_ACCOUNTS")
}

variable "salt_install_os" {
  type    = string
  default = env("SALT_INSTALL_OS")
}

variable "salt_install_repo" {
  type    = string
  default = env("SALT_INSTALL_REPO")
}

variable "salt_version" {
  type    = string
  default = env("SALT_VERSION")
}

variable "salt_path" {
  type    = string
  default = env("SALT_PATH")
}

variable "pyzmq_version" {
  type    = string
  default = env("PYZMQ_VERSION")
}

variable "aws_instance_type" {
  type    = string
  default = env("AWS_INSTANCE_TYPE")
}

variable "azure_instance_type" {
  type    = string
  default = "Standard_D8d_v5"
}

variable "gcp_instance_type" {
  type    = string
  default = "n2-standard-16"
}

variable "gcp_disk_type" {
  type    = string
  default = "pd-ssd"
}

variable "aws_source_ami" {
  type    = string
  default = env("AWS_SOURCE_AMI")
}

variable "aws_gov_source_ami" {
  type    = string
  default = env("AWS_GOV_SOURCE_AMI")
}

variable "aws_ami_regions" {
  type    = string
  default = env("AWS_AMI_REGIONS")
}

variable "aws_instance_profile" {
  type    = string
  default = env("AWS_INSTANCE_PROFILE")
}

variable "optional_states" {
  type    = string
  default = env("OPTIONAL_STATES")
}

variable "preinstalled_java_home" {
  type    = string
  default = env("PREINSTALLED_JAVA_HOME")
}

variable "local_url_ambari" {
  type    = string
  default = env("LOCAL_URL_AMBARI")
}

variable "local_url_hdp" {
  type    = string
  default = env("LOCAL_URL_HDP")
}

variable "local_url_hdp_utils" {
  type    = string
  default = env("LOCAL_URL_HDP_UTILS")
}

variable "repository_type" {
  type    = string
  default = env("REPOSITORY_TYPE")
}

variable "sles_registration_code" {
  type    = string
  default = env("SLES_REGISTRATION_CODE")
}

variable "package_versions" {
  type    = string
  default = env("PACKAGE_VERSIONS")
}

variable "tags" {
  type    = string
  default = env("TAGS")
}

variable "python_apt_version" {
  type    = string
  default = env("PYTHON_APT_VERSION")
}

variable "salt_repo_file" {
  type    = string
  default = env("SALT_REPO_FILE")
}

variable "aws_snapshot_users" {
  type    = string
  default = env("AWS_SNAPSHOT_USER")
}

variable "aws_snapshot_groups" {
  type    = string
  default = env("AWS_SNAPSHOT_GROUPS")
}

variable "aws_ami_groups" {
  type    = string
  default = env("AWS_AMI_GROUPS")
}

variable "aws_ami_org_arns" {
  type    = string
  default = env("AWS_AMI_ORG_ARN")
}

variable "tag_customer_delivered" {
  type    = string
  default = env("TAG_CUSTOMER_DELIVERED")
}

variable "version" {
  type    = string
  default = env("VERSION")
}

variable "parcels_root" {
  type    = string
  default = env("PARCELS_ROOT")
}

variable "parcels_name" {
  type    = string
  default = env("PARCELS_NAME")
}

variable "subnet_id" {
  type    = string
  default = env("SUBNET_ID")
}

variable "vpc_id" {
  type    = string
  default = env("VPC_ID")
}

variable "base_ami_id" {
  type    = string
  default = env("BASE_AMI_ID")
}

variable "cm_build_number" {
  type    = string
  default = env("CM_BUILD_NUMBER")
}

variable "stack_build_number" {
  type    = string
  default = env("STACK_BUILD_NUMBER")
}

variable "composite_gbn" {
  type    = string
  default = env("COMPOSITE_GBN")
}

variable "parcel_list_with_versions" {
  type    = string
  default = env("PARCEL_LIST_WITH_VERSIONS")
}

variable "cdp_telemetry_version" {
  type    = string
  default = env("CDP_TELEMETRY_VERSION")
}

variable "cdp_logging_agent_version" {
  type    = string
  default = env("CDP_LOGGING_AGENT_VERSION")
}

variable "jumpgate_agent_rpm_url" {
  type    = string
  default = env("JUMPGATE_AGENT_RPM_URL")
}

variable "cem_agent_rpm_url" {
  type    = string
  default = env("CEM_AGENT_RPM_URL")
}

variable "freeipa_plugin_rpm_url" {
  type    = string
  default = env("FREEIPA_PLUGIN_RPM_URL")
}

variable "freeipa_healthagent_rpm_url" {
  type    = string
  default = env("FREEIPA_HEALTH_AGENT_RPM_URL")
}

variable "freeipa_ldapagent_rpm_url" {
  type    = string
  default = env("FREEIPA_LDAP_AGENT_RPM_URL")
}

variable "metadata_filename_postfix" {
  type    = string
  default = env("METADATA_FILENAME_POSTFIX")
}

variable "gov_https_proxy" {
  type    = string
  default = env("HTTPS_PROXY")
}

variable "gov_http_proxy" {
  type    = string
  default = env("HTTP_PROXY")
}

variable "gov_no_proxy" {
  type    = string
  default = env("NO_PROXY")
}

variable "image_uuid" {
  type    = string
  default = env("IMAGE_UUID")
}

variable "cloud_provider" {
  type    = string
  default = env("CLOUD_PROVIDER")
}

variable "ssh_public_key" {
  type    = string
  default = env("SSH_PUBLIC_KEY")
}

variable "fips_mode" {
  type    = string
  default = env("FIPS_MODE")
}

variable "stig_enabled" {
  type    = string
  default = env("STIG_ENABLED")
}

variable "default_java_major_version" {
  type    = string
  default = env("DEFAULT_JAVA_MAJOR_VERSION")
}

variable "saltboot_version" {
  type    = string
  default = env("SALTBOOT_VERSION")
}

variable "saltboot_https_enabled" {
  type    = string
  default = env("SALTBOOT_HTTPS_ENABLED")
}

variable "oscap_scan_enabled" {
  type    = string
  default = env("OSCAP_SCAN_ENABLED")
}

variable "trivy_scan_enabled" {
  type    = string
  default = env("TRIVY_SCAN_ENABLED")
}

locals {
  image_size_number                      = try(parseint(var.image_size), 0)
  private_virtual_network_with_public_ip = var.private_virtual_network_with_public_ip == "true"
  aws_snapshot_users                     = compact(split(",", var.aws_snapshot_users))
  aws_snapshot_groups                    = compact(split(",", var.aws_snapshot_groups))
  aws_ami_groups                         = compact(split(",", var.aws_ami_groups))
  aws_ami_org_arns                       = compact(split(",", var.aws_ami_org_arns))
  gcp_clean_tag_customer_delivered       = regex_replace(lower(var.tag_customer_delivered), "[^a-z0-9]", "-")
  gcp_clean_owner_tag                    = regex_replace(lower(var.owner_tag), "[^a-z0-9]", "-")
  gcp_clean_cloudera_usage_type_tag      = regex_replace(lower(var.cloudera_usage_type_tag), "[^a-z0-9]", "-")
  timestamp                              = regex_replace(timestamp(), "[- TZ:]", "")
  created_time                           = legacy_isotime("2006-01-02 15:04:05 -0700")
}

source "openstack" "openstack-redhat9" {
  region                  = var.openstack_region
  username                = var.openstack_username
  password                = var.openstack_password
  identity_endpoint       = var.openstack_auth_url
  tenant_name             = var.openstack_tenant_name
  domain_id               = var.openstack_domain_id
  ssh_username            = "cloud-user"
  ssh_pty                 = true
  image_name              = var.image_name
  source_image            = var.openstack_source_image_uuid
  flavor                  = var.openstack_instance_type
  endpoint_type           = "public"
  use_blockstorage_volume = true
  volume_size             = local.image_size_number
  image_disk_format       = "qcow2"
  networks                = [var.openstack_network_uuid]
}

source "amazon-ebs" "aws-centos7" {
  region                 = "us-west-1"
  ssh_pty                = true
  source_ami             = var.aws_source_ami
  instance_type          = var.aws_instance_type
  ssh_username           = "centos"
  ena_support            = true
  skip_region_validation = true
  ami_name               = var.image_name
  subnet_id              = var.subnet_id
  vpc_id                 = var.vpc_id
  tags = {
    "builder"               = "packer"
    "version"               = var.version
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
    "Customer Delivered"    = var.tag_customer_delivered
    "Name"                  = var.image_name
  }
  run_tags = {
    "owner"               = var.owner_tag
    "cloudera-usage-type" = var.cloudera_usage_type_tag
    "Name"                = "Packer Builder"
  }
  ami_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_type           = "gp2"
    delete_on_termination = true
    volume_size           = local.image_size_number
  }
  launch_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_type           = "gp2"
    delete_on_termination = true
    volume_size           = local.image_size_number
  }
}

source "amazon-ebs" "aws-redhat8" {
  region                 = "us-west-1"
  ssh_pty                = true
  source_ami             = var.aws_source_ami
  instance_type          = var.aws_instance_type
  ssh_username           = "ec2-user"
  ena_support            = true
  skip_region_validation = true
  ami_name               = var.image_name
  subnet_id              = var.subnet_id
  vpc_id                 = var.vpc_id
  snapshot_users         = local.aws_snapshot_users
  snapshot_groups        = local.aws_snapshot_groups
  ami_groups             = local.aws_ami_groups
  tags = {
    "builder"               = "packer"
    "version"               = var.version
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
    "Customer Delivered"    = var.tag_customer_delivered
    "Name"                  = var.image_name
  }
  run_tags = {
    "owner"               = var.owner_tag
    "cloudera-usage-type" = var.cloudera_usage_type_tag
    "Name"                = "Packer Builder"
  }
  ami_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_type           = "gp2"
    delete_on_termination = true
    volume_size           = local.image_size_number
  }
  ami_block_device_mappings {
    device_name           = "/dev/sda2"
    volume_type           = "gp2"
    delete_on_termination = true
    volume_size           = 50
    no_device             = true
  }
  launch_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_type           = "gp2"
    delete_on_termination = true
    volume_size           = local.image_size_number
  }
  launch_block_device_mappings {
    device_name           = "/dev/sda2"
    volume_type           = "gp2"
    delete_on_termination = true
    volume_size           = 50
  }
}

source "amazon-ebs" "aws-redhat9" {
  region                 = "us-west-1"
  ssh_pty                = true
  source_ami             = var.aws_source_ami
  instance_type          = var.aws_instance_type
  ssh_username           = "ec2-user"
  ena_support            = true
  skip_region_validation = true
  ami_name               = var.image_name
  subnet_id              = var.subnet_id
  vpc_id                 = var.vpc_id
  snapshot_users         = local.aws_snapshot_users
  snapshot_groups        = local.aws_snapshot_groups
  ami_groups             = local.aws_ami_groups
  tags = {
    "builder"               = "packer"
    "version"               = var.version
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
    "Customer Delivered"    = var.tag_customer_delivered
    "Name"                  = var.image_name
  }
  run_tags = {
    "owner"               = var.owner_tag
    "cloudera-usage-type" = var.cloudera_usage_type_tag
    "Name"                = "Packer Builder"
  }
  ami_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_type           = "gp2"
    delete_on_termination = true
    volume_size           = local.image_size_number
  }
  ami_block_device_mappings {
    device_name           = "/dev/sda2"
    volume_type           = "gp2"
    delete_on_termination = true
    volume_size           = 50
    no_device             = true
  }
  launch_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_type           = "gp2"
    delete_on_termination = true
    volume_size           = local.image_size_number
  }
  launch_block_device_mappings {
    device_name           = "/dev/sda2"
    volume_type           = "gp2"
    delete_on_termination = true
    volume_size           = 50
  }
}

source "amazon-ebs" "aws-gov-redhat8" {
  region                 = "us-gov-west-1"
  ssh_pty                = true
  source_ami             = var.aws_gov_source_ami
  instance_type          = var.aws_instance_type
  ssh_username           = "ec2-user"
  ena_support            = true
  skip_region_validation = true
  ami_name               = var.image_name
  subnet_id              = var.subnet_id
  vpc_id                 = var.vpc_id
  snapshot_users         = local.aws_snapshot_users
  snapshot_groups        = local.aws_snapshot_groups
  ami_groups             = local.aws_ami_groups
  ami_org_arns           = local.aws_ami_org_arns
  tags = {
    "builder"               = "packer"
    "version"               = var.version
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
    "Customer Delivered"    = var.tag_customer_delivered
    "Name"                  = var.image_name
  }
  run_tags = {
    "owner"               = var.owner_tag
    "cloudera-usage-type" = var.cloudera_usage_type_tag
    "Name"                = "Packer Builder"
  }
  ami_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_type           = "gp2"
    delete_on_termination = true
    volume_size           = local.image_size_number
  }
  launch_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_type           = "gp2"
    delete_on_termination = true
    volume_size           = local.image_size_number
  }
}

source "amazon-ebs" "aws-gov-redhat9" {
  region                 = "us-gov-west-1"
  ssh_pty                = true
  source_ami             = var.aws_gov_source_ami
  instance_type          = var.aws_instance_type
  ssh_username           = "ec2-user"
  ena_support            = true
  skip_region_validation = true
  ami_name               = var.image_name
  subnet_id              = var.subnet_id
  vpc_id                 = var.vpc_id
  snapshot_users         = local.aws_snapshot_users
  snapshot_groups        = local.aws_snapshot_groups
  ami_groups             = local.aws_ami_groups
  ami_org_arns           = local.aws_ami_org_arns
  tags = {
    "builder"               = "packer"
    "version"               = var.version
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
    "Customer Delivered"    = var.tag_customer_delivered
    "Name"                  = var.image_name
  }
  run_tags = {
    "owner"               = var.owner_tag
    "cloudera-usage-type" = var.cloudera_usage_type_tag
    "Name"                = "Packer Builder"
  }
  ami_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_type           = "gp2"
    delete_on_termination = true
    volume_size           = local.image_size_number
  }
  launch_block_device_mappings {
    device_name           = "/dev/sda1"
    volume_type           = "gp2"
    delete_on_termination = true
    volume_size           = local.image_size_number
  }
}

source "azure-arm" "arm-centos7" {
  communicator                           = "ssh"
  client_id                              = var.client_id
  client_secret                          = var.client_secret
  subscription_id                        = var.subscription_id
  tenant_id                              = var.tenant_id
  resource_group_name                    = var.resource_group_name
  storage_account                        = var.storage_account
  build_resource_group_name              = var.build_resource_group_name
  capture_container_name                 = "packer"
  capture_name_prefix                    = var.image_name
  image_url                              = var.azure_image_vhd
  image_publisher                        = var.azure_image_publisher
  image_offer                            = var.azure_image_offer
  image_sku                              = var.azure_image_sku
  image_version                          = var.azure_image_version
  ssh_pty                                = true
  os_type                                = "Linux"
  ssh_username                           = "centos"
  ssh_password                           = var.ssh_password
  location                               = var.arm_build_region
  vm_size                                = var.azure_instance_type
  os_disk_size_gb                        = local.image_size_number
  virtual_network_resource_group_name    = var.virtual_network_resource_group_name
  virtual_network_name                   = var.vpc_id
  virtual_network_subnet_name            = var.subnet_id
  private_virtual_network_with_public_ip = local.private_virtual_network_with_public_ip
  azure_tags = {
    "builder"               = "packer"
    "version"               = var.version
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
    "Customer Delivered"    = var.tag_customer_delivered
  }
}

source "azure-arm" "arm-redhat7" {
  communicator                           = "ssh"
  client_id                              = var.client_id
  client_secret                          = var.client_secret
  subscription_id                        = var.subscription_id
  tenant_id                              = var.tenant_id
  resource_group_name                    = var.resource_group_name
  storage_account                        = var.storage_account
  build_resource_group_name              = var.build_resource_group_name
  capture_container_name                 = "packer"
  capture_name_prefix                    = var.image_name
  image_url                              = var.azure_image_vhd
  image_publisher                        = var.azure_image_publisher
  image_offer                            = var.azure_image_offer
  image_sku                              = var.azure_image_sku
  image_version                          = var.azure_image_version
  ssh_pty                                = true
  os_type                                = "Linux"
  ssh_username                           = "centos"
  ssh_password                           = var.ssh_password
  location                               = var.arm_build_region
  vm_size                                = var.azure_instance_type
  os_disk_size_gb                        = local.image_size_number
  virtual_network_resource_group_name    = var.virtual_network_resource_group_name
  virtual_network_name                   = var.vpc_id
  virtual_network_subnet_name            = var.subnet_id
  private_virtual_network_with_public_ip = local.private_virtual_network_with_public_ip
  azure_tags = {
    "builder"               = "packer"
    "version"               = var.version
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
    "Customer Delivered"    = var.tag_customer_delivered
  }
}

source "azure-arm" "arm-redhat8" {
  communicator                           = "ssh"
  client_id                              = var.client_id
  client_secret                          = var.client_secret
  subscription_id                        = var.subscription_id
  tenant_id                              = var.tenant_id
  build_resource_group_name              = var.build_resource_group_name
  managed_image_name                     = var.image_name
  managed_image_resource_group_name      = var.resource_group_name
  image_url                              = var.azure_image_vhd
  image_publisher                        = var.azure_image_publisher
  image_offer                            = var.azure_image_offer
  image_sku                              = var.azure_image_sku
  image_version                          = var.azure_image_version
  ssh_pty                                = true
  os_type                                = "Linux"
  ssh_username                           = "centos"
  ssh_password                           = var.ssh_password
  location                               = var.arm_build_region
  vm_size                                = var.azure_instance_type
  os_disk_size_gb                        = local.image_size_number
  virtual_network_resource_group_name    = var.virtual_network_resource_group_name
  virtual_network_name                   = var.vpc_id
  virtual_network_subnet_name            = var.subnet_id
  private_virtual_network_with_public_ip = local.private_virtual_network_with_public_ip
  azure_tags = {
    "builder"               = "packer"
    "version"               = var.version
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
    "Customer Delivered"    = var.tag_customer_delivered
  }
  plan_info {
    plan_name      = var.azure_image_sku
    plan_product   = var.azure_image_offer
    plan_publisher = "redhat"
  }
}

source "azure-arm" "arm-redhat9" {
  communicator                           = "ssh"
  client_id                              = var.client_id
  client_secret                          = var.client_secret
  subscription_id                        = var.subscription_id
  tenant_id                              = var.tenant_id
  build_resource_group_name              = var.build_resource_group_name
  managed_image_name                     = var.image_name
  managed_image_resource_group_name      = var.resource_group_name
  image_url                              = var.azure_image_vhd
  image_publisher                        = var.azure_image_publisher
  image_offer                            = var.azure_image_offer
  image_sku                              = var.azure_image_sku
  image_version                          = var.azure_image_version
  ssh_pty                                = true
  os_type                                = "Linux"
  ssh_username                           = "centos"
  ssh_password                           = var.ssh_password
  location                               = var.arm_build_region
  vm_size                                = var.azure_instance_type
  os_disk_size_gb                        = local.image_size_number
  virtual_network_resource_group_name    = var.virtual_network_resource_group_name
  virtual_network_name                   = var.vpc_id
  virtual_network_subnet_name            = var.subnet_id
  private_virtual_network_with_public_ip = local.private_virtual_network_with_public_ip
  azure_tags = {
    "builder"               = "packer"
    "version"               = var.version
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
    "Customer Delivered"    = var.tag_customer_delivered
  }
  plan_info {
    plan_name      = var.azure_image_sku
    plan_product   = var.azure_image_offer
    plan_publisher = "redhat"
  }
}

source "googlecompute" "gc-centos7" {
  disable_default_service_account = true
  account_file                    = var.gcp_account_file
  source_image                    = var.gcp_source_image
  zone                            = "us-west2-a"
  project_id                      = "gcp-cdp-cb-images"
  network_project_id              = "gcp-eng-network-enterprise"
  ssh_username                    = "centos"
  ssh_pty                         = true
  machine_type                    = var.gcp_instance_type
  preemptible                     = false
  omit_external_ip                = true
  use_internal_ip                 = true
  network                         = var.vpc_id
  subnetwork                      = var.subnet_id
  image_name                      = var.image_name
  disk_size                       = local.image_size_number
  state_timeout                   = "15m"
  tags = [
    "customer-delivered--${local.gcp_clean_tag_customer_delivered}",
    "gcp-dev-cloudbreak-ingress-internet-deny",
    "gcp-dev-cloudbreak-egress-internet-allow",
    "gcp-dev-cloudbreak-ingress-rfc1918-allow"
  ]
  image_labels = {
    "builder"               = "packer"
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = local.gcp_clean_owner_tag
    "cloudera-usage-type"   = local.gcp_clean_cloudera_usage_type_tag
  }
  labels = {
    "owner"               = local.gcp_clean_owner_tag
    "cloudera-usage-type" = local.gcp_clean_cloudera_usage_type_tag
  }
  metadata = {
    "block-project-ssh-keys" = "true"
  }
}

source "googlecompute" "gc-redhat8" {
  disable_default_service_account = true
  account_file                    = var.gcp_account_file
  source_image                    = var.gcp_source_image
  source_image_project_id         = ["rhel-byos-cloud"]
  zone                            = "us-west2-a"
  project_id                      = "gcp-cdp-cb-images"
  network_project_id              = "gcp-eng-network-enterprise"
  ssh_username                    = "centos"
  ssh_pty                         = true
  machine_type                    = var.gcp_instance_type
  preemptible                     = false
  omit_external_ip                = true
  use_internal_ip                 = true
  network                         = var.vpc_id
  subnetwork                      = var.subnet_id
  image_name                      = var.image_name
  disk_size                       = local.image_size_number
  disk_type                       = var.gcp_disk_type
  state_timeout                   = "15m"
  disk_attachment {
    device_name = "tmp"
    volume_size = 50
    volume_type = var.gcp_disk_type
  }
  tags = [
    "customer-delivered--${local.gcp_clean_tag_customer_delivered}",
    "gcp-dev-cloudbreak-ingress-internet-deny",
    "gcp-dev-cloudbreak-egress-internet-allow",
    "gcp-dev-cloudbreak-ingress-rfc1918-allow"
  ]
  image_labels = {
    "builder"               = "packer"
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = local.gcp_clean_owner_tag
    "cloudera-usage-type"   = local.gcp_clean_cloudera_usage_type_tag
  }
  labels = {
    "owner"               = local.gcp_clean_owner_tag
    "cloudera-usage-type" = local.gcp_clean_cloudera_usage_type_tag
  }
  metadata = {
    "block-project-ssh-keys" = "true"
  }
}

source "googlecompute" "gc-redhat9" {
  disable_default_service_account = true
  account_file                    = var.gcp_account_file
  source_image                    = var.gcp_source_image
  source_image_project_id         = ["rhel-byos-cloud"]
  zone                            = "us-west2-a"
  project_id                      = "gcp-cdp-cb-images"
  network_project_id              = "gcp-eng-network-enterprise"
  ssh_username                    = "centos"
  ssh_pty                         = true
  machine_type                    = var.gcp_instance_type
  preemptible                     = false
  omit_external_ip                = true
  use_internal_ip                 = true
  network                         = var.vpc_id
  subnetwork                      = var.subnet_id
  image_name                      = var.image_name
  disk_size                       = local.image_size_number
  disk_type                       = var.gcp_disk_type
  state_timeout                   = "15m"
  disk_attachment {
    device_name = "tmp"
    volume_size = 50
    volume_type = var.gcp_disk_type
  }
  tags = [
    "customer-delivered--${local.gcp_clean_tag_customer_delivered}",
    "gcp-dev-cloudbreak-ingress-internet-deny",
    "gcp-dev-cloudbreak-egress-internet-allow",
    "gcp-dev-cloudbreak-ingress-rfc1918-allow"
  ]
  image_labels = {
    "builder"               = "packer"
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = local.gcp_clean_owner_tag
    "cloudera-usage-type"   = local.gcp_clean_cloudera_usage_type_tag
  }
  labels = {
    "owner"               = local.gcp_clean_owner_tag
    "cloudera-usage-type" = local.gcp_clean_cloudera_usage_type_tag
  }
  metadata = {
    "block-project-ssh-keys" = "true"
  }
}

build {
  sources = [
    "source.openstack.openstack-redhat9",
    "source.amazon-ebs.aws-centos7",
    "source.amazon-ebs.aws-redhat8",
    "source.amazon-ebs.aws-redhat9",
    "source.amazon-ebs.aws-gov-redhat8",
    "source.amazon-ebs.aws-gov-redhat9",
    "source.azure-arm.arm-centos7",
    "source.azure-arm.arm-redhat7",
    "source.azure-arm.arm-redhat8",
    "source.azure-arm.arm-redhat9",
    "source.googlecompute.gc-centos7",
    "source.googlecompute.gc-redhat8",
    "source.googlecompute.gc-redhat9",
  ]

  provisioner "shell" {
    inline = [
      "sudo mkdir -p /opt/packer/provision-scripts",
      "sudo chmod -R a+w /opt/packer"
    ]
  }

  provisioner "shell" {
    scripts = ["scripts/install-cloudera-root-ca.sh"]
    environment_vars = [
      "CLOUDERA_ROOT_CA=${var.cloudera_root_ca}"
    ]
    execute_command = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }}"
    remote_folder   = "/opt/packer/provision-scripts"
  }

  provisioner "shell" {
    scripts = ["scripts/create-debug-user.sh"]
    environment_vars = [
      "SSH_PUBLIC_KEY=${var.ssh_public_key}"
    ]
    execute_command = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }}"
    remote_folder   = "/opt/packer/provision-scripts"
  }

  provisioner "shell" {
    scripts = ["scripts/repo-setup.sh"]
    environment_vars = [
      "OS_TYPE=${var.os_type}",
      "OS=${var.os}",
      "ARCHITECTURE=${var.architecture}",
      "CLOUD_PROVIDER=${var.cloud_provider}",
      "STIG_ENABLED=${var.stig_enabled}"
    ]
    execute_command = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }}"
    remote_folder   = "/opt/packer/provision-scripts"
  }

  provisioner "shell" {
    scripts = [
      "scripts/fips_mode_setup.sh"
    ]
    execute_command   = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }}"
    expect_disconnect = true
    environment_vars = [
      "FIPS_MODE=${var.fips_mode}"
    ]
    remote_folder = "/opt/packer/provision-scripts"
  }

  provisioner "shell" {
    scripts = [
      "scripts/storage_setup.sh",
      "scripts/storage_final.sh"
    ]
    execute_command   = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }}"
    expect_disconnect = true
    environment_vars = [
      "OS=${var.os}",
      "ARCHITECTURE=${var.architecture}",
      "CLOUD_PROVIDER=${var.cloud_provider}"
    ]
    remote_folder = "/opt/packer/provision-scripts"
  }

  provisioner "file" {
    source      = "saltstack"
    destination = "/tmp/saltstack"
  }

  provisioner "file" {
    source      = "repos"
    destination = "/tmp/repos"
  }

  provisioner "file" {
    source      = "scripts/salt_3001.8_requirements.txt"
    destination = "/tmp/salt_3001.8_requirements.txt"
  }

  provisioner "file" {
    source      = "scripts/salt_3006.10_requirements.txt"
    destination = "/tmp/salt_3006.10_requirements.txt"
  }

  provisioner "file" {
    source      = "scripts/rhel8_salt_fix.patch"
    destination = "/tmp/rhel8_salt_fix.patch"
  }

  provisioner "shell" {
    scripts = ["scripts/generate-delta-package-list.sh"]
    environment_vars = [
      "OS_TYPE=${var.os_type}",
      "OS=${var.os}",
      "ARCHITECTURE=${var.architecture}",
      "SALT_INSTALL_OS=${var.salt_install_os}",
      "INSTALLATION_STATE=base"
    ]
    execute_command = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }}"
    remote_folder   = "/opt/packer/provision-scripts"
  }

  provisioner "shell" {
    scripts = ["scripts/salt-install.sh"]
    environment_vars = [
      "IMAGE_BASE_NAME=${var.base_name}",
      "IMAGE_TYPE=${var.image_type}",
      "SALT_INSTALL_OS=${var.salt_install_os}",
      "SALT_INSTALL_REPO=${var.salt_install_repo}",
      "SALT_VERSION=${var.salt_version}",
      "STACK_VERSION=${var.stack_version}",
      "PYZMQ_VERSION=${var.pyzmq_version}",
      "SLES_REGISTRATION_CODE=${var.sles_registration_code}",
      "OS_TYPE=${var.os_type}",
      "OS=${var.os}",
      "ARCHITECTURE=${var.architecture}",
      "PYTHON_APT_VERSION=${var.python_apt_version}",
      "SALT_PATH=${var.salt_path}",
      "SALT_REPO_FILE=${var.salt_repo_file}",
      "CLOUD_PROVIDER=${var.cloud_provider}",
      "STIG_ENABLED=${var.stig_enabled}",
      "OSCAP_SCAN_ENABLED=${var.oscap_scan_enabled}",
      "TRIVY_SCAN_ENABLED=${var.trivy_scan_enabled}",
      "DEFAULT_JAVA_MAJOR_VERSION=${var.default_java_major_version}"
    ]
    execute_command = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }}"
    remote_folder   = "/opt/packer/provision-scripts"
  }

  provisioner "shell" {
    scripts = [
      "scripts/salt-setup.sh"
    ]
    expect_disconnect = true
    execute_command   = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }} "
    environment_vars = [
      "IMAGE_BASE_NAME=${var.base_name}",
      "OS_USER=${var.os_user}",
      "CLUSTERMANAGER_VERSION=${var.clustermanager_version}",
      "CLUSTERMANAGER_BASEURL=${var.clustermanager_baseurl}",
      "CLUSTERMANAGER_GPGKEY=${var.clustermanager_gpgkey}",
      "STACK_TYPE=${var.stack_type}",
      "MPACK_URLS=${var.mpack_urls}",
      "STACK_VERSION=${var.stack_version}",
      "STACK_REPOID=${var.stack_repoid}",
      "STACK_BASEURL=${var.stack_baseurl}",
      "HDPUTIL_VERSION=${var.hdputil_version}",
      "HDPUTIL_REPOID=${var.hdputil_repoid}",
      "HDPUTIL_BASEURL=${var.hdputil_baseurl}",
      "PREWARM_TAG=${var.prewarm_tag}",
      "INCLUDE_FLUENT=${var.include_fluent}",
      "FLUENT_PREWARM_TAG=${var.fluent_prewarm_tag}",
      "INCLUDE_CDP_TELEMETRY=${var.include_cdp_telemetry}",
      "CDP_TELEMETRY_PREWARM_TAG=${var.cdp_telemetry_prewarm_tag}",
      "CDP_TELEMETRY_VERSION=${var.cdp_telemetry_version}",
      "CDP_LOGGING_AGENT_VERSION=${var.cdp_logging_agent_version}",
      "USE_TELEMETRY_ARCHIVE=${var.use_telemetry_archive}",
      "OS=${var.os}",
      "OS_TYPE=${var.os_type}",
      "ARCHITECTURE=${var.architecture}",
      "GIT_REV=${var.git_rev}",
      "STACK_REPOSITORY_VERSION=${var.repository_version}",
      "COPY_AWS_MARKETPLACE_EULA=${var.copy_aws_marketplace_eula}",
      "OPTIONAL_STATES=${var.optional_states}",
      "PREINSTALLED_JAVA_HOME=${var.preinstalled_java_home}",
      "LOCAL_URL_AMBARI=${var.local_url_ambari}",
      "LOCAL_URL_HDP=${var.local_url_hdp}",
      "LOCAL_URL_HDP_UTILS=${var.local_url_hdp_utils}",
      "REPOSITORY_TYPE=${var.repository_type}",
      "SLES_REGISTRATION_CODE=${var.sles_registration_code}",
      "PACKAGE_VERSIONS=${var.package_versions}",
      "SALT_VERSION=${var.salt_version}",
      "SALT_PATH=${var.salt_path}",
      "PARCELS_ROOT=${var.parcels_root}",
      "PARCELS_NAME=${var.parcels_name}",
      "PRE_WARM_PARCELS=${var.pre_warm_parcels}",
      "PRE_WARM_CSD=${var.pre_warm_csd}",
      "PRE_WARM_RPMS=${var.pre_warm_rpms}",
      "JUMPGATE_AGENT_RPM_URL=${var.jumpgate_agent_rpm_url}",
      "CEM_AGENT_RPM_URL=${var.cem_agent_rpm_url}",
      "FREEIPA_PLUGIN_RPM_URL=${var.freeipa_plugin_rpm_url}",
      "FREEIPA_HEALTH_AGENT_RPM_URL=${var.freeipa_healthagent_rpm_url}",
      "FREEIPA_LDAP_AGENT_RPM_URL=${var.freeipa_ldapagent_rpm_url}",
      "HTTPS_PROXY=${var.gov_https_proxy}",
      "HTTP_PROXY=${var.gov_http_proxy}",
      "http_proxy=${var.gov_http_proxy}",
      "https_proxy=${var.gov_https_proxy}",
      "no_proxy=${var.gov_no_proxy}",
      "NO_PROXY=${var.gov_no_proxy}",
      "CLOUD_PROVIDER=${var.cloud_provider}",
      "IMAGE_TYPE=${var.image_type}",
      "STIG_ENABLED=${var.stig_enabled}",
      "OSCAP_SCAN_ENABLED=${var.oscap_scan_enabled}",
      "TRIVY_SCAN_ENABLED=${var.trivy_scan_enabled}",
      "DEFAULT_JAVA_MAJOR_VERSION=${var.default_java_major_version}",
      "SALTBOOT_VERSION=${var.saltboot_version}",
      "SALTBOOT_HTTPS_ENABLED=${var.saltboot_https_enabled}"
    ]
    remote_folder = "/opt/packer/provision-scripts"
  }

  provisioner "shell" {
    scripts = [
      "scripts/reboot.sh"
    ]
    expect_disconnect = true
    execute_command   = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }} "
    remote_folder     = "/opt/packer/provision-scripts"
  }

  provisioner "shell" {
    pause_before = "180s"
    inline       = ["echo 'Reconnected after reboot'"]
  }

  provisioner "shell" {
    scripts = [
      "scripts/salt-final.sh"
    ]
    expect_disconnect = true
    execute_command   = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }} "
    environment_vars = [
      "IMAGE_BASE_NAME=${var.base_name}",
      "OS_USER=${var.os_user}",
      "STACK_VERSION=${var.stack_version}",
      "OS=${var.os}",
      "OS_TYPE=${var.os_type}",
      "ARCHITECTURE=${var.architecture}",
      "GIT_REV=${var.git_rev}",
      "OPTIONAL_STATES=${var.optional_states}",
      "PACKAGE_VERSIONS=${var.package_versions}",
      "SALT_PATH=${var.salt_path}",
      "JUMPGATE_AGENT_RPM_URL=${var.jumpgate_agent_rpm_url}",
      "CEM_AGENT_RPM_URL=${var.cem_agent_rpm_url}",
      "FREEIPA_PLUGIN_RPM_URL=${var.freeipa_plugin_rpm_url}",
      "FREEIPA_HEALTH_AGENT_RPM_URL=${var.freeipa_healthagent_rpm_url}",
      "FREEIPA_LDAP_AGENT_RPM_URL=${var.freeipa_ldapagent_rpm_url}",
      "HTTPS_PROXY=${var.gov_https_proxy}",
      "HTTP_PROXY=${var.gov_http_proxy}",
      "http_proxy=${var.gov_http_proxy}",
      "https_proxy=${var.gov_https_proxy}",
      "no_proxy=${var.gov_no_proxy}",
      "NO_PROXY=${var.gov_no_proxy}",
      "CLOUD_PROVIDER=${var.cloud_provider}",
      "IMAGE_TYPE=${var.image_type}",
      "STIG_ENABLED=${var.stig_enabled}",
      "OSCAP_SCAN_ENABLED=${var.oscap_scan_enabled}",
      "TRIVY_SCAN_ENABLED=${var.trivy_scan_enabled}",
      "DEFAULT_JAVA_MAJOR_VERSION=${var.default_java_major_version}"
    ]
    remote_folder = "/opt/packer/provision-scripts"
  }

  provisioner "file" {
    source      = "/tmp/selinux-logs/install-cdp-policies-allout.log"
    destination = "selinux-install-cdp-policies-allout.log"
    direction   = "download"
  }

  provisioner "shell" {
    scripts = ["scripts/generate-delta-package-list.sh"]
    environment_vars = [
      "OS_TYPE=${var.os_type}",
      "OS=${var.os}",
      "ARCHITECTURE=${var.architecture}",
      "SALT_INSTALL_OS=${var.salt_install_os}",
      "INSTALLATION_STATE=complete",
      "SALT_PATH=${var.salt_path}",
      "PARCELS_NAME=${var.parcels_name}",
      "STACK_BASEURL=${var.stack_baseurl}",
      "PRE_WARM_PARCELS=${var.pre_warm_parcels}",
      "PRE_WARM_CSD=${var.pre_warm_csd}"
    ]
    execute_command = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }}"
    remote_folder   = "/opt/packer/provision-scripts"
  }

  provisioner "file" {
    source      = "/tmp/package-versions.json"
    destination = "package-versions.json"
    direction   = "download"
  }

  provisioner "file" {
    source      = "/tmp/package-versions.log"
    destination = "package-versions.log"
    direction   = "download"
  }

  provisioner "shell" {
    scripts = ["scripts/generate-tags.sh"]
    environment_vars = [
      "TAGS=${var.tags}",
      "OS=${var.os}",
      "ARCHITECTURE=${var.architecture}",
      "CLOUD_PROVIDER=${var.cloud_provider}"
    ]
    execute_command = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }}"
    remote_folder   = "/opt/packer/provision-scripts"
  }

  provisioner "file" {
    source      = "/tmp/tags.json"
    destination = "tags.json"
    direction   = "download"
  }

  provisioner "file" {
    source      = "/tmp/installed-delta-packages.csv"
    destination = "installed-delta-packages.csv"
    direction   = "download"
  }

  provisioner "file" {
    source      = "/tmp/installed-full-packages.csv"
    destination = "installed-full-packages.csv"
    direction   = "download"
  }

  provisioner "shell" {
    inline = [
      "sudo rm /tmp/installed-delta-packages.csv",
      "sudo rm /tmp/installed-full-packages.csv"
    ]
    remote_folder = "/opt/packer/provision-scripts"
  }

  provisioner "shell" {
    scripts         = ["scripts/remove-debug-user.sh"]
    execute_command = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }}"
    remote_folder   = "/opt/packer/provision-scripts"
  }

  provisioner "shell" {
    scripts = ["scripts/repo_cleanup.sh"]
    environment_vars = [
      "OS=${var.os}",
      "ARCHITECTURE=${var.architecture}",
      "CLOUD_PROVIDER=${var.cloud_provider}",
      "IMAGE_TYPE=${var.image_type}"
    ]
    execute_command = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }}"
    remote_folder   = "/opt/packer/provision-scripts"
  }

  provisioner "file" {
    source      = "/tmp/oscap/oscap_*"
    destination = "./"
    direction   = "download"
    only = [
      "aws-redhat8",
      "gc-redhat8",
      "arm-redhat8",
      "aws-redhat9",
      "gc-redhat9",
      "arm-redhat9"
    ]
  }

  provisioner "file" {
    source      = "/tmp/trivy/trivy_*"
    destination = "./"
    direction   = "download"
    only = [
      "aws-redhat8",
      "gc-redhat8",
      "arm-redhat8",
      "aws-redhat9",
      "gc-redhat9",
      "arm-redhat9"
    ]
  }

  provisioner "shell" {
    inline = [
      "sudo mkdir -p /opt/packer/validation-scripts",
      "sudo chmod -R 777 /opt/packer/validation-scripts"
    ]
    remote_folder = "/opt/packer"
  }

  provisioner "file" {
    source      = "scripts/validation/saltstack"
    destination = "/tmp/saltstack-validator"
  }

  provisioner "shell" {
    scripts = ["scripts/validation/validator.sh"]
    environment_vars = [
      "OS=${var.os}",
      "ARCHITECTURE=${var.architecture}",
      "SALT_PATH=${var.salt_path}",
      "CLOUD_PROVIDER=${var.cloud_provider}",
      "IMAGE_TYPE=${var.image_type}",
      "STACK_VERSION=${var.stack_version}"
    ]
    execute_command = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }}"
    remote_folder   = "/opt/packer/validation-scripts"
  }

  provisioner "shell" {
    inline = [
      "sudo rm -rf /opt/packer"
    ]
    remote_folder = "/opt/packer"
  }

  post-processor "manifest" {
    output = "${var.image_name}_${var.metadata_filename_postfix}_manifest.json"
  }

  post-processor "shell-local" {
    scripts = ["scripts/pp_json.sh"]
    environment_vars = [
      "image_type=${var.image_type}",
      "created_at=${local.timestamp}",
      "prometheus=true",
      "created=${local.created_time}",
      "git_rev=${var.git_rev}",
      "git_branch=${var.git_branch}",
      "git_tag=${var.git_tag}",
      "artifact_type=${var.atlas_artifact_type}",
      "architecture=${var.architecture}",
      "os=${var.os}",
      "os_user=${var.os_user}",
      "os_type=${var.os_type}",
      "orchestrator=salt",
      "image_name=${var.image_name}",
      "description=${var.description}",
      "clustermanager_version=${var.clustermanager_version}",
      "clustermanager_os_type=${var.os_type}",
      "clustermanager_baseurl=${var.clustermanager_baseurl}",
      "clustermanager_gpgkey=${var.clustermanager_gpgkey}",
      "stack_type=${var.stack_type}",
      "stack_os_type=${var.os_type}",
      "stack_version=${var.stack_version}",
      "stack_baseurl=${var.stack_baseurl}",
      "stack_repoid=${var.stack_repoid}",
      "stack_repository_version=${var.repository_version}",
      "hdputil_version=${var.hdputil_version}",
      "hdputil_os_type=${var.os_type}",
      "hdputil_baseurl=${var.hdputil_baseurl}",
      "hdputil_repoid=${var.hdputil_repoid}",
      "mpack_urls=${var.mpack_urls}",
      "aws_ami_regions=${var.aws_ami_regions}",
      "azure_storage_accounts=${var.azure_storage_accounts}",
      "gcp_storage_bundle=${var.gcp_storage_bundle}",
      "local_url_ambari=${var.local_url_ambari}",
      "local_url_hdp=${var.local_url_hdp}",
      "local_url_hdp_utils=${var.local_url_hdp_utils}",
      "repository_type=${var.repository_type}",
      "pre_warm_parcels=${var.pre_warm_parcels}",
      "pre_warm_csd=${var.pre_warm_csd}",
      "cm_build_number=${var.cm_build_number}",
      "stack_build_number=${var.stack_build_number}",
      "composite_gbn=${var.composite_gbn}",
      "parcel_list_with_versions=${var.parcel_list_with_versions}",
      "metadata_filename_postfix=${var.metadata_filename_postfix}",
      "image_uuid=${var.image_uuid}",
      "gcp_source_image=${var.gcp_source_image}",
      "aws_source_ami=${var.aws_source_ami}",
      "aws_gov_source_ami=${var.aws_gov_source_ami}",
      "azure_image_publisher=${var.azure_image_publisher}",
      "azure_image_offer=${var.azure_image_offer}",
      "azure_image_sku=${var.azure_image_sku}",
      "azure_image_version=${var.azure_image_version}",
      "openstack_region=${var.openstack_region}"
    ]
  }
}
