output "instance_public_ip" {
  description = "The public IP address of the RustDesk server"
  value       = aws_instance.rustdesk_server.public_ip
}

output "rustdesk_relay_url" {
  description = "The Relay Server configuration to use in RustDesk client"
  value       = "${aws_instance.rustdesk_server.public_ip}"
}
