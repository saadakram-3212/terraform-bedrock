# modules/knowledge-base/outputs.tf
output "opensearch_collection_id" {
  description = "OpenSearch Serverless collection ID"
  value       = aws_opensearchserverless_collection.kb.id
}

output "opensearch_collection_arn" {
  description = "OpenSearch Serverless collection ARN"
  value       = aws_opensearchserverless_collection.kb.arn
}

output "opensearch_collection_endpoint" {
  description = "OpenSearch Serverless collection endpoint"
  value       = aws_opensearchserverless_collection.kb.collection_endpoint
}

output "knowledge_base_id" {
  description = "Bedrock Knowledge Base ID"
  value       = aws_bedrockagent_knowledge_base.kb.id
}

output "knowledge_base_arn" {
  description = "Bedrock Knowledge Base ARN"
  value       = aws_bedrockagent_knowledge_base.kb.arn
}

output "knowledge_base_name" {
  description = "Bedrock Knowledge Base name"
  value       = aws_bedrockagent_knowledge_base.kb.name
}

output "data_source_id" {
  description = "Bedrock Data Source ID"
  value       = aws_bedrockagent_data_source.kb.id
}

# output "data_source_arn" {
#   description = "Bedrock Data Source ARN"
#   value       = aws_bedrockagent_data_source.kb.arn
# }

output "iam_policy_name" {
  description = "IAM policy name for Bedrock access"
  value       = aws_iam_role_policy.bedrock_kb_access.name
}

output "configuration_summary" {
  description = "Configuration summary"
  value = {
    knowledge_base_name = aws_bedrockagent_knowledge_base.kb.name
    opensearch_collection = aws_opensearchserverless_collection.kb.name
    opensearch_index = var.index_name
    embedding_model = var.embedding_model_arn
    s3_source = var.s3_bucket_arn
  }
}