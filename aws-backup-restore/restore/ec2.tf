# ── AMI ───────────────────────────────────────────────────────────────────────

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ── Network (auto-discovered) ─────────────────────────────────────────────────
# The instance lands in the default VPC's subnet for the chosen AZ — the same AZ
# the volume is restored into, so it can attach. The default security group is
# used (egress is enough for SSM); no inbound is opened.

# Target AZ: explicit var, or the first available AZ in the region.
data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  availability_zone = var.availability_zone != "" ? var.availability_zone : data.aws_availability_zones.available.names[0]
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnet" "selected" {
  vpc_id            = data.aws_vpc.default.id
  availability_zone = local.availability_zone
  default_for_az    = true
}

# ── EC2 instance ──────────────────────────────────────────────────────────────

resource "aws_instance" "restore" {
  ami                  = data.aws_ami.al2023.id
  instance_type        = var.instance_type
  subnet_id            = data.aws_subnet.selected.id
  iam_instance_profile = aws_iam_instance_profile.restore.name

  root_block_device {
    # No volume_size: inherit the AMI's root size (AL2023 is 30 GB; a smaller
    # value fails with "Volume … smaller than snapshot").
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
  }

  # Mount the restored (non-root) volume read-only at /mnt/restored. The data
  # disk is simply the one that is not the root disk — works for both xvd and
  # NVMe names. mount auto-detects the filesystem; output goes to
  # /var/log/cloud-init-output.log.
  user_data = base64encode(<<-USERDATA
    #!/bin/bash
    ROOT=$(lsblk -no PKNAME "$(findmnt -no SOURCE /)")
    for i in $(seq 30); do
      DEV=$(lsblk -dno NAME | grep -vx "$ROOT" | head -1)
      [ -n "$DEV" ] && break
      sleep 4
    done
    mkdir -p /mnt/restored
    # nouuid covers xfs snapshots that share the root's UUID; fall back otherwise.
    mount -o ro,nouuid "/dev/$DEV" /mnt/restored 2>/dev/null || mount -o ro "/dev/$DEV" /mnt/restored
  USERDATA
  )

  tags = {
    Name = "ebs-restore-worker"
  }
}

# ── Volume attachment ─────────────────────────────────────────────────────────
# /dev/xvdf is the requested name; on Nitro it appears as NVMe (user_data handles
# either). The volume is created by AWS Backup (not a Terraform resource), so we
# flag it DeleteOnTermination below to avoid orphaning it on destroy.

resource "aws_volume_attachment" "restored" {
  device_name  = "/dev/xvdf"
  volume_id    = local.volume_id
  instance_id  = aws_instance.restore.id
  force_detach = true
}

# The restored volume isn't tracked in Terraform state, so destroy wouldn't
# delete it. Setting DeleteOnTermination=true makes AWS remove it with the
# instance, keeping teardown clean.
resource "null_resource" "volume_delete_on_termination" {
  triggers = {
    instance_id = aws_instance.restore.id
    volume_id   = local.volume_id
  }

  provisioner "local-exec" {
    interpreter = ["/bin/bash", "-c"]
    command     = <<-BASH
      aws ec2 modify-instance-attribute \
        --instance-id "${aws_instance.restore.id}" \
        --block-device-mappings '[{"DeviceName":"/dev/xvdf","Ebs":{"DeleteOnTermination":true}}]' \
        --region ${var.region}
    BASH
  }

  depends_on = [aws_volume_attachment.restored]
}
