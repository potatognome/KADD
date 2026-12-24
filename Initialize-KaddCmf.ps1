#Requires -Version 5.1

<#
.SYNOPSIS
    Initialize mandatory KADD CMF field definitions.

.DESCRIPTION
    - Preview by default.
    - Use -Apply to write changes.
    - Preserve populated files.
    - Populate empty definition files.
    - Create missing mandatory definitions.
    - Rename confirmed universal fields with A prefixes.
    - Do not generate recommended or optional fields.
    - Do not fabricate review results or dates.
    - Do not modify existing KAD artifacts.

.EXAMPLE
    .\Initialize-KaddCmf.ps1

.EXAMPLE
    .\Initialize-KaddCmf.ps1 -Apply
#>

param(
    [string]$Root = (Get-Location).Path,
    [switch]$Apply
)

$ErrorActionPreference = "Stop"
$CmfRoot = Join-Path $Root "canonical/cmf"

if (-not (Test-Path $CmfRoot -PathType Container)) {
    throw "Missing CMF directory: $CmfRoot"
}

# -----------------------------------------------------
# Mandatory CMF subfield definitions
# -----------------------------------------------------

$Definitions = @(
    # SOURCE

    @{
        Parent = "06-source"
        Name = "A01-created-by.yaml"
        Field = "created-by"
        Type = "string"
        Description = "Identity of the original artifact creator."
    },
    @{
        Parent = "06-source"
        Name = "A02-created-date.yaml"
        Field = "created-date"
        Type = "string"
        Description = "Original artifact creation date."
    },
    @{
        Parent = "06-source"
        Name = "A03-last-modified-by.yaml"
        Field = "last-modified-by"
        Type = "string"
        Description = "Identity responsible for the latest modification."
    },
    @{
        Parent = "06-source"
        Name = "A04-last-modified-date.yaml"
        Field = "last-modified-date"
        Type = "string"
        Description = "Date of the latest recorded modification."
    },
    @{
        Parent = "06-source"
        Name = "A05-path.yaml"
        Field = "path"
        Type = "string"
        Description = "Declared path used for location conformance diagnostics."
    },

    # METADATA

    @{
        Parent = "07-metadata"
        Name = "A01-name.yaml"
        Field = "name"
        Type = "string"
        Description = "Canonical human-readable artifact name."
    },
    @{
        Parent = "07-metadata"
        Name = "A02-description.yaml"
        Field = "description"
        Type = "string"
        Description = "Brief description of the artifact."
    },
    @{
        Parent = "07-metadata"
        Name = "A03-tags.yaml"
        Field = "tags"
        Type = "array"
        Description = "Collection of artifact classification tags."
    },

    # VALIDATION ROOT OBJECTS

    @{
        Parent = "09-validation"
        Name = "A01-agent-review.yaml"
        Field = "agent-review"
        Type = "object"
        Description = "Agent review state and findings."
    },
    @{
        Parent = "09-validation"
        Name = "A02-principal-review.yaml"
        Field = "principal-review"
        Type = "object"
        Description = "Principal review state and findings."
    },

    # AGENT REVIEW SUBFIELDS

    @{
        Parent = "09-validation/01-agent-review"
        Name = "A01-review-status.yaml"
        Field = "review-status"
        Type = "string"
        Nullable = $true
        Description = "Current agent review status."
    },
    @{
        Parent = "09-validation/01-agent-review"
        Name = "A02-last-agent-review.yaml"
        Field = "last-agent-review"
        Type = "string"
        Nullable = $true
        Description = "Date of the last completed agent review."
    },
    @{
        Parent = "09-validation/01-agent-review"
        Name = "A03-next-agent-review.yaml"
        Field = "next-agent-review"
        Type = "string"
        Nullable = $true
        Description = "Next scheduled agent review date."
    },
    @{
        Parent = "09-validation/01-agent-review"
        Name = "A04-findings.yaml"
        Field = "findings"
        Type = "object"
        Description = "Agent review findings collection."
    },

    # PRINCIPAL REVIEW SUBFIELDS

    @{
        Parent = "09-validation/02-principal-review"
        Name = "A01-review-status.yaml"
        Field = "review-status"
        Type = "string"
        Nullable = $true
        Description = "Current principal review status."
    },
    @{
        Parent = "09-validation/02-principal-review"
        Name = "A02-last-principal-review.yaml"
        Field = "last-principal-review"
        Type = "string"
        Nullable = $true
        Description = "Date of the last completed principal review."
    },
    @{
        Parent = "09-validation/02-principal-review"
        Name = "A03-next-principal-review.yaml"
        Field = "next-principal-review"
        Type = "string"
        Nullable = $true
        Description = "Next scheduled principal review date."
    },
    @{
        Parent = "09-validation/02-principal-review"
        Name = "A04-findings.yaml"
        Field = "findings"
        Type = "object"
        Description = "Principal review findings collection."
    }
)

