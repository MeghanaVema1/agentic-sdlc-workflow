$ErrorActionPreference = 'Stop'

$requiredFiles = @(
    'requirements.md',
    'architecture.md',
    'design-review.md',
    'impl-plan.md',
    'CHANGELOG.md',
    '.github\agents\README.md',
    '.github\prompts\run-agentic-sdlc.prompt.md',
    '.github\workflows\verify-sdlc.yml',
    'scripts\verify-sdlc.ps1',
    '.sdlc\approvals.md',
    '.sdlc\run-state.json',
    '.sdlc\code-review.md',
    '.sdlc\verification.md',
    '.sdlc\pr.md'
)

foreach ($file in $requiredFiles) {
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        throw "Missing required file: $file"
    }
}
Write-Output "[PASS] Required workflow files exist ($($requiredFiles.Count))."

$state = Get-Content -LiteralPath '.sdlc\run-state.json' -Raw | ConvertFrom-Json
if ($state.run_status -ne 'COMPLETE') {
    throw "Expected run_status COMPLETE; found $($state.run_status)."
}

$stageNames = @(
    'requirements',
    'architecture',
    'design_review',
    'implementation_planning',
    'implementation',
    'code_review',
    'verification',
    'pull_request'
)
foreach ($stageName in $stageNames) {
    if ($state.stages.$stageName.status -ne 'COMPLETE') {
        throw "Expected stage '$stageName' COMPLETE; found $($state.stages.$stageName.status)."
    }
}
if (@($state.stages.code_review.blocking_findings).Count -ne 0) {
    throw 'Code review has unresolved blocking findings.'
}
Write-Output '[PASS] Run state: all eight stages COMPLETE; no blocking review findings.'

$approvalText = Get-Content -LiteralPath '.sdlc\approvals.md' -Raw
foreach ($gateId in @('REQ-01', 'ARCH-01', 'PLAN-01', 'PR-01')) {
    $section = [regex]::Match(
        $approvalText,
        "(?ms)^## [^\r\n]*$gateId[^\r\n]*\r?\n(?<body>.*?)(?=^## |\z)"
    )
    if (-not $section.Success -or $section.Groups['body'].Value -notmatch '\*\*Status:\*\* APPROVED') {
        throw "Approval gate $gateId is missing or not approved."
    }
}
Write-Output '[PASS] Required human approval gates are recorded: REQ-01, ARCH-01, PLAN-01, PR-01.'

$reviewText = Get-Content -LiteralPath '.sdlc\code-review.md' -Raw
if ($reviewText -notmatch '(?m)^`COMPLETE`') {
    throw 'Code-review evidence is not marked COMPLETE.'
}
Write-Output '[PASS] Code-review evidence is COMPLETE.'

$prText = Get-Content -LiteralPath '.sdlc\pr.md' -Raw
if ($prText -notmatch 'https://github\.com/MeghanaVema1/agentic-sdlc-workflow/pull/1') {
    throw 'PR evidence does not include the expected PR URL.'
}
Write-Output '[PASS] PR evidence links to PR #1.'

Write-Output '[INFO] Application unit/integration tests are not applicable: this repository change is workflow configuration and documentation.'
