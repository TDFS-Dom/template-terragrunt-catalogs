# Cognito User Pool Stack Configuration
# Environment: Non-Production
# Region: ap-southeast-1

# Read environment-specific variables
locals {
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars      = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  account_vars     = read_terragrunt_config(find_in_parent_folders("account.hcl"))

  # Extract out common variables for reuse
  env               = local.environment_vars.locals
  aws_region        = local.region_vars.locals.aws_region
  assume_role       = local.account_vars.locals.assume_role
  sub_env           = "dev"
  account_id        = local.account_vars.locals.aws_account_id
  account_name      = local.account_vars.locals.account_name
  ac_cluster_name   = "${local.env.master_prefix}-${local.sub_env}-ac"
  saas_acm_certificate   = "arn:aws:acm:ap-southeast-1:904233129339:certificate/37d5db40-5393-43e9-a93b-f42ec596ec38"
  saas_domain_name       = "nonprod.cardoctor.com.vn"
  saas_dns_zone_id       = "Z053853922KBPEE4BP0WJ"
  ac_acm_certificate   = "arn:aws:acm:us-east-1:904233129339:certificate/12e41530-0ed4-4521-81eb-5c60ce6d6c09"
  ac_domain_name       = "nonprod.aggregatoricapaci.com"
  ac_dns_zone_id       = "Z042452817NL87T068AUS"
  ac_acm_certificate_arn = "arn:aws:acm:us-east-1:904233129339:certificate/12e41530-0ed4-4521-81eb-5c60ce6d6c09"
  saas_acm_certificate_arn = "arn:aws:acm:us-east-1:904233129339:certificate/318e3747-13fa-4bab-a737-de378960872c"
}


// unit "dynamodb" {
//   path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-dynamodb"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/dynamodb"
  
//   values = {
//     # Global DynamoDB configuration
//     create_dynamodb = true
//     master_prefix   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}"
//     aws_region      = local.aws_region
//     assume_role     = local.assume_role
//     tags            = local.env.tags
    
//     # Multiple DynamoDB tables configuration - Cost Optimized for Dev
//     dynamodb_tables = {
//       # Device table - Mobile device and notification management
//       "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-device-token" = {
//         billing_mode = "PAY_PER_REQUEST"  # Cost-effective for dev environment
//         hash_key     = "device_id"
//         attributes = [
//           {
//             name = "device_id"
//             type = "S"
//           }
//         ]
//         global_secondary_indexes = []  # No secondary indexes needed
//         stream_enabled          = false  # Cost optimization for dev
//         point_in_time_recovery  = false # Cost optimization for dev
//         server_side_encryption = {
//           enabled = true               # Use default encryption for cost savings
//         }
//         table_class = "STANDARD"
//         tags = local.env.tags
//       }
//     }
//   }
// }

################################################################################################################  
########################################## MSK (DEV)##########################################################
################################################################################################################



################################################################################################################
########################################## SNS SQS (DEV AC)####################################################
################################################################################################################

// unit "sqs" {
//   path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sqs"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/sqs"
  
//   values = {
//     # Multiple SQS queues configuration
//     queues = {
//       purchase-request-subscription-to-bpm = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-purchase-request-subscription-to-bpm"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-purchase-request-topic"
//         ]
//         tags = local.env.tags
//       }
//       purchase-request-candidate-subscription-to-vendor = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-purchase-request-candidate-subscription-to-vendor"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-purchase-request-candidate-topic"
//         ]
//         tags = local.env.tags
//       }
//       sales-order-subscription-to-bpm = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sales-order-subscription-to-bpm"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sales-order-topic"
//         ]
//         tags = local.env.tags
//       }
//       sales-order-subscription-to-garage = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sales-order-subscription-to-garage"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sales-order-topic"
//         ]
//         tags = local.env.tags
//       }
//       order-stage-update-subscription-to-garage = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-stage-update-subscription-to-garage"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-stage-update-topic"
//         ]
//         tags = local.env.tags
//       }
//       order-stage-update-subscription-to-bpm = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-stage-update-subscription-to-bpm"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-stage-update-topic"
//         ]
//         tags = local.env.tags
//       }
//       order-stage-update-subscription-to-vendor = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-stage-update-subscription-to-vendor"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-stage-update-topic"
//         ]
//         tags = local.env.tags
//       }
//       order-close-subscription = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-close-subscription"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-close-topic"
//         ]
//         tags = local.env.tags
//       }
//       gf-simple-notification-subscription = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-gf-simple-notification-subscription"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-gf-simple-notification-topic"
//         ]
//         tags = local.env.tags
//       }
//       mf-simple-notification-subscription = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-mf-simple-notification-subscription"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-mf-simple-notification-topic"
//         ]
//         tags = local.env.tags
//       }
//       cp-notihub-bpm-subscription = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cp-notihub-bpm-subscription"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cp-notihub-bpm-topic"
//         ]
//         tags = local.env.tags
//       }
//       cp-notihub-ecommerce-subscription = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cp-notihub-ecommerce-subscription"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cp-notihub-ecommerce-topic"
//         ]
//         tags = local.env.tags
//       }
//       quotation-ask-subscription = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-subscription"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-topic"
//         ]
//         tags = local.env.tags
//       }
//       quotation-ask-candidate-subscription = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-candidate-subscription"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-candidate-topic"
//         ]
//         tags = local.env.tags
//       }
//       quotation-ask-update-subscription-to-garage = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-update-subscription-to-garage"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-update-topic"
//         ]
//         tags = local.env.tags
//       }
//       quotation-ask-update-subscription-to-vendor = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-update-subscription-to-vendor"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 60     # 1 minute
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-update-topic"
//         ]
//         tags = local.env.tags
//       }
//       quotation-bid-subscription = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-bid-subscription"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 30     # 30 seconds for alerts
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
        
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-bid-topic"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-bid-subscription-to-bpm = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-bid-subscription-to-bpm"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 120    # 2 minutes for events
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
        
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-bid-topic"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-bid-subscription-to-garage = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-bid-subscription-to-garage"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 120    # 2 minutes for events
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
        
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-bid-topic"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-pricing-subscription-to-garage = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-subscription-to-garage"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 120    # 2 minutes for events
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
        
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-topic"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-pricing-subscription-to-bpm = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-subscription-to-bpm"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 120    # 2 minutes for events
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
        
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-topic"
//         ]
        
