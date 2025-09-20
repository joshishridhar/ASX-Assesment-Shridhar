variable "asg_name" {
  description = "Name of the AutoScaling Group"
  type        = string
}

variable "vpc_id" {
  description = "VPC where ASG and ALB will be deployed"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for EC2 instances"
  type        = list(string)
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs for ALB"
  type        = list(string)
}
