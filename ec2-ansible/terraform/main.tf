resource "random_shuffle" "select_public_subnet" {
  input        = local.public_subnet_ids
  result_count = 1

  lifecycle {
    precondition {
      condition     = length(local.public_subnet_ids) > 0
      error_message = "No public subnets (a route table with a 0.0.0.0/0 route to an internet gateway) were found in VPC ${var.vpc_id}."
    }
  }
}

module "ec2_instance" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "~> 6.0"

  name                        = var.ec2_name
  ami                         = var.ami
  instance_type               = var.instance_type
  key_name                    = var.key_pair
  monitoring                  = true
  vpc_security_group_ids      = local.vpc_sg_ids
  subnet_id                   = random_shuffle.select_public_subnet.result[0]
  associate_public_ip_address = true
  # enables EC2 Instance Termination Protection
  disable_api_termination = true

  tags = {
    Name    = var.ec2_name
    Project = "terraform-cookbook"
  }

  enable_volume_tags = true
  root_block_device = {
    delete_on_termination = true
    size                  = 200
    type                  = "gp3"
  }
}

output "public_ssh_login" {
  value = "Login using: ssh -i ${var.key_pair}.pem -l ubuntu ${module.ec2_instance.public_ip}"
}

resource "local_file" "ansible_inventory" {
  content  = "${replace(lower(var.ec2_name), " ", "-")} ansible_host=${module.ec2_instance.public_ip} ansible_user=ubuntu ansible_ssh_private_key_file=inventories/keys/${var.key_pair}.pem"
  filename = "../ansible/inventories/inventory.ini"
}
