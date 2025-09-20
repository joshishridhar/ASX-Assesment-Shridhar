# AWS ASG Ephemeral Module

## Description
Terraform module to deploy ephemeral EC2 instances in private subnets with:
- Latest Amazon Linux 2023
- Nginx installed
- Logs sent to CloudWatch
- SSM access enabled
- ALB with HTTPS terminating to instances

## Inputs
| Name | Type | Description |
|------|------|-------------|
| asg_name | string | Name of the AutoScaling Group |
| load_balancer_url | string | ACM certificate ARN for HTTPS listener |
| vpc_id | string | VPC ID |
| private_subnet_ids | list(string) | Private subnet IDs for EC2 instances |
| public_subnet_ids | list(string) | Public subnet IDs for ALB |

## Outputs
| Name | Description |
|------|-------------|
| asg_name | Name of the AutoScaling Group |
| alb_dns_name | DNS of the Application Load Balancer |
| target_group_arn | ARN of the ALB Target Group |