//         tags = local.env.tags
        
//       }
//       quotation-pricing-subscription-to-vendor = { 
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-subscription-to-vendor"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 120    # 2 minutes for events
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
        
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-topic"
//         ]
        
//         tags = local.env.tags

//       }
//       quotation-close-subscription-to-garage = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-close-subscription-to-garage"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 120    # 2 minutes for events
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
        
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-close-topic"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-close-subscription-to-bpm = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-close-subscription-to-bpm"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 120    # 2 minutes for events
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
        
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-close-topic"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-close-subscription-to-vendor = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-close-subscription-to-vendor"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 120    # 2 minutes for events
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
        
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-close-topic"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-pricing-structure-subscription-to-vendor = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-structure-subscription-to-vendor"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 120    # 2 minutes for events
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
        
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-structure-topic"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-pricing-structure-subscription-to-express = {
//         name                      = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-structure-subscription-to-express"
//         delay_seconds             = 0
//         max_message_size          = 262144
//         message_retention_seconds = 345600  # 4 days
//         receive_wait_time_seconds = 10      # Long polling
//         visibility_timeout_seconds = 120    # 2 minutes for events
        
//         # Dead letter queue configuration
//         dead_letter_queue = null
        
//         # Auto-generate SNS access policy for this queue
//         allow_sns_topics = [
//           "arn:aws:sns:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-structure-topic"
//         ]
        
//         tags = local.env.tags
//       }
//     }
    
//     tags = local.env.tags
//   }
// }

// unit "sns" {
//   path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sns"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/sns"
  
//   values = {
//     # Multiple SNS topics configuration
//     sqs_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sqs"
//     topics = {
//       purchase-request-topic = {  
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-purchase-request-topic"
//         display_name = "AC Purchase Request Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-purchase-request-subscription-to-bpm"
//             raw_message_delivery = true
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-purchase-request-subscription-to-bpm"
//         ]
        
//         tags = local.env.tags
//       }
//       purchase-request-candidate-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-purchase-request-candidate-topic"
//         display_name = "AC Purchase Request Candidate Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-purchase-request-candidate-subscription-to-vendor"
//             raw_message_delivery = true
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-purchase-request-candidate-subscription-to-vendor"
//         ]
        
//         tags = local.env.tags
//       }
//       sales-order-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sales-order-topic"
//         display_name = "AC Sales Order Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sales-order-subscription-to-bpm"
//             raw_message_delivery = true
//           },
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sales-order-subscription-to-garage"
//             raw_message_delivery = true
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sales-order-subscription-to-bpm",
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sales-order-subscription-to-garage"
//         ]
        
//         tags = local.env.tags
//       }
//       order-stage-update-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-stage-update-topic"
//         display_name = "AC Order Stage Update Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-stage-update-subscription-to-garage"
//             raw_message_delivery = true
//           },
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-stage-update-subscription-to-vendor"
//             raw_message_delivery = true
//           },
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-stage-update-subscription-to-bpm"
//             raw_message_delivery = true
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-stage-update-subscription-to-bpm",
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-stage-update-subscription-to-vendor",
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-stage-update-subscription-to-garage"
//         ]
        
