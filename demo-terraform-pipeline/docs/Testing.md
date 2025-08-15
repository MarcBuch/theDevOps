[Back](../README.md)

# Testing

Testing is an important factor in the software lifecycle and should also be applied to infrastructure as code. The `_tests` folder is designed to hold all those different tests and test cases for the Terraform code.

## Sanity Tests

This demo project only uses sanity tests to check if the Terraform code can be applied without errors. We've chosen Pester for this as it allows us to analyze individual powershell commands.

## How do I execute the Pester tests?

To run the Pester tests, the Terraform / Azure "ARM" environment variables are required. Then you can execute the `invoke-pester.ps1` script.

## Test Cases

To test Terraform, you need to define a test case. In technical terms, you have to pass new variables to Terraform which define your test environment. Not DEV, QA or PROD.

## End-to-end Tests

Terratest is very suited for this type of test, as it offers an abstraction layer for the Azure SDK. But it comes at a cost of learning golang.

---
[Back](../README.md)