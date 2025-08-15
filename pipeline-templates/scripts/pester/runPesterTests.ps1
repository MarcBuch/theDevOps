param(
    $run_path,
    $run_skipBehavior = "Run",
    $testResult_enabled = $true,
    $testResult_outputPath,
    $testResult_outputFormat = "NUnitXml",
    $output_CIFormat = "Auto",
    $output_verbosity = "Detailed"
)

$Configuration = New-PesterConfiguration
$Configuration.Run.Path = $run_path

# Multiple choices are available, for an explanaition see here: https://github.com/pester/Pester/pull/2023
$Configuration.Run.SkipRemainingOnFailure = $run_skipBehavior

$Configuration.TestResult = @{
  Enabled      = $testResult_enabled
  OutputFormat = $testResult_outputFormat
  OutputPath   = $outputPath
}
$Configuration.Output.CIFormat = $output_CIFormat
$Configuration.Output.Verbosity = $output_verbosity

Invoke-Pester -Configuration $Configuration