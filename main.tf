# root/main.tf - No provider declarations here
# All providers are in providers.tf

# Data Sources
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# 1. Create IAM Role for Bedrock (if not provided)
resource "aws_iam_role" "bedrock_kb_role" {
  count = var.create_bedrock_role ? 1 : 0
  
  name = var.bedrock_role_name
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "bedrock.amazonaws.com"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
          StringLike = {
            "aws:SourceArn" = "arn:aws:bedrock:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:knowledge-base/*"
          }
        }
      }
    ]
  })
  
  tags = merge(var.tags, {
    Purpose = "bedrock-knowledge-base"
  })
}

# 2. Attach Bedrock Knowledge Base permissions
resource "aws_iam_role_policy_attachment" "bedrock_kb_permissions" {
  count = var.create_bedrock_role ? 1 : 0
  
  role       = aws_iam_role.bedrock_kb_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonBedrockFullAccess"
}

# 3. Create S3 bucket for documents (if not provided)
resource "aws_s3_bucket" "kb_documents" {
  count = var.create_s3_bucket ? 1 : 0
  
  bucket = var.s3_bucket_name
  tags   = var.tags
}

resource "aws_s3_bucket_versioning" "kb_documents" {
  count = var.create_s3_bucket ? 1 : 0
  
  bucket = aws_s3_bucket.kb_documents[0].id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "kb_documents" {
  count = var.create_s3_bucket ? 1 : 0
  
  bucket = aws_s3_bucket.kb_documents[0].id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# 4. Deploy Knowledge Base Module
module "knowledge_base" {
  source = "./modules/bedrock"
  
  # Required inputs
  kb_name          = var.kb_name
  bedrock_role_arn = var.create_bedrock_role ? aws_iam_role.bedrock_kb_role[0].arn : var.bedrock_role_arn
  bedrock_role_name = var.create_bedrock_role ? aws_iam_role.bedrock_kb_role[0].name : var.bedrock_role_name
  embedding_model_arn = var.embedding_model_arn
  s3_bucket_arn    = var.create_s3_bucket ? aws_s3_bucket.kb_documents[0].arn : var.s3_bucket_arn
  
  # Optional inputs
  index_name       = var.index_name
  allow_public_access = var.allow_public_access
  data_deletion_policy = var.data_deletion_policy
  s3_inclusion_prefixes = var.s3_inclusion_prefixes
  kms_key_arn      = var.kms_key_arn
  
  # Additional access principals
  additional_access_principals = var.additional_access_principals
  
  tags = merge(var.tags, {
    Component = "knowledge-base"
  })
}