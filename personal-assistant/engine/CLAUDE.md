# NanoClaw EC2 Deployment Engine

Infrastructure-as-code for deploying **NanoClaw** (assistant name: **n**) on AWS EC2 with Tailscale networking, tmux session management, and Proton Bridge for email/calendar.

## Stack

- **Terraform** — provisions EC2 (Ubuntu 24.04, t3.medium, 30GB gp3), VPC, security group, Elastic IP
- **Ansible** — configures the instance: Docker, Node.js 20, Tailscale, Proton Bridge, NanoClaw
- **Makefile** — orchestrates `terraform` and `ansible` commands

## Workflow

```
make init      # terraform init + ansible-galaxy (if needed)
make plan      # terraform plan
make apply     # terraform apply (creates EC2 + auto-generates Ansible inventory)
make provision # ansible-playbook (configures instance)
make deploy    # apply + provision in one step
make ssh       # SSH into the instance
make destroy   # tear down with confirmation
```

## Key Details

- Terraform auto-generates `ansible/inventory/hosts.yml` from EC2 outputs
- Proton Bridge binds to `127.0.0.1` only (IMAP 1143, SMTP 1025, HTTP 1080)
- NanoClaw systemd service is created but **not enabled** — run `/setup` interactively first
- S3 backend in `terraform/main.tf` is commented out until you create the bucket
- Skills live in `skills/` and get copied to the remote `.claude/skills/` directory

## Environment

Copy `.env.example` to `.env` and fill in credentials before running `make` targets.
