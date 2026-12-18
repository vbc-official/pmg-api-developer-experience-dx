<#
.SYNOPSIS
PowerShell runner for standalone skill repository pmg-api-developer-experience-dx.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/pmg-api-developer-experience-dx'
)

$ErrorActionPreference = 'Stop'
$SkillId = '269'
$SkillSlug = 'pmg-api-developer-experience-dx'
$RepoUrl = 'https://github.com/vbc-official/pmg-api-developer-experience-dx.git'

$RequiredInputs = @(
    @{ Field = 'API Spec & Docs URL'; Detail = 'OpenAPI/Swagger spec, developer portal links, and available SDK languages.' },
    @{ Field = 'Target Developer Persona'; Detail = 'Integration builders (backend engineers, low-code users, enterprise IT) and primary use cases.' },
    @{ Field = 'Support & Telemetry Signals'; Detail = 'Top 4xx error codes, common integration support tickets, and sandbox-to-production drop-off rate.' },
    @{ Field = 'Auth & Rate-Limit Model'; Detail = 'API key/OAuth setup, sandbox availability, and rate-limit headers.' }
)
$Checklist = @(
    'Timed TTFHW walkthrough report highlighting onboarding friction.',
    'API consistency & error-handling scorecard across auth, pagination, idempotency, and webhooks.',
    'Prioritized DX remediation backlog split into Quick Wins vs. Platform Upgrades.',
    'Standardized API error payload and deprecation policy recommendation.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Auditing Public APIs and SDKs for Developer Experience (DX)'
            Category = 'Product Management & Agile'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
