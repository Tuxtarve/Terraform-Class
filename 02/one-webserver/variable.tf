variable "security_group_name" {
  description = "The name of the security group"
  type        = string
  default     = "terraform-example-instance"
}
variable "server_port" {
  description = "The port"
  type        = number
  default     = 8080
}
