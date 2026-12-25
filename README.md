# cloud-infra

Terraform for my cloud machines. Each provider is its own root module with its own
local state, so applying one can never touch the other.

| Dir        | What                                                                 |
|------------|----------------------------------------------------------------------|
| `aws/`     | EC2 instance + VPC + security group + EIP. Hosts dddns (authoritative DNS for dominikmatic.com). Not part of the tailnet. |
| `hetzner/` | Cloud server + primary IPv4 + firewall. Headscale server, k3s control plane and public ingress. |

This repo creates the machines, their public surface (IPs, firewall rules) and their
login access (`ansible/bootstrap.yml`). Software on them is configured by the repos above it:

```
cloud-infra  →  headscale (tailnet)  →  homelab (k3s + Flux)
```

## Usage

```sh
# AWS: credentials from `aws configure`
cd aws && terraform init && terraform plan

# Hetzner: read/write API token from Console → Security → API tokens
export HCLOUD_TOKEN=...
cd hetzner && terraform init && terraform plan
```

Applies are run manually and locally; there is no CI.

**State is committed to git.** After every `apply`, commit the updated `terraform.tfstate`.
Nothing secret is stored in it (tokens come from the environment, only public SSH keys
are in the config). Keep it that way: no `tls_private_key`, passwords, etc.

## Host access (both boxes, same setup)

| User      | Key               | Purpose                                         |
|-----------|-------------------|-------------------------------------------------|
| `dominik` | `~/.ssh/dominik`  | Personal login, passwordless sudo               |
| `ansible` | `~/.ssh/ansible`  | Automation (headscale/homelab/dddns playbooks)  |

The personal key is also what the providers get (AWS key pair → `admin`, Hetzner → `root`),
used exactly once by the bootstrap. After it, sshd allows only `dominik` and `ansible`,
key-only, no root. Recovery if keys are lost: Hetzner rescue mode (personal key) /
EC2 Instance Connect or detaching the volume.

Both run Debian 13 (trixie).

```sh
cd ansible
ansible-galaxy collection install -r requirements.yml
# after `terraform apply`, put the IP in inventory.yml, then:
ansible-playbook bootstrap.yml --limit hetzner
ansible-playbook bootstrap.yml --limit aws
```

The playbook checks that both users can log in and sudo before it hardens sshd.
To re-run it later: `-e bootstrap_user=dominik`.

## Notes

- AWS AMI changes are ignored (`lifecycle.ignore_changes = [ami]`); taint the instance to
  move to a newer Debian image deliberately.
- Hetzner resizing: change `server_type` (e.g. `cpx12` → `cpx22`). `keep_disk = true`
  keeps downgrades possible.
