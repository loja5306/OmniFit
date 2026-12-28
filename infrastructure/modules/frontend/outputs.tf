output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.frontend.domain_name
}

output "certificate_validation_record" {
  value = tolist(aws_acm_certificate.frontend.domain_validation_options)[0]
}