# modules/knowledge-base/main.tf
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.10"
    }
    # NO opensearch provider here!
  }
}

# Data Sources
data "aws_caller_identity" "current" {}

# 1. OpenSearch Serverless Access Policy
resource "aws_opensearchserverless_access_policy" "kb_access" {
  name = var.kb_name
  type = "data"
  policy = jsonencode([
    {
      Rules = [
        {
          ResourceType = "index"
          Resource = [
            "index/${var.kb_name}/*"
          ]
          Permission = [
            "aoss:CreateIndex",
            "aoss:DeleteIndex",
            "aoss:DescribeIndex",
            "aoss:ReadDocument",
            "aoss:UpdateIndex",
            "aoss:WriteDocument"
          ]
        },
        {
          ResourceType = "collection"
          Resource = [
            "collection/${var.kb_name}"
          ]
          Permission = [
            "aoss:CreateCollectionItems",
            "aoss:DescribeCollectionItems",
            "aoss:UpdateCollectionItems"
          ]
        }
      ],
      Principal = concat(
        [var.bedrock_role_arn],
        var.additional_access_principals
      )
    }
  ])
}

# 2. OpenSearch Serverless Encryption Policy
resource "aws_opensearchserverless_security_policy" "kb_encryption" {
  name = var.kb_name
  type = "encryption"
  policy = jsonencode({
    Rules = [
      {
        Resource = [
          "collection/${var.kb_name}"
        ]
        ResourceType = "collection"
      }
    ],
    AWSOwnedKey = true
  })
}

# 3. OpenSearch Serverless Network Policy
resource "aws_opensearchserverless_security_policy" "kb_network" {
  name = var.kb_name
  type = "network"
  policy = jsonencode([
    {
      Rules = [
        {
          ResourceType = "collection"
          Resource = [
            "collection/${var.kb_name}"
          ]
        },
        {
          ResourceType = "dashboard"
          Resource = [
            "collection/${var.kb_name}"
          ]
        }
      ]
      AllowFromPublic = var.allow_public_access
    }
  ])
}

# 4. OpenSearch Serverless Collection
resource "aws_opensearchserverless_collection" "kb" {
  name = var.kb_name
  type = "VECTORSEARCH"
  
  depends_on = [
    aws_opensearchserverless_access_policy.kb_access,
    aws_opensearchserverless_security_policy.kb_encryption,
    aws_opensearchserverless_security_policy.kb_network
  ]
}

# 5. Wait for collection to be ready
resource "time_sleep" "wait_for_collection" {
  depends_on      = [aws_opensearchserverless_collection.kb]
  create_duration = "60s"
}

# NO opensearch_index resource here - let Bedrock create it!

# 6. IAM Role Policy for Bedrock
resource "aws_iam_role_policy" "bedrock_kb_access" {
  name = "AmazonBedrockOSSPolicyForKnowledgeBase_${var.kb_name}"
  role = var.bedrock_role_name
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "aoss:APIAccessAll",
          "aoss:BatchGetCollection",
          "aoss:BatchGetVpcEndpoint",
          "aoss:CreateAccessPolicy",
          "aoss:CreateCollection",
          "aoss:CreateSecurityPolicy",
          "aoss:CreateVpcEndpoint",
          "aoss:DeleteAccessPolicy",
          "aoss:DeleteCollection",
          "aoss:DeleteSecurityPolicy",
          "aoss:DeleteVpcEndpoint",
          "aoss:GetAccessPolicy",
          "aoss:GetAccountSettings",
          "aoss:GetPoliciesStats",
          "aoss:GetSecurityPolicy",
          "aoss:ListAccessPolicies",
          "aoss:ListCollections",
          "aoss:ListSecurityPolicies",
          "aoss:ListTagsForResource",
          "aoss:ListVpcEndpoints",
          "aoss:TagResource",
          "aoss:UntagResource",
          "aoss:UpdateAccessPolicy",
          "aoss:UpdateAccountSettings",
          "aoss:UpdateCollection",
          "aoss:UpdateSecurityPolicy",
          "aoss:UpdateVpcEndpoint"
        ]
        Resource = ["*"]
      },
      {
        Effect = "Allow"
        Action = [
          "aoss:CreateIndex",
          "aoss:DeleteIndex",
          "aoss:DescribeIndex",
          "aoss:ReadDocument",
          "aoss:UpdateIndex",
          "aoss:WriteDocument"
        ]
        Resource = ["${aws_opensearchserverless_collection.kb.arn}/index/${var.index_name}/*"]
      },
      {
        Effect = "Allow"
        Action = [
          "aoss:CreateCollectionItems",
          "aoss:DescribeCollectionItems",
          "aoss:UpdateCollectionItems"
        ]
        Resource = [aws_opensearchserverless_collection.kb.arn]
      }
    ]
  })
}

# 7. Wait for IAM consistency
resource "time_sleep" "iam_consistency_delay" {
  create_duration = "120s"
  depends_on      = [aws_iam_role_policy.bedrock_kb_access]
}

# 8. Bedrock Knowledge Base
resource "aws_bedrockagent_knowledge_base" "kb" {
  name     = var.kb_name
  role_arn = var.bedrock_role_arn
  
  knowledge_base_configuration {
    vector_knowledge_base_configuration {
      embedding_model_arn = var.embedding_model_arn
    }
    type = "VECTOR"
  }
  
  storage_configuration {
    type = "OPENSEARCH_SERVERLESS"
    opensearch_serverless_configuration {
      collection_arn    = aws_opensearchserverless_collection.kb.arn
      vector_index_name = var.index_name
      field_mapping {
        vector_field   = "bedrock-knowledge-base-default-vector"
        text_field     = "AMAZON_BEDROCK_TEXT_CHUNK"
        metadata_field = "AMAZON_BEDROCK_METADATA"
      }
    }
  }
  
  depends_on = [
    time_sleep.iam_consistency_delay,
    aws_iam_role_policy.bedrock_kb_access,
    time_sleep.wait_for_collection
  ]
}

# 9. Bedrock Data Source (S3)
resource "aws_bedrockagent_data_source" "kb" {
  knowledge_base_id = aws_bedrockagent_knowledge_base.kb.id
  name              = "${var.kb_name}-data-source"
  
  data_source_configuration {
    type = "S3"
    s3_configuration {
      bucket_arn = var.s3_bucket_arn
      inclusion_prefixes = var.s3_inclusion_prefixes
    }
  }
  
  data_deletion_policy = var.data_deletion_policy
  
  server_side_encryption_configuration {
    kms_key_arn = var.kms_key_arn
  }
}