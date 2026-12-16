output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "vpc_cidr_block" {
  description = "CIDR of the VPC."
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet IDs, in the same order as var.azs."
  value       = [for az in var.azs : aws_subnet.public[az].id]
}

output "private_subnet_ids" {
  description = "Private subnet IDs, in the same order as var.azs."
  value       = [for az in var.azs : aws_subnet.private[az].id]
}

output "nat_gateway_id" {
  description = "NAT gateway ID, or null when it is disabled."
  value       = one(aws_nat_gateway.this[*].id)
}
