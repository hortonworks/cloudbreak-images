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
  }
}

variable "os" {
  type    = string
  default = env("OS")
}

variable "source_image" {
  type    = string
  default = env("SOURCE_IMAGE")
}

variable "aws_instance_type" {
  type    = string
  default = env("AWS_INSTANCE_TYPE")
}

variable "image_uuid" {
  type    = string
  default = env("IMAGE_UUID")
}

variable "image_name" {
  type    = string
  default = env("IMAGE_NAME")
}

variable "image_size" {
  type    = string
  default = env("IMAGE_SIZE")
}

variable "subnet_id" {
  type    = string
  default = env("SUBNET_ID")
}

variable "vpc_id" {
  type    = string
  default = env("VPC_ID")
}

variable "owner_tag" {
  type    = string
  default = env("OWNER_TAG")
}

variable "cloudera_usage_type_tag" {
  type    = string
  default = env("CLOUDERA_USAGE_TYPE_TAG")
}

variable "gcp_account_file" {
  type    = string
  default = env("GCP_ACCOUNT_FILE")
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

variable "plan_name" {
  type    = string
  default = env("PLAN_NAME")
}

variable "managed_source_image_name" {
  type    = string
  default = env("MANAGED_SOURCE_IMAGE_NAME")
}

locals {
  image_size_number                 = try(parseint(var.image_size), 0)
  gcp_clean_owner_tag               = regex_replace(lower(var.owner_tag), "[^a-z0-9]", "-")
  gcp_clean_cloudera_usage_type_tag = regex_replace(lower(var.cloudera_usage_type_tag), "[^a-z0-9]", "-")
  timestamp                         = regex_replace(timestamp(), "[- TZ:]", "")
}

source "amazon-ebs" "aws-centos7" {
  region                 = "us-west-1"
  ssh_pty                = true
  source_ami             = var.source_image
  instance_type          = var.aws_instance_type
  ssh_username           = "cloudbreak"
  ena_support            = true
  skip_region_validation = true
  ami_name               = var.image_name
  subnet_id              = var.subnet_id
  vpc_id                 = var.vpc_id
  skip_create_ami        = true
  tags = {
    "builder"               = "packer"
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
  }
  run_tags = {
    "owner"               = var.owner_tag
    "cloudera-usage-type" = var.cloudera_usage_type_tag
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
  source_ami             = var.source_image
  instance_type          = var.aws_instance_type
  ssh_username           = "cloudbreak"
  ena_support            = true
  skip_region_validation = true
  ami_name               = var.image_name
  subnet_id              = var.subnet_id
  vpc_id                 = var.vpc_id
  skip_create_ami        = true
  tags = {
    "builder"               = "packer"
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
  }
  run_tags = {
    "owner"               = var.owner_tag
    "cloudera-usage-type" = var.cloudera_usage_type_tag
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

source "amazon-ebs" "aws-redhat9" {
  region                 = "us-west-1"
  ssh_pty                = true
  source_ami             = var.source_image
  instance_type          = var.aws_instance_type
  ssh_username           = "cloudbreak"
  ena_support            = true
  skip_region_validation = true
  ami_name               = var.image_name
  subnet_id              = var.subnet_id
  vpc_id                 = var.vpc_id
  skip_create_ami        = true
  tags = {
    "builder"               = "packer"
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
  }
  run_tags = {
    "owner"               = var.owner_tag
    "cloudera-usage-type" = var.cloudera_usage_type_tag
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
  capture_container_name                 = "packer"
  capture_name_prefix                    = var.image_name
  image_url                              = var.source_image
  ssh_pty                                = true
  os_type                                = "Linux"
  ssh_username                           = "cloudbreak"
  ssh_password                           = "S3cr3t"
  location                               = "westus"
  vm_size                                = "Standard_D4"
  os_disk_size_gb                        = local.image_size_number
  virtual_network_resource_group_name    = var.virtual_network_resource_group_name
  virtual_network_name                   = var.vpc_id
  virtual_network_subnet_name            = var.subnet_id
  private_virtual_network_with_public_ip = false
  skip_create_image                      = true
  azure_tags = {
    "builder"               = "packer"
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
  }
}

source "azure-arm" "arm-redhat8" {
  communicator                             = "ssh"
  client_id                                = var.client_id
  client_secret                            = var.client_secret
  subscription_id                          = var.subscription_id
  tenant_id                                = var.tenant_id
  managed_image_name                       = var.image_name
  managed_image_resource_group_name        = var.resource_group_name
  custom_managed_image_name                = var.managed_source_image_name
  custom_managed_image_resource_group_name = var.resource_group_name
  ssh_pty                                  = true
  os_type                                  = "Linux"
  ssh_username                             = "cloudbreak"
  ssh_password                             = "S3cr3t"
  location                                 = "westus"
  vm_size                                  = "Standard_D4"
  os_disk_size_gb                          = local.image_size_number
  virtual_network_resource_group_name      = var.virtual_network_resource_group_name
  virtual_network_name                     = var.vpc_id
  virtual_network_subnet_name              = var.subnet_id
  private_virtual_network_with_public_ip   = false
  skip_create_image                        = true
  azure_tags = {
    "builder"               = "packer"
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
  }
  plan_info {
    plan_name      = var.plan_name
    plan_product   = "rhel-byos"
    plan_publisher = "redhat"
  }
}

source "azure-arm" "arm-redhat9" {
  communicator                             = "ssh"
  client_id                                = var.client_id
  client_secret                            = var.client_secret
  subscription_id                          = var.subscription_id
  tenant_id                                = var.tenant_id
  managed_image_name                       = var.image_name
  managed_image_resource_group_name        = var.resource_group_name
  custom_managed_image_name                = var.managed_source_image_name
  custom_managed_image_resource_group_name = var.resource_group_name
  ssh_pty                                  = true
  os_type                                  = "Linux"
  ssh_username                             = "cloudbreak"
  ssh_password                             = "S3cr3t"
  location                                 = "westus"
  vm_size                                  = "Standard_D4"
  os_disk_size_gb                          = local.image_size_number
  virtual_network_resource_group_name      = var.virtual_network_resource_group_name
  virtual_network_name                     = var.vpc_id
  virtual_network_subnet_name              = var.subnet_id
  private_virtual_network_with_public_ip   = false
  skip_create_image                        = true
  azure_tags = {
    "builder"               = "packer"
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
  }
  plan_info {
    plan_name      = var.plan_name
    plan_product   = "rhel-byos"
    plan_publisher = "redhat"
  }
}

source "googlecompute" "gc-centos7" {
  disable_default_service_account = true
  account_file                    = var.gcp_account_file
  source_image                    = var.source_image
  source_image_project_id         = ["gcp-cdp-cb-images"]
  zone                            = "us-west2-a"
  project_id                      = "gcp-cdp-cb-images"
  network_project_id              = "gcp-eng-network-enterprise"
  ssh_username                    = "cloudbreak"
  ssh_pty                         = true
  machine_type                    = "n1-standard-2"
  preemptible                     = false
  omit_external_ip                = true
  use_internal_ip                 = true
  network                         = var.vpc_id
  subnetwork                      = var.subnet_id
  image_name                      = var.image_name
  disk_size                       = local.image_size_number
  state_timeout                   = "15m"
  skip_create_image               = true
  tags = [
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
}

source "googlecompute" "gc-redhat8" {
  disable_default_service_account = true
  account_file                    = var.gcp_account_file
  source_image                    = var.source_image
  source_image_project_id         = ["gcp-cdp-cb-images"]
  zone                            = "us-west2-a"
  project_id                      = "gcp-cdp-cb-images"
  network_project_id              = "gcp-eng-network-enterprise"
  ssh_username                    = "cloudbreak"
  ssh_pty                         = true
  machine_type                    = "n1-standard-2"
  preemptible                     = false
  omit_external_ip                = true
  use_internal_ip                 = true
  network                         = var.vpc_id
  subnetwork                      = var.subnet_id
  image_name                      = var.image_name
  disk_size                       = local.image_size_number
  state_timeout                   = "15m"
  skip_create_image               = true
  tags = [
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
}

source "googlecompute" "gc-redhat9" {
  disable_default_service_account = true
  account_file                    = var.gcp_account_file
  source_image                    = var.source_image
  source_image_project_id         = ["gcp-cdp-cb-images"]
  zone                            = "us-west2-a"
  project_id                      = "gcp-cdp-cb-images"
  network_project_id              = "gcp-eng-network-enterprise"
  ssh_username                    = "cloudbreak"
  ssh_pty                         = true
  machine_type                    = "n1-standard-2"
  preemptible                     = false
  omit_external_ip                = true
  use_internal_ip                 = true
  network                         = var.vpc_id
  subnetwork                      = var.subnet_id
  image_name                      = var.image_name
  disk_size                       = local.image_size_number
  state_timeout                   = "15m"
  skip_create_image               = true
  tags = [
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
}

source "amazon-ebs" "aws-gov-redhat8" {
  region                 = "us-gov-west-1"
  ssh_pty                = true
  source_ami             = var.source_image
  instance_type          = var.aws_instance_type
  ssh_username           = "cloudbreak"
  ena_support            = true
  skip_region_validation = true
  ami_name               = var.image_name
  subnet_id              = var.subnet_id
  vpc_id                 = var.vpc_id
  skip_create_ami        = true
  tags = {
    "builder"               = "packer"
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
  }
  run_tags = {
    "owner"               = var.owner_tag
    "cloudera-usage-type" = var.cloudera_usage_type_tag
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
  source_ami             = var.source_image
  instance_type          = var.aws_instance_type
  ssh_username           = "cloudbreak"
  ena_support            = true
  skip_region_validation = true
  ami_name               = var.image_name
  subnet_id              = var.subnet_id
  vpc_id                 = var.vpc_id
  skip_create_ami        = true
  tags = {
    "builder"               = "packer"
    "cb-creation-timestamp" = "${local.timestamp}"
    "owner"                 = var.owner_tag
    "cloudera-usage-type"   = var.cloudera_usage_type_tag
  }
  run_tags = {
    "owner"               = var.owner_tag
    "cloudera-usage-type" = var.cloudera_usage_type_tag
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

build {
  sources = [
    "source.amazon-ebs.aws-centos7",
    "source.amazon-ebs.aws-redhat8",
    "source.amazon-ebs.aws-redhat9",
    "source.azure-arm.arm-centos7",
    "source.azure-arm.arm-redhat8",
    "source.azure-arm.arm-redhat9",
    "source.googlecompute.gc-centos7",
    "source.googlecompute.gc-redhat8",
    "source.googlecompute.gc-redhat9",
    "source.amazon-ebs.aws-gov-redhat8",
    "source.amazon-ebs.aws-gov-redhat9",
  ]

  provisioner "shell" {
    inline = [
      "sudo mkdir -p /opt/changelog-scripts",
      "sudo chown cloudbreak:cloudbreak /opt/changelog-scripts"
    ]
    remote_folder = "/var/tmp"
  }

  provisioner "shell" {
    scripts = ["scripts/changelog/collect-package-changelogs.sh"]
    environment_vars = [
      "OS=${var.os}",
      "IMAGE_UUID=${var.image_uuid}"
    ]
    execute_command = "chmod +x {{ .Path }}; sudo {{ .Vars }} {{ .Path }};"
    remote_folder   = "/opt/changelog-scripts"
  }

  provisioner "file" {
    source      = "/tmp/changelogs-tmp/rpm-package-changelogs.tar.gz"
    destination = "rpm-package-changelogs.tar.gz"
    direction   = "download"
  }
}
