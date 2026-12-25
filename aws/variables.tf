variable "region" {
  description = "AWS region."
  type        = string
  default     = "eu-central-1"
}

variable "server_name" {
  description = "Name used for the instance and its resources' Name tags."
  type        = string
  default     = "aws"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "ssh_public_key" {
  description = "Personal key; given to the AMI's default user (admin) for the one-time Ansible bootstrap."
  type        = string
  default     = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPsBWEvoZTh2AWoSoR2uexU2UXjhbBLXavHwJ2OklgYe dominik"
}

variable "open_ports" {
  description = "Inbound security group rules, open to the world (IPv4). ICMP is always allowed."
  type = map(object({
    protocol = string
    port     = string
  }))
  default = {
    ssh       = { protocol = "tcp", port = "22" }
    http      = { protocol = "tcp", port = "80" } # certbot HTTP-01 for the dddns API cert
    dns       = { protocol = "udp", port = "53" }
    dns_tcp   = { protocol = "tcp", port = "53" }
    dddns_api = { protocol = "tcp", port = "53535" }
  }
}
