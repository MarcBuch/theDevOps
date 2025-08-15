# If the main.tf file becomes it large, it can make sense to extract locals.
locals {
  input_file         = "environments/${var.environment}.yml"
  input_file_content = fileexists(local.input_file) ? file(local.input_file) : "NoInputFileFound: true"
  input              = yamldecode(local.input_file_content)
}
