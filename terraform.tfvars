# root/terraform.tfvars
kb_name      = "company-knowledge-base"
aws_region   = "us-east-1"

# IAM
create_bedrock_role = true
bedrock_role_name   = "bedrock-kb-role"

# S3
create_s3_bucket = true
s3_bucket_name   = "company-docs"

# Model
embedding_model_arn = "arn:aws:bedrock:us-east-1::foundation-model/amazon.titan-embed-text-v1"

# OpenSearch
index_name          = "company-docs-index"
allow_public_access = false

# Data
data_deletion_policy = "RETAIN"
s3_inclusion_prefixes = ["documents/"]

# Project
project_name = "company-knowledge-base"
environment  = "dev"

# Tags
tags = {
  Department  = "Engineering"
  Team        = "AI-ML"
  Application = "RAG-System"
  Owner       = "AI-Team"
}