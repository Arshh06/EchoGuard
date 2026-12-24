[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Dataset,
    [Parameter(Mandatory)][string]$Provenance,
    [Parameter(Mandatory)][string]$OutputDirectory
)

$ErrorActionPreference = 'Stop'

function Get-Tokens([string]$Text) {
    $Text = $Text.Normalize([Text.NormalizationForm]::FormC).ToLowerInvariant()
    [regex]::Matches($Text, '[\p{L}\p{Nd}]{2,}') | ForEach-Object Value
}

function Get-Hash([string]$Value) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($Value))).Replace('-', '')
    } finally { $sha.Dispose() }
}

$metadata = Get-Content -Raw -LiteralPath $Provenance | ConvertFrom-Json
foreach ($field in 'source', 'license', 'revision', 'groupingMethod', 'consentAndRedaction') {
    if ([string]::IsNullOrWhiteSpace($metadata.$field)) { throw "Missing provenance field: $field" }
}
$seen = [Collections.Generic.HashSet[string]]::new()
$rows = foreach ($row in Import-Csv -LiteralPath $Dataset) {
    if ($row.label -cnotin @('legitimate', 'scam') -or [string]::IsNullOrWhiteSpace($row.group)) {
        throw 'Each row must contain an allowed label and a nonempty source group.'
    }
    $tokens = @(Get-Tokens $row.text)
    if ($tokens.Count -eq 0) { throw 'The dataset contains text without usable tokens.' }
    if (!$seen.Add((Get-Hash ($tokens -join ' ')))) { throw 'Duplicate normalised messages detected.' }
    $groupHash = Get-Hash ($row.group.Trim().ToLowerInvariant())
    $bucket = [Convert]::ToInt32($groupHash.Substring(0, 4), 16) % 5
    [pscustomobject]@{ Label = $row.label; Tokens = $tokens; Holdout = ($bucket -eq 0) }
}

$train = @($rows | Where-Object { !$_.Holdout })
$test = @($rows | Where-Object Holdout)
foreach ($label in 'scam', 'legitimate') {
    if (@($train | Where-Object Label -eq $label).Count -lt 2 -or @($test | Where-Object Label -eq $label).Count -lt 2) {
        throw 'Both labels need at least two records in each split. Review independent source-group coverage.'
    }
}
$vocabulary = [Collections.Generic.HashSet[string]]::new()
$counts = @{ scam = @{}; legitimate = @{} }
$totals = @{ scam = 0; legitimate = 0 }
$labels = @{ scam = 0; legitimate = 0 }
foreach ($row in $train) {
    $labels[$row.Label]++
    $class = $counts[$row.Label]
    foreach ($token in $row.Tokens) {
        [void]$vocabulary.Add($token)
        $class[$token]++
        $totals[$row.Label]++
    }
}

$matrix = @{ truePositive = 0; trueNegative = 0; falsePositive = 0; falseNegative = 0 }
foreach ($row in $test) {
    $scores = @{}
    foreach ($label in 'scam', 'legitimate') {
        $score = [Math]::Log($labels[$label] / $train.Count)
        foreach ($token in $row.Tokens) {
            if ($vocabulary.Contains($token)) {
                $score += [Math]::Log((1 + $counts[$label][$token]) / ($totals[$label] + $vocabulary.Count))
            }
        }
        $scores[$label] = $score
    }
    if ($scores.scam -gt $scores.legitimate) {
        if ($row.Label -eq 'scam') { $matrix.truePositive++ } else { $matrix.falsePositive++ }
    } else {
        if ($row.Label -eq 'legitimate') { $matrix.trueNegative++ } else { $matrix.falseNegative++ }
    }
}

$precision = $null
if (($matrix.truePositive + $matrix.falsePositive) -gt 0) {
    $precision = $matrix.truePositive / ($matrix.truePositive + $matrix.falsePositive)
}
$metrics = [ordered]@{
    datasetSHA256 = (Get-FileHash -LiteralPath $Dataset -Algorithm SHA256).Hash
    provenance = $metadata
    trainCount = $train.Count
    holdoutCount = $test.Count
    confusionMatrix = $matrix
    accuracy = ($matrix.truePositive + $matrix.trueNegative) / $test.Count
    precision = $precision
    recall = $matrix.truePositive / ($matrix.truePositive + $matrix.falseNegative)
}
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
$metrics | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $OutputDirectory 'evaluation.json') -Encoding UTF8
@{ version = 1; algorithm = 'multinomial-naive-bayes'; tokenCounts = $counts
    totals = $totals; classCounts = $labels; vocabularyCount = $vocabulary.Count } |
    ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $OutputDirectory 'research-model.json') -Encoding UTF8