//         tags = local.env.tags
//       }
//       order-close-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-close-topic"
//         display_name = "AC Order Close Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-close-subscription"
//             raw_message_delivery = true
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-order-close-subscription"
//         ]
        
//         tags = local.env.tags
//       }
//       gf-simple-notification-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-gf-simple-notification-topic"
//         display_name = "AC GF Simple Notification Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-gf-simple-notification-subscription"
//             raw_message_delivery = true
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-gf-simple-notification-subscription"
//         ]
        
//         tags = local.env.tags
//       }
//       mf-simple-notification-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-mf-simple-notification-topic"
//         display_name = "AC MF Simple Notification Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-mf-simple-notification-subscription"
//             raw_message_delivery = true
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-mf-simple-notification-subscription"
//         ]
        
//         tags = local.env.tags
//       }
//       cp-notihub-bpm-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cp-notihub-bpm-topic"
//         display_name = "AC CP Notihub BPM Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cp-notihub-bpm-subscription"
//             raw_message_delivery = true
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cp-notihub-bpm-subscription"
//         ]
        
//         tags = local.env.tags
//       }
//       cp-notihub-ecommerce-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cp-notihub-ecommerce-topic"
//         display_name = "AC CP Notihub Ecommerce Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cp-notihub-ecommerce-subscription"
//             raw_message_delivery = true
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cp-notihub-ecommerce-subscription"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-ask-candidate-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-candidate-topic"
//         display_name = "AC Quotation Ask Candidate Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-candidate-subscription"
//             raw_message_delivery = true
//             filter_policy = null
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-candidate-subscription"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-ask-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-topic"
//         display_name = "AC Quotation Ask Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-subscription"
//             raw_message_delivery = true
//             filter_policy = null
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-subscription"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-ask-update-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-update-topic"
//         display_name = "AC Quotation Ask Update Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-update-subscription-to-garage"
//             raw_message_delivery = true
//             filter_policy = null
//           },
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-update-subscription-to-vendor"
//             raw_message_delivery = true
//             filter_policy = null
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-update-subscription-to-garage",
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-ask-update-subscription-to-vendor"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-bid-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-bid-topic"
//         display_name = "AC Quotation Bid Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-bid-subscription-to-garage"
//             raw_message_delivery = true
//             filter_policy = null
//           },
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-bid-subscription-to-bpm"
//             raw_message_delivery = true
//             filter_policy = null
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-bid-subscription-to-garage",
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-bid-subscription-to-bpm"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-pricing-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-topic"
//         display_name = "AC Quotation Pricing Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-subscription-to-garage"
//             raw_message_delivery = true
//             filter_policy = null
//           },
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-subscription-to-bpm"
//             raw_message_delivery = true
//             filter_policy = null
//           },
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-subscription-to-vendor"
//             raw_message_delivery = true
//             filter_policy = null
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-subscription-to-garage",
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-subscription-to-bpm",
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-subscription-to-vendor"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-close-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-close-topic"
//         display_name = "AC Quotation close Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-close-subscription-to-garage"
//             raw_message_delivery = true
//             filter_policy = null
//           },
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-close-subscription-to-bpm"
//             raw_message_delivery = true
//             filter_policy = null
//           },
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-close-subscription-to-vendor"
//             raw_message_delivery = true
//             filter_policy = null
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-close-subscription-to-garage",
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-close-subscription-to-bpm",
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-close-subscription-to-vendor"
//         ]
        
//         tags = local.env.tags
//       }
//       quotation-pricing-structure-topic = {
//         name         = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-structure-topic"
//         display_name = "AC quotation-pricing-structure Topic"
        
//         # Configure SQS subscriptions using constructed ARNs
//         subscriptions = [
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-structure-subscription-to-vendor"
//             raw_message_delivery = true
//             filter_policy = null
//           },
//           {
//             protocol = "sqs"
//             endpoint = "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-structure-subscription-to-express"
//             raw_message_delivery = true
//             filter_policy = null
//           }
//         ]
        
//         # Auto-generate SQS access policy for this topic
//         allow_sqs_queues = [
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-structure-subscription-to-express",
//           "arn:aws:sqs:${local.aws_region}:${local.account_id}:${local.env.master_prefix}-${local.sub_env}-${local.env.project}-quotation-pricing-structure-subscription-to-vendor",
//         ]
        
//         tags = local.env.tags
//       }
//     }
//     tags = local.env.tags
//   }
// }

################################################################################################################
########################################## Cognito (DEV AC)####################################################
################################################################################################################

