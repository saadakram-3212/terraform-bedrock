# root/variables.tf
variable "kb_name" {
  description = "Name of the Knowledge Base"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "create_bedrock_role" {
  description = "Create IAM role for Bedrock"
  type        = bool
  default     = true
}

variable "bedrock_role_name" {
  description = "IAM role name for Bedrock"
  type        = string
  default     = "bedrock-knowledge-base-role"
}

variable "bedrock_role_arn" {
  description = "Existing IAM role ARN for Bedrock"
  type        = string
  default     = null
}

variable "create_s3_bucket" {
  description = "Create S3 bucket for documents"
  type        = bool
  default     = true
}

variable "s3_bucket_name" {
  description = "S3 bucket name"
  type        = string
  default     = null
}

variable "s3_bucket_arn" {
  description = "Existing S3 bucket ARN"
  type        = string
  default     = null
}

variable "embedding_model_arn" {
  description = "Bedrock embedding model ARN"
  type        = string
  default     = "arn:aws:bedrock:us-east-1::foundation-model/amazon.titan-embed-text-v1"
}

variable "index_name" {
  description = "OpenSearch index name"
  type        = string
  default     = "bedrock-knowledge-base-index"
}

variable "allow_public_access" {
  description = "Allow public access to OpenSearch"
  type        = bool
  default     = false
}

variable "data_deletion_policy" {
  description = "Data deletion policy"
  type        = string
  default     = "RETAIN"
}

variable "s3_inclusion_prefixes" {
  description = "S3 inclusion prefixes"
  type        = list(string)
  default     = []
}

variable "kms_key_arn" {
  description = "KMS key ARN"
  type        = string
  default     = null
}

variable "additional_access_principals" {
  description = "Additional access principals"
  type        = list(string)
  default     = []
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "knowledge-base"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "dev"
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}