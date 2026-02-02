# modules/knowledge-base/variables.tf
variable "kb_name" {
  description = "Name of the Knowledge Base"
  type        = string
}

variable "bedrock_role_arn" {
  description = "ARN of the IAM role for Bedrock"
  type        = string
}

variable "bedrock_role_name" {
  description = "Name of the IAM role for Bedrock"
  type        = string
}

variable "embedding_model_arn" {
  description = "ARN of the Bedrock embedding model"
  type        = string
  default     = "arn:aws:bedrock:us-east-1::foundation-model/amazon.titan-embed-text-v1"
}

variable "s3_bucket_arn" {
  description = "ARN of the S3 bucket containing documents"
  type        = string
}

variable "index_name" {
  description = "Name of the OpenSearch index"
  type        = string
  default     = "bedrock-knowledge-base-index"
}

variable "allow_public_access" {
  description = "Whether to allow public access to OpenSearch"
  type        = bool
  default     = false
}

variable "data_deletion_policy" {
  description = "Data deletion policy"
  type        = string
  default     = "RETAIN"
}

variable "additional_access_principals" {
  description = "Additional IAM principals for OpenSearch access"
  type        = list(string)
  default     = []
}

variable "s3_inclusion_prefixes" {
  description = "S3 prefixes to include"
  type        = list(string)
  default     = []
}

variable "kms_key_arn" {
  description = "KMS key ARN for encryption"
  type        = string
  default     = null
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}