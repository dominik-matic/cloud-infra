variable "server_name" {
  description = "Server name in Hetzner; also becomes the machine's hostname."
  type        = string
  default     = "hetzner"
}

variable "server_type" {
  description = "Hetzner server type. keep_disk = true keeps downgrades possible."
  type        = string
  default     = "cpx12"
}

variable "location" {
  description = "Hetzner location (fsn1, nbg1, hel1, ...)."
  type        = string
  default     = "fsn1"
}

variable "image" {
  description = "OS image."
  type        = string
  default     = "debian-13"
}

variable "ssh_public_key" {
  description = "Personal key; registered with Hetzner for root (one-time Ansible bootstrap, rescue mode)."
  type        = string
  default     = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPsBWEvoZTh2AWoSoR2uexU2UXjhbBLXavHwJ2OklgYe dominik"
}

variable "open_ports" {
  description = "Inbound firewall rules, open to the world. ICMP is always allowed."
  type = map(object({
    protocol = string
    port     = string
  }))
  default = {
    ssh       = { protocol = "tcp", port = "22" }
    http      = { protocol = "tcp", port = "80" }
    https     = { protocol = "tcp", port = "443" }
    headscale = { protocol = "tcp", port = "8443" }
    tailscale = { protocol = "udp", port = "41641" }
    derp_stun = { protocol = "udp", port = "3478" }
  }
}
