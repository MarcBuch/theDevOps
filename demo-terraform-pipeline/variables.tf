variable "environment" {
  description = "(Required) Name of the environment. Selects the config file from /environments."
  type        = string
  default     = "dev"
}

# variable "artifactory_username" {
#   description = "(Required) Username for artifactory, used to pull the app service docker image."
#   type        = string
#   sensitive   = true
# }

# variable "artifactory_token" {
#   description = "(Required) Password for artifactory, used to pull the app service docker image."
#   type        = string
#   sensitive   = true
# }