# -----------------------------------------------------
# Confirmed filename migrations
# -----------------------------------------------------

$Renames = @(
    @{
        Parent = "09-validation"
        Old = "01-agent-review.yaml"
        New = "A01-agent-review.yaml"
    },
    @{
        Parent = "09-validation"
        Old = "02-principal-review.yaml"
        New = "A02-principal-review.yaml"
    }
)

# -----------------------------------------------------
# Helpers
# -----------------------------------------------------

function Show-Action {
    param(
        [string]$Action,
        [string]$Path
    )
    $Mode = if ($Apply) { "APPLY" } else { "PREVIEW" }
    Write-Host "[$Mode] $Action : $Path"
}

function Get-DefinitionContent {
    param([hashtable]$Definition)

    $Lines = @(
        "field: $($Definition.Field)"
        "type: $($Definition.Type)"
        "description: >-"
        "  $($Definition.Description)"
    )

    if ($Definition.ContainsKey("Nullable")) {
        $Nullable = $Definition.Nullable.ToString().ToLower()
        $Lines += "nullable: $Nullable"
    }

    # Findings are bounded to one object-property level.

    if ($Definition.Field -eq "findings") {

        $Lines += @(
            "properties:"
            "  overall-rating:"
            "    type: string"
            "    nullable: true"
            "  scorecard:"
            "    type: array"
            "  udi-ref-set:"
            "    type: array"
            "  file-paths:"
            "    type: array"
        )
    }
    return ($Lines -join "`n") + "`n"
}

function Initialize-Definition {
    param([hashtable]$Definition)
    $Directory = Join-Path $CmfRoot $Definition.Parent
    $Path = Join-Path $Directory $Definition.Name
    if (-not (Test-Path $Directory)) {
        Show-Action "CREATE DIRECTORY" $Directory
        if ($Apply) {
            New-Item `
                -ItemType Directory `
                -Path $Directory `
                -Force | Out-Null
        }
    }

    if (Test-Path $Path) {
        $Existing = Get-Content $Path -Raw
        if (-not [string]::IsNullOrWhiteSpace($Existing)) {
            Show-Action "SKIP POPULATED" $Path
            return
        }
        Show-Action "POPULATE EMPTY" $Path
    }
    else {
        Show-Action "CREATE FILE" $Path
    }

    if ($Apply) {
        $Content = Get-DefinitionContent $Definition
        Set-Content `
            -Path $Path `
            -Value $Content `
            -Encoding utf8
    }
}

# -----------------------------------------------------
# Step 1: Rename existing review definitions
# -----------------------------------------------------

foreach ($Rename in $Renames) {

    $Directory = Join-Path $CmfRoot $Rename.Parent

    $OldPath = Join-Path $Directory $Rename.Old
    $NewPath = Join-Path $Directory $Rename.New

    if ((Test-Path $OldPath) -and -not (Test-Path $NewPath)) {

        Show-Action "RENAME" "$OldPath -> $NewPath"

        if ($Apply) {

            Rename-Item `
                -Path $OldPath `
                -NewName $Rename.New
        }
    }
}

# -----------------------------------------------------
# Step 2: Populate mandatory definitions
# -----------------------------------------------------

foreach ($Definition in $Definitions) {
    Initialize-Definition $Definition
}

# -----------------------------------------------------
# Step 3: Summary
# -----------------------------------------------------

Write-Host ""
Write-Host "KADD CMF scaffold complete."

if (-not $Apply) {
    Write-Host "Preview only. No changes made."
    Write-Host "Use -Apply to execute."
}