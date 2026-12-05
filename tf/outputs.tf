##############################################################################
# tf/outputs.tf
##############################################################################

output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS API server endpoint."
  value       = module.eks.cluster_endpoint
  sensitive   = true
}

output "cluster_certificate_authority_data" {
  description = "Base64-encoded cluster CA certificate."
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

output "cluster_version" {
  description = "Kubernetes version of the cluster."
  value       = module.eks.cluster_version
}

output "cluster_oidc_issuer_url" {
  description = "OIDC issuer URL for IRSA."
  value       = module.eks.cluster_oidc_issuer_url
}

output "oidc_provider_arn" {
  description = "ARN of the OIDC provider for IRSA."
  value       = module.irsa.oidc_provider_arn
}

output "vpc_id" {
  description = "ID of the VPC."
  value       = module.networking.vpc_id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = module.networking.private_subnet_ids
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = module.networking.public_subnet_ids
}

output "state_bucket_id" {
  description = "Name of the Terraform state S3 bucket."
  value       = module.statebucket.bucket_id
}

output "kms_key_arn" {
  description = "ARN of the KMS CMK."
  value       = module.kms.key_arn
  sensitive   = true
}

output "kms_key_rotation_period_in_days" {
  description = "Automatic rotation period for the KMS key (days)."
  value       = module.kms.rotation_period_in_days
}

output "alb_controller_role_arn" {
  description = "IRSA ARN for the AWS Load Balancer Controller."
  value       = module.irsa.alb_controller_role_arn
}

output "cluster_autoscaler_role_arn" {
  description = "IRSA ARN for the Cluster Autoscaler."
  value       = module.irsa.cluster_autoscaler_role_arn
}

output "ebs_csi_role_arn" {
  description = "IRSA ARN for the EBS CSI driver."
  value       = module.irsa.ebs_csi_role_arn
}

output "configure_kubectl" {
  description = "Run this command to configure kubectl for the cluster."
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${var.cluster_name}"
}
