# Security Patterns — Remediation Snippets

## 1. CloudFront Security Headers Response Policy
Add to main.tf alongside the distribution:

```hcl
resource "aws_cloudfront_response_headers_policy" "security_headers" {
  name = "${var.project_name}-security-headers-${var.environment}"

  security_headers_config {
    strict_transport_security {
      access_control_max_age_sec = 31536000
      include_subdomains          = true
      preload                     = true
      override                    = true
    }
    content_type_options {
      override = true
    }
    frame_options {
      frame_option = "DENY"
      override     = true
    }
    xss_protection {
      mode_block = true
      protection = true
      override   = true
    }
    referrer_policy {
      referrer_policy = "strict-origin-when-cross-origin"
      override        = true
    }
    content_security_policy {
      content_security_policy = "default-src 'self'; img-src 'self' https://img-c.udemycdn.com data:; font-src 'self' https://cdnjs.cloudflare.com; style-src 'self' https://cdnjs.cloudflare.com 'unsafe-inline'; script-src 'none';"
      override                = true
    }
  }
}
```
Then reference in default_cache_behavior:
```hcl
response_headers_policy_id = aws_cloudfront_response_headers_policy.security_headers.id
```

## 2. S3 Remote State Backend (backend.tf)
```hcl
terraform {
  backend "s3" {
    bucket         = "<your-terraform-state-bucket-name>"
    key            = "Emmanuel-Adekiitan/portfolio/terraform.tfstate"
    region         = "ca-central-1"
    encrypt        = true
    dynamodb_table = "<your-lock-table-name>"
  }
}
```

## 3. S3 Server-Side Encryption (main.tf)
```hcl
resource "aws_s3_bucket_server_side_encryption_configuration" "site" {
  bucket = aws_s3_bucket.site.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}
```

## 4. S3 Versioning (main.tf)
```hcl
resource "aws_s3_bucket_versioning" "site" {
  bucket = aws_s3_bucket.site.id
  versioning_configuration {
    status = "Enabled"
  }
}
```

## 5. WAF WebACL for CloudFront (main.tf)
```hcl
resource "aws_wafv2_web_acl" "site" {
  provider    = aws.us_east_1   # WAF for CloudFront must be in us-east-1
  name        = "${var.project_name}-waf-${var.environment}"
  scope       = "CLOUDFRONT"
  description = "Basic AWS managed rule groups for portfolio site"

  default_action { allow {} }

  rule {
    name     = "AWSManagedRulesCommonRuleSet"
    priority = 1
    override_action { none {} }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "CommonRuleSet"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${var.project_name}-waf"
    sampled_requests_enabled   = true
  }
}
```
Then add to `aws_cloudfront_distribution`:
```hcl
web_acl_id = aws_wafv2_web_acl.site.arn
```

## 6. Variable Validation for domain_name
```hcl
variable "domain_name" {
  description = "Custom domain name for the CloudFront distribution"
  type        = string
  default     = ""

  validation {
    condition     = var.domain_name == "" || can(regex("^[a-z0-9][a-z0-9\\-\\.]+[a-z0-9]$", var.domain_name))
    error_message = "domain_name must be a valid DNS hostname or empty string."
  }
}
```
