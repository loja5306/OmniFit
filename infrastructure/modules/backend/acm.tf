resource "aws_acm_certificate" "main" {
  domain_name       = var.api_domain
  validation_method = "DNS"
}