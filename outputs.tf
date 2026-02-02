# root/outputs.tf
output "knowledge_base" {
  description = "Knowledge Base information"
  value = {
    id   = module.knowledge_base.knowledge_base_id
    arn  = module.knowledge_base.knowledge_base_arn
    name = module.knowledge_base.knowledge_base_name
  }
}

# output "data_source" {
#   description = "Data Source information"
#   value = {
#     id  = module.knowledge_base.data_source_id
#     arn = module.knowledge_base.data_source_arn
#   }
# }

output "opensearch" {
  description = "OpenSearch information"
  value = {
    collection_id       = module.knowledge_base.opensearch_collection_id
    collection_arn      = module.knowledge_base.opensearch_collection_arn
    collection_endpoint = module.knowledge_base.opensearch_collection_endpoint
  }
}

output "iam" {
  description = "IAM information"
  value = {
    role_arn = var.create_bedrock_role ? aws_iam_role.bedrock_kb_role[0].arn : var.bedrock_role_arn
    role_name = var.create_bedrock_role ? aws_iam_role.bedrock_kb_role[0].name : var.bedrock_role_name
    policy_name = module.knowledge_base.iam_policy_name
  }
}

output "s3" {
  description = "S3 information"
  value = {
    bucket_arn = var.create_s3_bucket ? aws_s3_bucket.kb_documents[0].arn : var.s3_bucket_arn
    bucket_name = var.create_s3_bucket ? aws_s3_bucket.kb_documents[0].id : split("::", var.s3_bucket_arn)[1]
  }
}

output "configuration" {
  description = "Configuration summary"
  value = module.knowledge_base.configuration_summary
}

output "urls" {
  description = "Useful URLs"
  value = {
    bedrock_console = "https://${var.aws_region}.console.aws.amazon.com/bedrock/home?region=${var.aws_region}#/knowledge-base/${module.knowledge_base.knowledge_base_id}"
    s3_console = var.create_s3_bucket ? "https://s3.console.aws.amazon.com/s3/buckets/${aws_s3_bucket.kb_documents[0].id}" : null
    opensearch_dashboard = "https://${module.knowledge_base.opensearch_collection_endpoint}/_dashboards/"
  }
}