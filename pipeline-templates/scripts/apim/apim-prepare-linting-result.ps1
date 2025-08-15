param (
    [Parameter(Mandatory = $true)]
    [object]$Response,

    [Parameter(Mandatory = $false)]
    [string]$TestResultsPath = "api-linting-results.xml"
)


# Create a new XmlDocument
$doc = New-Object System.Xml.XmlDocument
$declaration = $doc.CreateXmlDeclaration("1.0", "UTF-8", $null)
$doc.AppendChild($declaration) | Out-Null

# Create the test suite element
$testSuiteElement = $doc.CreateElement("testsuite")
$testSuiteElement.SetAttribute("name", "API Linting")
$testSuiteElement.SetAttribute("tests", $Response.issues.Count)
$testSuiteElement.SetAttribute("failures", $Response.issues.Count)
$testSuiteElement.SetAttribute("errors", "0")
$testSuiteElement.SetAttribute("time", "0")
$doc.AppendChild($testSuiteElement) | Out-Null

Write-Output "Preparing linting result..."
if( $Response.issues.Count -eq 0 ) {
    Write-Output "No issues found, creating an empty test suite."
    $testSuiteElement.SetAttribute("failures", "0")
    $testSuiteElement.SetAttribute("tests", "0")
    $testCaseElement = $doc.CreateElement("testcase")
    $testCaseElement.SetAttribute("name", "Linting")
    $testCaseElement.SetAttribute("time", "0")
    $successElement = $doc.CreateElement("success")
    $successElement.SetAttribute("message", "No issues found")
    $testCaseElement.AppendChild($successElement) | Out-Null
    $testSuiteElement.AppendChild($testCaseElement) | Out-Null
}

# Process each issue and create a test case for it
foreach ($issue in $Response.issues) {
    write-output "Processing issue: $($issue.code) - $($issue.message)"
    $testCaseElement = $doc.CreateElement("testcase")
    $testCaseElement.SetAttribute("name", $issue.code)
    $testCaseElement.SetAttribute("classname", $issue.path)
    $testCaseElement.SetAttribute("time", "0")

    # Create a failure element for each issue
    $failureElement = $doc.CreateElement("failure")
    $failureElement.SetAttribute("message", $issue.message)
    $failureElement.SetAttribute("type", $issue.severity)
    $failureElement.InnerText = "Location: $($issue.range)`nSource: $($issue.source)"
    $testCaseElement.AppendChild($failureElement) | Out-Null

    $testSuiteElement.AppendChild($testCaseElement) | Out-Null
}

# Save the XML document
$doc.Save($TestResultsPath)
