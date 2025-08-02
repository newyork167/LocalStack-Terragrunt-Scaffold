include {
  path = find_in_parent_folders("environments/production/terragrunt.hcl")
}

terraform {
  source = "../../../modules//s3_notifications"
}

dependency "s3" {
  config_path = "../s3_buckets"
}

dependency "sqs" {
  config_path = "../sqs_queues"
}

inputs = {
  bucket1_id = dependency.s3.outputs.bucket1_name
  queue1_arn = dependency.sqs.outputs.queue1_arn
}
