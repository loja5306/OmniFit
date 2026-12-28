output "certificate_validation_record" {
  value = tolist(aws_acm_certificate.main.domain_validation_options)[0]
}

output "api_gateway_target_domain_name" {
  value = aws_apigatewayv2_domain_name.main.domain_name_configuration[0].target_domain_name
}