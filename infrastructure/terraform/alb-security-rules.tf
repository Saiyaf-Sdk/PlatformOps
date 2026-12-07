resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "192.248.50.253/32"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  description       = "Temporary lab testing access"
}
