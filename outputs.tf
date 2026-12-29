output "website_url" {
  description = "HTTP URL for the example Nginx website"
  value       = module.compute.website_url
}

output "instance_id" {
  description = "ID of the web EC2 instance"
  value       = module.compute.instance_id
}

output "bucket_name" {
  description = "Name of the application S3 bucket"
  value       = module.storage.bucket_name
}

output "vpc_id" {
  description = "ID of the project VPC"
  value       = module.network.vpc_id
}
