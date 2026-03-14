# Remote State Backend (S3)
#
# INSTRUCTIONS:
# 1. On the very first run, keep this block commented out and run:
#      terraform init
#      terraform apply
#    This will create all resources, including the S3 bucket for state (if you add one).
#
# 2. Create a dedicated S3 bucket for Terraform state storage (outside this config,
#    or add it as a resource and apply first).
#
# 3. Once the state bucket exists, uncomment the block below, fill in your bucket name,
#    and run:
#      terraform init -migrate-state
#    Terraform will prompt you to copy local state to the remote backend.
#
# terraform {
#   backend "s3" {
#     bucket         = "<your-terraform-state-bucket-name>"
#     key            = "Emmanuel-Adekiitan/portfolio/terraform.tfstate"
#     region         = "ca-central-1"
#     encrypt        = true
#     # Optional: enable state locking with a DynamoDB table
#     # dynamodb_table = "<your-lock-table-name>"
#   }
# }
