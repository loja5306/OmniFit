data "cloudflare_zone" "main" {
  filter = {
    name = "lukeatkinson.dev"
  }
}

resource "cloudflare_dns_record" "cert_validation" {
  zone_id = data.cloudflare_zone.main.zone_id
  name    = trimsuffix(module.frontend.certificate_validation_record.resource_record_name, ".")
  type    = "CNAME"
  content = trimsuffix(module.frontend.certificate_validation_record.resource_record_value, ".")
  proxied = false
  ttl     = 1
}

resource "cloudflare_dns_record" "main" {
  zone_id = data.cloudflare_zone.main.zone_id
  name    = var.frontend_domain
  type    = "CNAME"
  content = module.frontend.cloudfront_domain_name
  proxied = false
  ttl     = 1
}

resource "cloudflare_zone_setting" "ssl" {
  zone_id    = data.cloudflare_zone.main.zone_id
  setting_id = "ssl"
  value      = "strict"
}

resource "cloudflare_dns_record" "backend" {
  zone_id = data.cloudflare_zone.main.zone_id
  name    = var.api_domain
  type    = "CNAME"
  content = module.backend.api_gateway_target_domain_name
  proxied = true
  ttl     = 1
}

resource "cloudflare_dns_record" "backend_cert_validation" {
  zone_id = data.cloudflare_zone.main.zone_id
  name    = trimsuffix(module.backend.certificate_validation_record.resource_record_name, ".")
  type    = "CNAME"
  content = trimsuffix(module.backend.certificate_validation_record.resource_record_value, ".")
  proxied = false
  ttl     = 1
}