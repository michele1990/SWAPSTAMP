# SWAPSTAMP
base repo for SWAPSTAMP project

## swapstamp.com/link

`swapstamp.com/link` and `/link/*` are proxied to the Link product (`link.northwestwind.org`, repo
`michele1990/link-northwestwind`): see `infrastructure/cloudfront-link.tf`. The rest of swapstamp.com
is the landing bucket, unchanged. The landing deploy only writes to its bucket, so it cannot affect `/link`.
