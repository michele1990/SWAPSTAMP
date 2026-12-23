# swapstamp.com/link -> Link (link-in-bio product, repo michele1990/link-northwestwind).
# Reverse proxy, not a redirect: the address bar and Google keep swapstamp.com/link/...
# The behaviors live in cloudfront-landing.tf (a distribution is one resource); the pieces are here.
# Epic: michele1990/fidelity-project#371. Link side: link-northwestwind docs/swapstamp-path.md.

locals {
  link_origin_domain = "link.northwestwind.org"
  link_origin_id     = "link"
  # Link answers direct visits (without this header) with a 301 to swapstamp.com/link.
  # Not a secret: it only decides where a visitor lands.
  link_proxy_header = "x-swapstamp-proxy"
}

data "aws_cloudfront_cache_policy" "caching_disabled" {
  name = "Managed-CachingDisabled"
}

data "aws_cloudfront_origin_request_policy" "all_viewer_except_host" {
  name = "Managed-AllViewerExceptHostHeader"
}

# /link -> /, /link/mario -> /mario. Link's own distribution routes the rest (/app/*, /api/*, ...).
resource "aws_cloudfront_function" "link_strip_prefix" {
  name    = "swapstamp_link_strip_prefix"
  runtime = "cloudfront-js-2.0"
  comment = "Strip /link before forwarding to Link"
  publish = true
  code    = <<-EOT
    function handler(event) {
      var request = event.request;
      var uri = request.uri.substring(5);
      request.uri = uri === "" ? "/" : uri;
      return request;
    }
  EOT
}
