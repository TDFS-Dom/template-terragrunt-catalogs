locals {
  destination_bucket_name = "test-replicate"
}


module "s3_replication_cross_account_1" {
  source                        = "../"
  no_prefix_postfix_bucket_name = true
  master_prefix                 = "dev"
  aws_region                    = "ap-southeast-1"
  #assume_role    = "arn:aws:iam::111122223333:role/AWSAFTExecution"
  s3_bucket_name   = "example-replication-1"
  s3_sse_algorithm = "AES256"
  s3_force_destroy = true

  s3_tags = {
    env = "dev"
  }
  enable_replication             = true
  replication_destination_bucket = local.destination_bucket_name
  replication_configuration = {
    rules = [
      {
        id     = "everything-without-filters"
        status = "Enabled"

        delete_marker_replication = true

        destination = {
          account       = "830427153490"
          bucket        = "arn:aws:s3:::${local.destination_bucket_name}"
          storage_class = "STANDARD"

          access_control_translation = {
            owner = "Destination"
          }
        }
      },
    ]
  }
}

module "s3_replication_cross_account_2" {
  source        = "../"
  master_prefix = "dev"
  aws_region    = "ap-southeast-1"
  #assume_role    = "arn:aws:iam::111122223333:role/AWSAFTExecution"
  s3_bucket_name   = "example-replication-2"
  s3_force_destroy = true
  s3_tags = {
    env = "dev"
  }
  enable_replication             = true
  create_replication_role        = false
  replication_destination_bucket = local.destination_bucket_name
  replication_configuration = {
    role_arn = "arn:aws:iam::111122223333:role/example-replication-role"
    rules = [
      {
        id     = "everything-without-filters"
        status = "Enabled"

        delete_marker_replication = true

        destination = {
          account       = "111122224444"
          bucket        = "arn:aws:s3:::${local.destination_bucket_name}"
          storage_class = "STANDARD"

          access_control_translation = {
            owner = "Destination"
          }
        }
      },
      {
        id       = "something-with-kms-and-filter"
        status   = true
        priority = 10

        delete_marker_replication = false

        source_selection_criteria = {
          replica_modifications = {
            status = "Enabled"
          }
          sse_kms_encrypted_objects = {
            enabled = true
          }
        }

        filter = {
          prefix = "one"
          tags = {
            ReplicateMe = "Yes"
          }
        }

        destination = {
          bucket        = "arn:aws:s3:::${local.destination_bucket_name}"
          storage_class = "STANDARD"

          replica_kms_key_id = "arn:aws:kms:ap-southeast-1:111122224444:key/24a75bff-74fb-416d-aa84-7ddd85eced8d"
          account_id         = "111122224444"

          access_control_translation = {
            owner = "Destination"
          }

          replication_time = {
            status  = "Enabled"
            minutes = 15
          }

          metrics = {
            status  = "Enabled"
            minutes = 15
          }
        }
      },
    ]
  }
}