unit "cognito" {
  // source = "git::git@github.com:softwareOneHN/terragrunt-catalogs.git//units/cognito-user-pool"
  source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/cognito"
  path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cognito"

  values = {
    vpc_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-vpc"
    user_pools = {
      "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-garage" = {
        username_attributes      = ["phone_number"]
        auto_verified_attributes = ["phone_number"]
        custom_attributes        = ["tenant_id", "tenant_type", "regions", "sub_domain", "status", "role","source_system"]
        
        # Enable custom authentication challenge Lambda triggers
        lambda_triggers = {
          define_auth_challenge          = true
          create_auth_challenge          = true
          verify_auth_challenge_response = true
        }
      }
      "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-vendor" = {
        username_attributes      = ["phone_number"]
        auto_verified_attributes = ["phone_number"]
        custom_attributes        = ["tenant_id", "tenant_type", "regions", "sub_domain", "status", "role","source_system"]
        
        # Enable custom authentication challenge Lambda triggers
        lambda_triggers = {
          define_auth_challenge          = true
          create_auth_challenge          = true
          verify_auth_challenge_response = true
        }
      }
      "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cop" = {
        username_attributes      = ["email"]
        auto_verified_attributes = ["email"]
        custom_attributes        = ["regions", "status", "role","source_system"]
        
        # Enable custom authentication challenge Lambda triggers
        lambda_triggers = {
          define_auth_challenge          = true
          create_auth_challenge          = true
          verify_auth_challenge_response = true
        }
      }
      "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-driver" = {
        username_attributes      = ["phone_number"]
        auto_verified_attributes = ["phone_number"]
        custom_attributes        = ["source_system"]
        
        # Enable custom authentication challenge Lambda triggers
        lambda_triggers = {
          define_auth_challenge          = true
          create_auth_challenge          = true
          verify_auth_challenge_response = true
        }
      }
    }
    
    # Enable Lambda Triggers
    enable_lambda_triggers = true
    
    # Lambda Configuration - VPC from dependency
    lambda_config = {
      # VPC Configuration - will be populated from VPC dependency outputs
      # vpc_subnet_ids will be set to dependency.vpc.outputs.private_subnets automatically
      # vpc_security_group_ids will be auto-created
      
      # Runtime configuration
      runtime     = "python3.9"
      timeout     = 30
      memory_size = 256
      
      # Code deployment - Optional S3 configuration
      # Leave source_code_bucket empty to deploy via other methods (local files, CI/CD, etc.)
      source_code_bucket     = null  # Set to S3 bucket name when ready
      source_code_key_prefix = "cognito-triggers/"
      
      # Environment variables for all Lambda functions
      environment_variables = {
        ENVIRONMENT = "dev"
        LOG_LEVEL   = "INFO"
        PROJECT     = local.env.project
      }
      
      # CloudWatch logs retention
      log_retention_in_days = 7  # Short retention for dev environment
      
      # Function naming
      function_name_prefix = "${local.env.master_prefix}-${local.sub_env}-cognito"
    }
    
    # Security Group Auto-creation Configuration (optional)
    create_lambda_security_group = true
    lambda_security_group_name_prefix = "${local.env.master_prefix}-${local.sub_env}-cognito-lambda"
    
    # Custom configuration for specific triggers
    lambda_trigger_configs = {
      define_auth_challenge = {
        handler              = "define_auth_challenge.lambda_handler"
        source_code_filename = "define_auth_challenge.zip"
        description          = "Defines the authentication challenge flow for custom auth"
        environment_variables = {
          CHALLENGE_TYPE = "CUSTOM_CHALLENGE"
          MAX_ATTEMPTS   = "3"
        }
      }
      create_auth_challenge = {
        handler              = "create_auth_challenge.lambda_handler"
        source_code_filename = "create_auth_challenge.zip"
        description          = "Creates custom authentication challenges"
        environment_variables = {
          CHALLENGE_FORMAT = "OTP"
          CHALLENGE_LENGTH = "6"
        }
      }
      verify_auth_challenge_response = {
        handler              = "verify_auth_challenge_response.lambda_handler"
        source_code_filename = "verify_auth_challenge_response.zip"
        description          = "Verifies the response to custom authentication challenges"
        environment_variables = {
          VERIFICATION_METHOD = "OTP"
          TOLERANCE_SECONDS   = "300"
        }
      }
    }
    
    cognito_sms_role_name    = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cognito-sms-role"
    secret_key_patterns = {
      garage = {
        user_pool_id  = "AWS_COGNITO_{TYPE}_USER_POOL_ID"
        client_id     = "AWS_COGNITO_{TYPE}_CLIENT_ID"
        client_secret = "AWS_COGNITO_{TYPE}_CLIENT_SECRET"
      }
      vendor = {
        user_pool_id  = "AWS_COGNITO_{TYPE}_USER_POOL_ID"
        client_id     = "AWS_COGNITO_{TYPE}_CLIENT_ID"
        client_secret = "AWS_COGNITO_{TYPE}_CLIENT_SECRET"
      }
      cop = {
        user_pool_id  = "AWS_COGNITO_{TYPE}_USER_POOL_ID"
        client_id     = "AWS_COGNITO_{TYPE}_CLIENT_ID"
        client_secret = "AWS_COGNITO_{TYPE}_CLIENT_SECRET"
      }
      driver = {
        user_pool_id  = "AWS_COGNITO_{TYPE}_USER_POOL_ID"
        client_id     = "AWS_COGNITO_{TYPE}_CLIENT_ID"
        client_secret = "AWS_COGNITO_{TYPE}_CLIENT_SECRET"
      }
    }
    tags = local.env.tags
    secrets_manager_name = "${local.env.master_prefix}/${local.sub_env}/non-saas-app/cognito/credential"
  }
}
      
