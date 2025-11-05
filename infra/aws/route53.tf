# Query existing Route53 hosted zone for yyan.io
data "aws_route53_zone" "yyan" {
  name         = "yyan.io"
  private_zone = false
}

# A record for yyan.io pointing to GCP Load Balancer
resource "aws_route53_record" "yyan_root" {
  zone_id         = data.aws_route53_zone.yyan.zone_id
  name            = "yyan.io"
  type            = "A"
  ttl             = 300
  records         = [var.load_balancer_ip]
  allow_overwrite = true
}

# A record for www.yyan.io pointing to GCP Load Balancer
resource "aws_route53_record" "yyan_www" {
  zone_id         = data.aws_route53_zone.yyan.zone_id
  name            = "www.yyan.io"
  type            = "A"
  ttl             = 300
  records         = [var.load_balancer_ip]
  allow_overwrite = true
}
