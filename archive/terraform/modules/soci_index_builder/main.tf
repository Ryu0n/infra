resource "aws_cloudformation_stack" "soci_index_builder" {
  name         = var.soci_name
  template_url = "https://aws-quickstart.s3.us-east-1.amazonaws.com/cfn-ecr-aws-soci-index-builder/templates/SociIndexBuilder.yml"
  capabilities = ["CAPABILITY_IAM"]

  parameters = {
    "SociRepositoryImageTagFilters" = "${var.repository_name}:latest"
  }
}