################################################################################################################
##################################### LOAD BALANCER (DEV)##################################################
################################################################################################################


// unit "nlb" {
//   path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-nlb"
//   source = "../../../../catalogs/units/nlb"

//   values = {
//     name    = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-nlb"
//     vpc_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-vpc"
//     alb_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-alb"
//   }
// } 

################################################################################################################
########################################## SG (DEV AC)########################################################
################################################################################################################



// unit "share-sg" {
//   path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sg-share"
//   source = "../../../../catalogs/units/sg/share"

//   values = {
//     name = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sg"
//     vpc_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-vpc"
//     eks_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-eks-cluster"
//     rds_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-rds"
//     name = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sg"
//   }
// }

// unit "rds-sg" {
//   path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sg-rds"
//   source = "../../../../catalogs/units/sg/rds"
//   values = {
//     name = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sg-rds"
//     vpc_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-vpc"
//     rds_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-rds"
//     eks_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-eks-cluster"
//     name = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sg-db"
//   }
// }

################################################################################################################
########################################## Storage (DEV AC)########################################################
################################################################################################################


// unit "s3-storage" {
//   path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-s3-storage"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/s3"
  
//   values = {
//     # Multiple S3 buckets configuration
//     s3_buckets = {
//       # First bucket: private-internal-nonprod-dev-fileupload-storage
//       "private-internal-fileupload-storage" = {
//         bucket_name         = "private-internal-nonprod-${local.sub_env}-fileupload-storage"
//         force_destroy       = true
//         object_lock_enabled = false
//         versioning = {
//           status     = false
//           mfa_delete = false
//         }
//         kms_key_arn         = null  # Use AWS managed S3 KMS key
//         sse_algorithm       = "AES256"
//         cors_rule = []
//         policy = jsonencode({
//           Version = "2012-10-17"
//           Statement = [
//             {
//               Sid    = "AllowAccountAccess"
//               Effect = "Allow"
//               Principal = {
//                 "AWS": [
//                   "arn:aws:iam::${local.account_id}:role/nonprod-swohn-saas-karpenter-eks-node-group",
//                   "arn:aws:iam::${local.account_id}:role/nonprod-swohn-karpenter-eks-node-group"
//                 ]
//               }
//               Action = [
//                 "s3:GetObject",
//                 "s3:PutObject",
//                 "s3:DeleteObject",
//                 "s3:GetObjectVersion",
//                 "s3:PutObjectAcl",
//                 "s3:GetObjectAcl",
//                 "s3:PutObjectTagging",
//                 "s3:GetObjectTagging",
//                 "s3:ListBucket",
//                 "s3:GetBucketLocation",
//                 "s3:GetBucketVersioning",
//                 "s3:ListBucketVersions",
//                 "s3:ListBucketMultipartUploads",
//                 "s3:AbortMultipartUpload",
//                 "s3:ListMultipartUploadParts"
//               ]
//               Resource = [
//                 "arn:aws:s3:::private-internal-nonprod-${local.sub_env}-fileupload-storage/*",
//                 "arn:aws:s3:::private-internal-nonprod-${local.sub_env}-fileupload-storage"
//               ]
//             }
//           ]
//         })
//         encrypted_uploads_only = true
//         tags = merge(local.env.tags, {
//           Purpose = "File Upload Storage"
//           Environment = local.sub_env
//         })
//       }
//     }    
//     # Global configuration
//     create_s3                     = true
//     no_prefix_postfix_bucket_name = true
//     master_prefix                 = local.env.master_prefix
//     aws_region                    = local.aws_region
//     assume_role                   = local.assume_role
//     tags                          = local.env.tags
//   }
// }

// unit "rds" {
//   path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-rds"
//   source = "../../../../catalogs/units/rds"
//   values = {
//     vpc_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-vpc"
//     kms_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-kms"
//     eks_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-eks-cluster"
//     rds_sg_config_path = "../${local.env.master_prefix}-${local.sub_env}-${local.env.project}-sg-rds"
//     db_instance_identifier = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-rds"
//   }
// }

