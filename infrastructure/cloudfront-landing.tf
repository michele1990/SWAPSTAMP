resource "aws_cloudfront_distribution" "website" {
  origin {
    domain_name = aws_s3_bucket.website_main_bucket.website_endpoint
    origin_id   = "S3-main-${aws_s3_bucket.website_main_bucket.id}"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  # Link (link-in-bio), see cloudfront-link.tf. Caching happens on Link's own distribution.
  origin {
    domain_name = local.link_origin_domain
    origin_id   = local.link_origin_id

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }

    custom_header {
      name  = local.link_proxy_header
      value = "1"
    }
  }

  # "/link" and "/link/*" (not "/link*", which would also catch e.g. /linkedin).
  dynamic "ordered_cache_behavior" {
    for_each = ["/link", "/link/*"]
    content {
      path_pattern             = ordered_cache_behavior.value
      target_origin_id         = local.link_origin_id
      viewer_protocol_policy   = "redirect-to-https"
      allowed_methods          = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
      cached_methods           = ["GET", "HEAD"]
      compress                 = true
      cache_policy_id          = data.aws_cloudfront_cache_policy.caching_disabled.id
      origin_request_policy_id = data.aws_cloudfront_origin_request_policy.all_viewer_except_host.id

      function_association {
        event_type   = "viewer-request"
        function_arn = aws_cloudfront_function.link_strip_prefix.arn
      }
    }
  }

  enabled             = true
  default_root_object = "index.html"
  aliases             = [
    var.domain_name,          # swapstamp.com
    "www.${var.domain_name}", # www.swapstamp.com
  ]

  default_cache_behavior {
    target_origin_id       = "S3-main-${aws_s3_bucket.website_main_bucket.id}"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD"]

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }

  price_class = "PriceClass_100"

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate.cert.arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2019"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  tags = {
    Name = "Swapstamp Main Website"
  }
}
