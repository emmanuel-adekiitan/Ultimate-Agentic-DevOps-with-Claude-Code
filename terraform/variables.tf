variable "region" {
  description = "AWS region to deploy resources into"
  type        = string
  default     = "ca-central-1"
}

variable "project_name" {
  description = "Name of the project, used for resource naming and tagging"
  type        = string
  default     = "Emmanuel-Adekiitan"
}

variable "environment" {
  description = "Deployment environment (e.g. production, staging)"
  type        = string
  default     = "production"
}

variable "domain_name" {
  description = "Custom domain name for the CloudFront distribution (leave empty to use the default CloudFront domain)"
  type        = string
  default     = ""
}
