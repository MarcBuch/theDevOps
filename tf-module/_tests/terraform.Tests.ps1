#!/usr/bin/env pwsh

#Requires -PSEdition Core
#Requires -Modules @{ ModuleName="Pester"; ModuleVersion="5.1.0" }

#
#   https://github.com/EliiseS/terraform-pester-devcontainer-example/blob/master/tfIntegration.tests.ps1
#
AfterAll {
    Write-Host "== Finished Test Execution"

    Set-Location "$PSScriptRoot/fixture"

    terraform destroy -auto-approve

    if (Test-Path "plan.tfstate") {
        Remove-Item -Path "plan.tfstate" -Recurse -Force
    }

    if (Test-Path "terraform.tfstate") {
        Remove-Item -Path "terraform.tfstate" -Recurse -Force
    }

    if (Test-Path "terraform.tfstate.backup") {
        Remove-Item -Path "terraform.tfstate.backup" -Recurse -Force
    }

    Set-Location "../"
}

Describe "Sanity Tests" {
    Context "Clean TF state" {
        BeforeAll {
            Set-Location "$PSScriptRoot/fixture"
        }

        It "Should initialize" {

            # Ternary operator syntax is only available in Powershell 7
            # $pesterConfig.Output.Verbosity -eq "Detailed" ? (terraform init | Out-Host) : (terraform init)

            if ($pesterConfig.Output.Verbosity.value -eq "Detailed") {
                terraform init | Out-Host
            } else {
                terraform init
            }

            $LASTEXITCODE | Should -Be 0
        }
        
        It "Should plan the Terraform Environment" {
            # https://www.terraform.io/cli/commands/plan#detailed-exitcode
            terraform plan -out="plan.tfstate" -detailed-exitcode
            
            $LASTEXITCODE | Should -Not -Be 1

            if ($LASTEXITCODE -ne 0 -And $pesterConfig.Output.Verbosity.value -eq "Detailed") {
                Write-Host "Detected changes in $(terraform show plan.tfstate | Select-String 'to add')"
                # Write-Host "$(terraform show -json -no-color 'plan.tfstate')"
            }
        }

        It "Should apply the Terraform Environment" {
            if ($pesterConfig.Output.Verbosity.value -eq "Detailed") {
                terraform apply plan.tfstate | Out-Host
            } else {
                terraform apply plan.tfstate
            }

            $LASTEXITCODE | Should -Be 0
        }
    }
}