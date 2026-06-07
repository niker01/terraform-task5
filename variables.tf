variable "allowed_ip_range" {
  description = "List of IP ranges allowed to access the infrastructure"
  type        = list(string)
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "public_instance_id" {
  description = "Public EC2 instance ID"
  type        = string
}

variable "private_instance_id" {
  description = "Private EC2 instance ID"
  type        = string
}