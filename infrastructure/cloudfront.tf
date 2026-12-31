# app.swapstamp.com (E6I5H0SNFRFW7) is owned by michele1990/fidelity-project since #409
# (infrastructure/crm-legacy-join-redirect.tf: legacy join QR redirect). This repo only reads it,
# for the Route 53 alias. The removed block drops it from this state without destroying it.
removed {
  from = aws_cloudfront_distribution.distribution

  lifecycle {
    destroy = false
  }
}

data "aws_cloudfront_distribution" "app" {
  id = "E6I5H0SNFRFW7"
}

# CloudFront for the new static subdomain
resource "aws_cloudfront_distribution" "new_static" {
  enabled             = true
  default_root_object = "index.html"
  aliases             = [local.new_static_fqdn]  # e.g., docs.swapstamp.com

  origin {
    # match existing pattern: use S3 *website* endpoint
    domain_name = aws_s3_bucket.website_new_bucket.website_endpoint
    origin_id   = "S3-${aws_s3_bucket.website_new_bucket.id}"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    target_origin_id       = "S3-${aws_s3_bucket.website_new_bucket.id}"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD"]
    cached_methods  = ["GET", "HEAD"]
    compress        = true

    forwarded_values {
      query_string = false
      cookies { forward = "none" }
    }
  }

  price_class = "PriceClass_100"

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate.cert.arn  # your existing wildcard cert
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2019"
  }

  restrictions {
    geo_restriction { restriction_type = "none" }
  }

  tags = { Name = "Swapstamp ${local.new_static_fqdn} Distribution" }
}