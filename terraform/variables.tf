# -----------------------------
# Input Variables
# -----------------------------

variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "ap-southeast-1"
}

variable "project_name" {
  description = "Name of the project, used for resource naming"
  type        = string
  default     = "devsecops-ecs-demo"
}

variable "environment" {
  description = "Deployment environment (development, staging, production)"
  type        = string
  default     = "production"

  validation {
    condition     = contains(["development", "staging", "production"], var.environment)
    error_message = "Environment must be one of: development, staging, production."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones to use"
  type        = list(string)
  default     = ["ap-southeast-1a", "ap-southeast-1b"]
}

variable "image_tag" {
  description = "Image tag (git short SHA) pushed to ECR by the pipeline"
  type        = string
  default     = "bootstrap"
}

variable "frontend_cpu" {
  description = "CPU units for frontend task (1 vCPU = 1024)"
  type        = number
  default     = 512
}

variable "frontend_memory" {
  description = "Memory in MB for frontend task"
  type        = number
  default     = 1024
}

variable "backend_cpu" {
  description = "CPU units for backend task (1 vCPU = 1024)"
  type        = number
  default     = 512
}

variable "backend_memory" {
  description = "Memory in MB for backend task"
  type        = number
  default     = 1024
}

variable "frontend_desired_count" {
  description = "Desired number of frontend task instances"
  type        = number
  default     = 1
}

variable "backend_desired_count" {
  description = "Desired number of backend task instances"
  type        = number
  default     = 1
}

variable "enable_https" {
  description = "Enable HTTPS on the load balancer (requires certificate ARN)"
  type        = bool
  default     = false
}

variable "certificate_arn" {
  description = "ARN of ACM certificate for HTTPS"
  type        = string
  default     = ""
}

variable "common_tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "single_nat_gateway" {
  description = "Use one shared NAT gateway instead of one per AZ (cheaper, for demo)"
  type        = bool
  default     = true
}