// unit "rds-db" {
//   path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-rds-db"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/rds"
//   values = {
//     vpc_config_path = "../../../${local.env.master_prefix}-${local.env.project}-vpc"
//     kms_config_path = "../../../${local.env.master_prefix}-${local.env.project}-kms"
//     db_instance_identifier = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-rds"
//     db_name = "${local.env.master_prefix}_${local.sub_env}_${local.env.project}"
//     instance_class = "db.t4g.medium"
//   }
// }

// unit "redis" {
//   path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-redis"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/redis"
//   values = {
//     name = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-redis"
//     vpc_config_path = "../../../${local.env.master_prefix}-${local.env.project}-vpc"
//     rds_sg_config_path = "../../../${local.env.master_prefix}-${local.env.project}-sg-rds"
//     kms_config_path = "../../../${local.env.master_prefix}-${local.env.project}-kms"
//     eks_config_path = "../../../${local.env.master_prefix}-${local.env.project}-eks-cluster"

//     values = {
//       name = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-redis"
//     }
//   }
// }

// unit "s3-be-init-be" {
//   path   = "${local.env.master_prefix}-${local.env.project}-s3-be"
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/s3"
//   values = {
//     kms_config_path = "../../${local.env.master_prefix}-${local.env.project}-kms"
//     s3_bucket_name = "${local.env.master_prefix}-${local.env.project}-s3-init-be"
//     create_s3 = true
//   }
// }

################################################################################################################
########################################## CLOUDFRONT (DEV)####################################################
################################################################################################################

// unit "cloudfront" {
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/cloudfront"
//   path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cloudfront"

//   values = {
//     cloudfront_name           = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cop"
//     create_s3_bucket         = true
//     s3_bucket_name           = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cop"
//     enabled                  = true
//     is_ipv6_enabled          = true
//     default_root_object      = "index.html"
//     price_class              = "PriceClass_All"
//     aliases                  = ["cop-${local.sub_env}.${local.ac_domain_name}"]
//     create_route53_records   = true
//     route53_zone_id          = local.ac_dns_zone_id
//     custom_s3_policy         = [
//       {
//         Sid    = "Allow Jenkins Action to Object"
//         Effect = "Allow"
//         Principal = {
//           AWS = "arn:aws:iam::634470980732:role/jenkins-access-role"
//         }
//         Action   = "s3:*"
//         Resource = [
//           "arn:aws:s3:::${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cop",
//           "arn:aws:s3:::${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cop/*"
//         ]
//       }
//     ]    

//     # SSL Configuration
//     cloudfront_default_certificate = false
//     acm_certificate_arn           = "arn:aws:acm:us-east-1:904233129339:certificate/12e41530-0ed4-4521-81eb-5c60ce6d6c09"
//     ssl_support_method            = "sni-only"
//     minimum_protocol_version      = "TLSv1.2_2021"
    
//     # Cache Configuration
//     viewer_protocol_policy = "redirect-to-https"
//     compress              = true
    
//     # Disable caching
//     cache_policy_id       = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"  # CachingDisabled
//     origin_request_policy_id = "88a5eaf4-2fd4-4709-b370-b4c650ea3fcf"  # CORS-S3Origin
    
//     # TTL settings for disabled caching
//     default_ttl = 0
//     max_ttl     = 0
//     min_ttl     = 0
    
//     # Custom Origin (if not using S3)
//     origin_domain_name    = null
//     custom_origin_config  = null
    
//     # Logging
//     logging_config = null
    
//     # WAF
//     web_acl_id = null
    
//     # Ordered Cache Behaviors
//     ordered_cache_behaviors = []
    
//     # Function Associations
//     function_associations        = []
//     lambda_function_associations = []
    
//     # Custom Error Pages
//     custom_error_responses = [
//       {
//         error_code            = 404
//         response_code         = 200
//         response_page_path    = "/index.html"
//         error_caching_min_ttl = 300
//       },
//       {
//         error_code            = 403
//         response_code         = 200
//         response_page_path    = "/index.html"
//         error_caching_min_ttl = 300
//       }
//     ]
    
//     # Geo Restriction
//     geo_restriction_type      = "none"
//     geo_restriction_locations = []
    
//     tags = local.env.tags
//   }
// }

// unit "cloudfront-vendor-portal" {
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/cloudfront"
//   path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-cloudfront-vendor-portal"

