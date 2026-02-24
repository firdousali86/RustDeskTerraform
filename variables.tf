variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "eu-west-1"
}

variable "instance_type" {
  description = "EC2 instance type for RustDesk server"
  type        = string
  default     = "t3.small"
}

variable "key_name" {
  description = "Optional: Name of an existing AWS Key Pair in the region for SSH access"
  type        = string
  default     = ""
}
