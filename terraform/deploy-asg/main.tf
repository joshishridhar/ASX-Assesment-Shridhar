module "asg_ephemeral" {
  source = "../modules/aws-asg-ephemeral"

  asg_name               = "my-ephemeral-asg" #update your desired name for ASG
  vpc_id                 = "vpc-0ba69c08c367e5" # update your existing VPC ID
  private_subnet_ids     = ["subnet-069c379d2fc02c7", "subnet-01d57e2f105d398"] # update your existing private subnet IDs
  public_subnet_ids      = ["subnet-02fd4a590db15d6", "subnet-062ad16aaeda089"] # update your existing public subnet IDs
} 
