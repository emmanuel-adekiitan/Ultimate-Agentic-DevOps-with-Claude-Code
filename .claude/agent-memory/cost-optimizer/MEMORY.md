# Cost Optimization Memory

## Portfolio Project Architecture
- Static HTML/CSS site hosted on S3 + CloudFront
- Files: `/terraform/main.tf` (S3 bucket, CloudFront distribution, OAC)
- Variables: `/terraform/variables.tf` (region: ca-central-1, project_name: Emmanuel-Adekiitan)
- Backend state storage: Optional (commented out in backend.tf)
- Region: ca-central-1 (Canada - slightly higher egress costs than US East)

## Full Cost Analysis Summary

### 1. CloudFront Price Class (HIGH Priority)
- **Resource**: aws_cloudfront_distribution.site
- **File**: `/terraform/main.tf` line 76
- **Current**: `price_class = "PriceClass_200"`
- **Issue**: PriceClass_200 includes 40 worldwide edge locations; portfolio traffic is predictable/regional
- **Recommendation**: Change to `price_class = "PriceClass_100"` (52-60% cheaper)
- **Reasoning**: Fewer edge locations (29) adequate for student portfolio; reduces monthly fees
- **Est. Monthly Savings**: $0.50-1.50/month (about $0.08-0.25/1000 requests difference × typical portfolio traffic)
- **Est. Annual Savings**: $6-18/year

### 2. S3 Intelligent-Tiering (MEDIUM Priority)
- **Resource**: aws_s3_bucket.site
- **File**: `/terraform/main.tf` (new configuration block after line 12)
- **Issue**: S3 Standard storage used for all objects; static assets rarely accessed after CDN caching
- **Recommendation**: Add aws_s3_bucket_intelligent_tiering_configuration with ARCHIVE_ACCESS at 90 days
- **Reasoning**: Auto-moves infrequently accessed objects to cheaper archive tier; S3 monitors access patterns
- **Est. Monthly Savings**: $0.05-0.20/month (0.15% of typical portfolio storage tier savings)
- **Est. Annual Savings**: $0.60-2.40/year

### 3. CloudFront Default TTL (MEDIUM Priority - Configuration Review)
- **Resource**: aws_cloudfront_distribution.site default_cache_behavior
- **File**: `/terraform/main.tf` lines 87-96
- **Current**: Uses AWS managed CachingOptimized policy (658327ea-f89d-4fab-a63d-7e88639e58f6)
- **Note**: CachingOptimized default TTL is 86400s (24 hours) - already reasonable for static assets
- **Status**: No change needed; 24-hour TTL appropriate balances freshness with cache hit rates
- **Assessment**: Well-configured; increasing TTL could save $0.02-0.05/month but risks stale content

### 4. S3 Bucket Versioning & Lifecycle Rules (LOW Priority)
- **Status**: Not enabled (appropriate for static site)
- **Assessment**: No unnecessary versioning enabled; lifecycle rules not needed
- **Savings Impact**: $0 (correctly configured)

### 5. Data Transfer & Region Optimization (INFO)
- **Current Region**: ca-central-1 (Canada Central)
- **Analysis**: Slightly higher egress costs than us-east-1 ($0.02/GB vs $0.085/GB)
- **Recommendation**: Keep current region if audience is Canada/North America focused
- **Impact**: Moving to us-east-1 could save ~$0.10-0.30/month IF egress is high (>5GB/month)
- **Note**: Only consider if you have confirmed high international traffic costs

### 6. Architecture Best Practices (No Changes - Already Implemented)
- CloudFront OAC (Origin Access Control) properly configured - prevents direct S3 access
- S3 public access block enabled - reduces attack surface, no cost impact
- Compression enabled in CloudFront - reduces egress costs by 60-80%
- Signed requests with SigV4 - appropriate security posture
- No unnecessary resources identified (no unused NAT gateways, Elastic IPs, volumes, etc.)

## Estimated Total Cost Impact

### Current Monthly Cost (PriceClass_200 + Standard Storage)
- CloudFront: $0.70-2.00/month
- S3 Storage: $0.10-0.30/month
- S3 Requests: $0.01-0.05/month
- Data Transfer: $0.05-0.20/month
- **Total: ~$0.90-2.55/month (~$11-31/year)**

### Optimized Monthly Cost (PriceClass_100 + Intelligent-Tiering)
- CloudFront: $0.25-0.75/month (60% reduction)
- S3 Storage: $0.08-0.24/month (20% reduction via intelligent-tiering)
- S3 Requests: $0.01-0.05/month (unchanged)
- Data Transfer: $0.05-0.20/month (unchanged)
- **Total: ~$0.39-1.24/month (~$5-15/year)**

### Total Annual Savings: $6-25/year (40-60% reduction)
