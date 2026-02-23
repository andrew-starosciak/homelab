output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.nanoclaw.id
}

output "public_ip" {
  description = "Elastic IP address"
  value       = aws_eip.nanoclaw.public_ip
}

output "private_ip" {
  description = "Private IP address"
  value       = aws_instance.nanoclaw.private_ip
}

output "security_group_id" {
  description = "Security group ID"
  value       = aws_security_group.nanoclaw.id
}

# Auto-generate Ansible inventory from Terraform outputs
resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/templates/inventory.tpl", {
    public_ip = aws_eip.nanoclaw.public_ip
    key_name  = var.key_name
  })
  filename        = "${path.module}/../ansible/inventory/hosts.yml"
  file_permission = "0644"
}
