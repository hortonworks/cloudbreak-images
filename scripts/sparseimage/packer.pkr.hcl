packer {
  required_plugins {
    amazon = {
      version = ">= 1.0"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

variable "aws_subnet_id" {
  type    = string
  default = env("AWS_SUBNET_ID")
}

variable "aws_vpc_id" {
  type    = string
  default = env("AWS_VPC_ID")
}

variable "aws_region" {
  type    = string
  default = env("AWS_REGION")
}

variable "aws_ssh_username" {
  type    = string
  default = "ubuntu"
}

variable "aws_source_ami" {
  type    = string
  default = env("AWS_AMI")
}

variable "aws_target_ami" {
  type    = string
  default = env("IMAGE_NAME")
}

variable "aws_ena_support" {
  type    = string
  default = "true"
}

variable "aws_sriov_support" {
  type    = string
  default = "true"
}

variable "owner" {
  type    = string
  default = env("OWNER_TAG")
}

variable "cloudera_usage_type_tag" {
  type    = string
  default = env("CLOUDERA_USAGE_TYPE_TAG")
}

variable "ami_virtualization_type" {
  type    = string
  default = "hvm"
}

variable "root_volume_size" {
  type    = string
  default = env("ROOT_VOLUME_SIZE")
}

variable "instance_size" {
  type    = string
  default = "m4.xlarge"
}

variable "aws_ami_base_snapshot" {
  type    = string
  default = env("SOURCE_AMI_SNAPSHOT")
}

variable "aws_ami_base_snapshot_size" {
  type    = string
  default = env("IMAGE_SIZE")
}

variable "aws_snapshot_groups" {
  type    = string
  default = env("AWS_SNAPSHOT_GROUPS")
}

variable "aws_ami_groups" {
  type    = string
  default = env("AWS_AMI_GROUPS")
}

variable "metadata_filename_postfix" {
  type    = string
  default = env("METADATA_FILENAME_POSTFIX")
}

locals {
  ena_support               = var.aws_ena_support == "true"
  sriov_support             = var.aws_sriov_support == "true"
  root_volume_size_number   = try(parseint(var.root_volume_size), 0)
  base_snapshot_size_number = try(parseint(var.aws_ami_base_snapshot_size), 0)
  aws_snapshot_groups       = compact(split(",", var.aws_snapshot_groups))
  aws_ami_groups            = compact(split(",", var.aws_ami_groups))
}

source "amazon-ebssurrogate" "sparseimage" {
  region                      = var.aws_region
  source_ami                  = var.aws_source_ami
  instance_type               = var.instance_size
  ssh_username                = var.aws_ssh_username
  ami_name                    = var.aws_target_ami
  ami_virtualization_type     = var.ami_virtualization_type
  ssh_timeout                 = "60m"
  ena_support                 = local.ena_support
  sriov_support               = local.sriov_support
  associate_public_ip_address = false
  force_deregister            = true
  force_delete_snapshot       = true
  vpc_id                      = var.aws_vpc_id
  subnet_id                   = var.aws_subnet_id
  snapshot_groups             = local.aws_snapshot_groups
  ami_groups                  = local.aws_ami_groups
  tags = {
    "owner"               = var.owner
    "cloudera-usage-type" = var.cloudera_usage_type_tag
  }
  run_tags = {
    "owner"               = var.owner
    "cloudera-usage-type" = var.cloudera_usage_type_tag
  }
  launch_block_device_mappings {
    device_name           = "/dev/sda1"
    delete_on_termination = true
    volume_size           = local.root_volume_size_number
    volume_type           = "gp2"
    omit_from_artifact    = true
  }
  launch_block_device_mappings {
    device_name           = "/dev/xvdb"
    delete_on_termination = true
    snapshot_id           = var.aws_ami_base_snapshot
    volume_type           = "gp2"
    omit_from_artifact    = true
  }
  launch_block_device_mappings {
    device_name           = "/dev/xvdc"
    delete_on_termination = true
    volume_size           = local.base_snapshot_size_number
    volume_type           = "gp2"
  }
  ami_root_device {
    source_device_name    = "/dev/xvdc"
    device_name           = "/dev/xvda"
    delete_on_termination = true
    volume_size           = local.base_snapshot_size_number
    volume_type           = "gp2"
  }
}

build {
  sources = [
    "source.amazon-ebssurrogate.sparseimage",
  ]

  provisioner "shell" {
    inline = [
      "lsblk"
    ]
  }

  provisioner "shell" {
    scripts           = ["scripts/sparseimage/sparse_image.sh"]
    expect_disconnect = true
  }

  post-processor "manifest" {}

  post-processor "shell-local" {
    scripts = ["scripts/sparseimage/pp_sparse_json.sh"]
    environment_vars = [
      "image_name=${var.aws_target_ami}",
      "metadata_filename_postfix=${var.metadata_filename_postfix}"
    ]
  }
}
