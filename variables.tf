
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-north-1"
}

variable "key_name" {
  description = "Existing AWS EC2 key pair name"
  type        = string
}

variable "admin_cidr" {
  description = "Your public IPv4 address with /32"
  type        = string
}

variable "manager_instance_type" {
  description = "EC2 type for management server"
  type        = string
  default     = "t3.micro"
}

variable "web_instance_type" {
  description = "EC2 type for web server"
  type        = string
  default     = "t3.micro"
}