//   values = {
//     cloudfront_name           = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-vendor-portal"
//     create_s3_bucket         = true
//     s3_bucket_name           = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-vendor-portal"
//     enabled                  = true
//     is_ipv6_enabled          = true
//     default_root_object      = "index.html"
//     price_class              = "PriceClass_All"
//     aliases                  = ["vendor-${local.sub_env}.${local.saas_domain_name}"]
//     create_route53_records   = true
//     route53_zone_id          = local.saas_dns_zone_id
//     custom_s3_policy         = [
//       {
//         Sid    = "Allow Jenkins Action to Object"
//         Effect = "Allow"
//         Principal = {
//           AWS = "arn:aws:iam::634470980732:role/jenkins-access-role"
//         }
//         Action   = "s3:*"
//         Resource = [
//           "arn:aws:s3:::${local.env.master_prefix}-${local.sub_env}-${local.env.project}-vendor-portal",
//           "arn:aws:s3:::${local.env.master_prefix}-${local.sub_env}-${local.env.project}-vendor-portal/*"
//         ]
//       }
//     ]    
    
//     # SSL Configuration
//     cloudfront_default_certificate = false
//     acm_certificate_arn           = local.saas_acm_certificate_arn
//     ssl_support_method            = "sni-only"
//     minimum_protocol_version      = "TLSv1.2_2021"
    
//     # Cache Configuration
//     viewer_protocol_policy = "redirect-to-https"
//     compress              = true
    
//     # Disable caching
//     cache_policy_id       = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"  # CachingDisabled
//     origin_request_policy_id = "88a5eaf4-2fd4-4709-b370-b4c650ea3fcf"  # CORS-S3Origin
    
//     # TTL settings for disabled caching
//     default_ttl = 0
//     max_ttl     = 0
//     min_ttl     = 0
    
//     # Custom Origin (if not using S3)
//     origin_domain_name    = null
//     custom_origin_config  = null
    
//     # Logging
//     logging_config = null
    
//     # WAF
//     web_acl_id = null
    
//     # Ordered Cache Behaviors
//     ordered_cache_behaviors = []
    
//     # Function Associations
//     function_associations        = []
//     lambda_function_associations = []
    
//     # Custom Error Pages
//     custom_error_responses = [
//       {
//         error_code            = 404
//         response_code         = 200
//         response_page_path    = "/index.html"
//         error_caching_min_ttl = 300
//       },
//       {
//         error_code            = 403
//         response_code         = 200
//         response_page_path    = "/index.html"
//         error_caching_min_ttl = 300
//       }
//     ]
    
//     # Geo Restriction
//     geo_restriction_type      = "none"
//     geo_restriction_locations = []
    
//     tags = local.env.tags
//   }
// }

// unit "cloudfront-filesupload" {
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/cloudfront"
//   path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-filesupload-cloudfront"

//   values = {
//     cloudfront_name           = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-filesupload"
//     create_s3_bucket         = true
//     s3_bucket_name           = "public-${local.env.master_prefix}-${local.sub_env}-filesupload"
//     enabled                  = true
//     is_ipv6_enabled          = true
//     default_root_object      = "index.html"
//     price_class              = "PriceClass_All"
//     aliases                  = ["public-${local.env.master_prefix}-${local.sub_env}-filesupload.${local.saas_domain_name}"]
//     create_route53_records   = true
//     route53_zone_id          = local.saas_dns_zone_id
//     custom_s3_policy         = [
//       {
//         Sid    = "Allow Jenkins Action to Object"
//         Effect = "Allow"
//         Principal = {
//           AWS = [
//             "arn:aws:iam::634470980732:role/jenkins-access-role",
//             "arn:aws:iam::${local.account_id}:role/nonprod-swohn-saas-karpenter-eks-node-group",
//             "arn:aws:iam::${local.account_id}:role/nonprod-swohn-karpenter-eks-node-group"
//           ]
//         }
//         Action   = [
//           "s3:GetObject",
//           "s3:PutObject",
//           "s3:DeleteObject",
//           "s3:GetObjectVersion",
//           "s3:PutObjectAcl",
//           "s3:GetObjectAcl",
//           "s3:PutObjectTagging",
//           "s3:GetObjectTagging",
//           "s3:ListBucket",
//           "s3:GetBucketLocation",
//           "s3:GetBucketVersioning",
//           "s3:ListBucketVersions",
//           "s3:ListBucketMultipartUploads",
//           "s3:AbortMultipartUpload",
//           "s3:ListMultipartUploadParts",
//           "s3:GetBucketLocation",
//           "s3:GetObjectTagging"
//         ]
//         Resource = [
//           "arn:aws:s3:::public-${local.env.master_prefix}-${local.sub_env}-filesupload",
//           "arn:aws:s3:::public-${local.env.master_prefix}-${local.sub_env}-filesupload/*"
//         ]
//       }
//     ]    

//     # SSL Configuration
//     cloudfront_default_certificate = false
//     acm_certificate_arn           = local.saas_acm_certificate_arn
//     ssl_support_method            = "sni-only"
//     minimum_protocol_version      = "TLSv1.2_2021"
    
