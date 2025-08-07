output "nat_eip_az1_allocation_id" {
  description = "Allocation ID of NAT EIP in AZ1"
  value       = aws_eip.nat_eip_az1.address
}

output "nat_eip_az2_allocation_id" {
  description = "Allocation ID of NAT EIP in AZ2"
  value       = aws_eip.nat_eip_az2.address
}

output "rds_cluster_endpoint" {
  description = "The writer endpoint of the Aurora cluster"
  value       = aws_rds_cluster.aurora_cluster.endpoint
}

output "rds_reader_endpoint" {
  description = "The reader endpoint of the Aurora cluster"
  value       = aws_rds_cluster.aurora_cluster.reader_endpoint
}


