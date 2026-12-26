output "campus_server_ip" {
  description = "Campus Web Server Public IP"
  value       = aws_instance.insta.public_ip
}