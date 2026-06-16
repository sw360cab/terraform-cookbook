####################################################
########## Public subnet / SG discovery ############
####################################################
# Given only var.vpc_id, derive the public subnets and the
# security group(s) to attach, so no IDs are hardcoded.

# Route tables in the VPC that send 0.0.0.0/0 to an internet
# gateway -> the subnets they are associated with are public.
data "aws_route_tables" "public" {
  vpc_id = var.vpc_id

  filter {
    name   = "route.gateway-id"
    values = ["igw-*"]
  }
}

# Read each public route table to reach its subnet associations.
data "aws_route_table" "public" {
  for_each       = toset(data.aws_route_tables.public.ids)
  route_table_id = each.value
}

# The VPC's default security group, used when the caller does
# not pass an explicit list in var.vpc_sg_ids.
data "aws_security_group" "default" {
  vpc_id = var.vpc_id

  filter {
    name   = "group-name"
    values = ["default"]
  }
}

locals {
  # Subnets explicitly associated with a public route table.
  public_subnet_ids = distinct(flatten([
    for rt in data.aws_route_table.public : [
      for assoc in rt.associations : assoc.subnet_id
      if assoc.subnet_id != ""
    ]
  ]))

  vpc_sg_ids = length(var.vpc_sg_ids) > 0 ? var.vpc_sg_ids : [data.aws_security_group.default.id]
}