//     # Cache Configuration
//     viewer_protocol_policy = "redirect-to-https"
//     compress              = true
    
//     # Disable caching
//     cache_policy_id       = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"  # CachingDisabled
//     origin_request_policy_id = "88a5eaf4-2fd4-4709-b370-b4c650ea3fcf"  # CORS-S3Origin
    
//     # TTL settings for disabled caching
//     default_ttl = 0
//     max_ttl     = 0
//     min_ttl     = 0
    
//     # Custom Origin (if not using S3)
//     origin_domain_name    = null
//     custom_origin_config  = null
    
//     # Logging
//     logging_config = null
    
//     # WAF
//     web_acl_id = null
    
//     # Ordered Cache Behaviors
//     ordered_cache_behaviors = []
    
//     # Function Associations
//     function_associations        = []
//     lambda_function_associations = []
    
//     # Custom Error Pages
//     custom_error_responses = []
    
//     # Geo Restriction
//     geo_restriction_type      = "none"
//     geo_restriction_locations = []
    
//     tags = local.env.tags
//   }
// }


// unit "cloudfront-express" {
//   source = "git::https://github.com/softwareOneHN/terragrunt-catalogs.git//catalogs/units/cloudfront"
//   path   = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-express-cloudfront"

//   values = {
//     cloudfront_name           = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-express-portal"
//     create_s3_bucket         = true
//     s3_bucket_name           = "${local.env.master_prefix}-${local.sub_env}-${local.env.project}-express-portal"
//     enabled                  = true
//     is_ipv6_enabled          = true
//     default_root_object      = "index.html"
//     price_class              = "PriceClass_All"
//     aliases                  = ["express-${local.sub_env}.${local.saas_domain_name}"]
//     create_route53_records   = true
//     route53_zone_id          = local.saas_dns_zone_id
//     custom_s3_policy         = [
//       {
//         Sid    = "Allow Jenkins Action to Object"
//         Effect = "Allow"
//         Principal = {
//           AWS = [
//             "arn:aws:iam::634470980732:role/jenkins-access-role",
//           ]
//         }
//         Action   = [
//           "s3:GetObject",
//           "s3:PutObject",
//           "s3:DeleteObject",
//           "s3:GetObjectVersion",
//           "s3:PutObjectAcl",
//           "s3:GetObjectAcl",
//           "s3:PutObjectTagging",
//           "s3:GetObjectTagging",
//           "s3:ListBucket",
//           "s3:GetBucketLocation",
//           "s3:GetBucketVersioning",
//           "s3:ListBucketVersions",
//           "s3:ListBucketMultipartUploads",
//           "s3:AbortMultipartUpload",
//           "s3:ListMultipartUploadParts",
//           "s3:GetBucketLocation",
//           "s3:GetObjectTagging"
//         ]
//         Resource = [
//           "arn:aws:s3:::${local.env.master_prefix}-${local.sub_env}-${local.env.project}-express-portal",
//           "arn:aws:s3:::${local.env.master_prefix}-${local.sub_env}-${local.env.project}-express-portal/*"
//         ]
//       }
//     ]    

//     # SSL Configuration
//     cloudfront_default_certificate = false
//     acm_certificate_arn           = local.saas_acm_certificate_arn
//     ssl_support_method            = "sni-only"
//     minimum_protocol_version      = "TLSv1.2_2021"
    
//     # Cache Configuration
//     viewer_protocol_policy = "redirect-to-https"
//     compress              = true
//     custom_error_responses = [
//       {
//         error_code            = 404
//         response_code         = 200
//         response_page_path    = "/index.html"
//         error_caching_min_ttl = 300
//       },
//       {
//         error_code            = 403
//         response_code         = 200
//         response_page_path    = "/index.html"
//         error_caching_min_ttl = 300
//       }
//     ]
//     # Disable caching
//     cache_policy_id       = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"  # CachingDisabled
//     origin_request_policy_id = "88a5eaf4-2fd4-4709-b370-b4c650ea3fcf"  # CORS-S3Origin
    
//     # TTL settings for disabled caching
//     default_ttl = 0
//     max_ttl     = 0
//     min_ttl     = 0
    
//     # Custom Origin (if not using S3)
//     origin_domain_name    = null
//     custom_origin_config  = null
    
//     # Logging
//     logging_config = null
    
//     # WAF
//     web_acl_id = null
    
//     # Ordered Cache Behaviors
//     ordered_cache_behaviors = []
    
//     # Function Associations
//     function_associations        = []
//     lambda_function_associations = []
    
//     # Geo Restriction
//     geo_restriction_type      = "none"
//     geo_restriction_locations = []
    
//     tags = local.env.tags
//   }
// }
