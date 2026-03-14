# Security Auditor — Agent Memory

## Project Context
- Repo: Ultimate-Agentic-DevOps-with-Claude-Code (static portfolio site)
- Stack: S3 + CloudFront, provisioned with Terraform, deployed via GitHub Actions OIDC
- Terraform files: main.tf, variables.tf, providers.tf, outputs.tf, backend.tf

## Confirmed Patterns (terraform/)

### S3
- Public access block is correctly configured (all four flags = true).
- Bucket policy scoped to `s3:GetObject` only, restricted to CloudFront OAC ARN via condition — good least-privilege.
- `aws_s3_bucket_server_side_encryption_configuration` is PRESENT with AES256 + `bucket_key_enabled = true` — RESOLVED as of 2026-03-12 re-audit.
- No `aws_s3_bucket_versioning` resource — accidental delete risk (LOW open finding).
- No `aws_s3_bucket_logging` resource — access logs not captured in IaC (MEDIUM open finding).
- No `aws_s3_bucket_lifecycle_configuration` — no object expiry or transition rules (LOW open finding).

### CloudFront
- OAC (not legacy OAI) is used — correct modern pattern.
- `viewer_protocol_policy = "redirect-to-https"` is set — HTTP redirect in place.
- Default certificate (`cloudfront_default_certificate = true`) is used — no custom domain/ACM cert yet; no minimum TLS version enforced.
- No WAF (web_acl_id) attached — MEDIUM open finding.
- No response-headers policy for security headers (CSP, X-Frame-Options, HSTS, etc.) — HIGH open finding.
- `price_class = "PriceClass_200"` (excludes cheapest class; covers NA/EU/Asia).
- No `minimum_protocol_version` set on viewer_certificate block — defaults to TLSv1 when using default cert (LOW open finding).

### IAM / OIDC
- No IAM resources defined in Terraform — OIDC role must exist outside this codebase or be created manually (gap: not IaC-managed).

### Backend / State
- Remote state backend is COMMENTED OUT — state stored locally by default — HIGH open finding.
- State bucket config placeholder does not set `dynamodb_table` (locking disabled in template).
- `encrypt = true` is present in the commented template — good, but not active.

### Variables
- `project_name` default contains a real person's name — acceptable for a portfolio, but prefer parameterisation.
- `domain_name` defaults to empty string — no validation enforcing a format (LOW open finding).
- No `validation` blocks on any variable (LOW open finding).
- `environment` has no validation restricting it to known values (LOW open finding).

### Providers
- providers.tf has no `default_tags` block — tags only set per-resource, drift risk (LOW).
- No `allowed_account_ids` constraint on the provider — any account will be used silently (MEDIUM).

### Outputs
- `s3_bucket_arn` output has no `sensitive = true` — acceptable for public deployments, low concern.

## Recurring Security Findings for This Project Type
1. Missing security-headers response policy on CloudFront (HIGH — every static-site review).
2. Terraform state stored locally (HIGH — no encryption, no locking, accidental commit risk).
3. No WAF on CloudFront (MEDIUM for public static sites).
4. No `allowed_account_ids` in provider (MEDIUM — prevents accidental deployment to wrong account).
5. No S3 versioning (`aws_s3_bucket_versioning`) — accidental delete risk for content (LOW).
6. No S3 access logging resource — S3 access logs not captured in IaC (MEDIUM).
7. Custom error response rewrites 404 → 200 — intentional SPA pattern, not a vulnerability, but note for reviewers.
8. No `minimum_protocol_version` enforced on CloudFront viewer cert when using default cert (LOW).
9. No variable validation blocks (LOW).

## Review Notes
- See `patterns.md` for detailed remediation code snippets.
- Last full audit: 2026-03-12 (second pass). All 5 tf files re-read.
- SSE finding from prior audit is NOW RESOLVED — `aws_s3_bucket_server_side_encryption_configuration` block is present and correctly configured.
- New finding added: No `allowed_account_ids` in provider (MEDIUM).
- New finding added: No `minimum_protocol_version` on viewer_certificate (LOW).
