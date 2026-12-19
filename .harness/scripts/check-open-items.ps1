#Requires -Version 7.0
<#
.SYNOPSIS
  校验欠账台账 .harness/open-items.json：结构、字段、关联变更、关闭证据、逾期。
.DESCRIPTION
  为什么要有它：一批「有条件通过」签核后，条件散落在各笔 summary 里，到期没人看、关闭没证据。
  规则来源：治理契约.md §7。
.PARAMETER HarnessRoot
  .harness 目录；默认取脚本上级目录。
.PARAMETER AsOf
  以哪一天为准判断逾期（默认今天），便于自测与回溯。
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$HarnessRoot = '',

    [Parameter(Mandatory = $false)]
    [string]$AsOf = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$script:FailCount = 0
$script:PassCount = 0
$script:SkipCount = 0

function Write-Check {
    param(
        [ValidateSet('PASS', 'FAIL', 'SKIP')]
        [string]$Status,
        [string]$Message
    )
    Write-Output "[$Status] $Message"
    switch ($Status) {
        'PASS' { $script:PassCount++ }
        'FAIL' { $script:FailCount++ }
        'SKIP' { $script:SkipCount++ }
    }
}

# 任何未预期异常也要给出可读结论，而不是抛原始堆栈
trap {
    Write-Output "[FAIL] 未预期异常：$($_.Exception.Message)"
    Write-Output ''
    Write-Output "Summary: PASS=$script:PassCount FAIL=$($script:FailCount + 1) SKIP=$script:SkipCount"
    exit 1
}

function Resolve-HarnessRoot {
    param([string]$ExplicitRoot)
    if (-not [string]::IsNullOrWhiteSpace($ExplicitRoot)) {
        return (Resolve-Path -LiteralPath $ExplicitRoot).Path
    }
    # 脚本位于 .harness/scripts/，向上一级才是 .harness
    return (Split-Path -Parent (Split-Path -Parent $PSCommandPath))
}

# 真实日期判定：2026-13-45 能被正则放过，必须真解析
function Test-RealDate {
    param([string]$Value)
    $parsed = [datetime]::MinValue
    return [datetime]::TryParseExact([string]$Value, 'yyyy-MM-dd', $null, [System.Globalization.DateTimeStyles]::None, [ref]$parsed)
}

$root = Resolve-HarnessRoot -ExplicitRoot $HarnessRoot
$itemsPath = Join-Path $root 'open-items.json'
$indexPath = Join-Path $root 'changes\index.json'

if (-not (Test-Path -LiteralPath $itemsPath)) {
    Write-Check -Status 'SKIP' -Message '未启用欠账台账（open-items.json 不存在）'
    Write-Output ''
    Write-Output "Summary: PASS=$script:PassCount FAIL=$script:FailCount SKIP=$script:SkipCount"
    exit 0
}

$doc = Get-Content -LiteralPath $itemsPath -Raw | ConvertFrom-Json

if ($null -eq $doc -or -not ($doc.PSObject.Properties.Name -contains 'items') -or $null -eq $doc.items) {
    Write-Check -Status 'FAIL' -Message 'open-items.json 缺少 items 数组'
    Write-Output ''
    Write-Output "Summary: PASS=$script:PassCount FAIL=$script:FailCount SKIP=$script:SkipCount"
    exit 1
}
Write-Check -Status 'PASS' -Message "台账可解析，共 $(@($doc.items).Count) 条"

# 索引是校验关联变更的唯一依据：缺失、结构异常或为空都必须 FAIL，不能默认放行
$knownChanges = @()
$indexUsable = $false
if (-not (Test-Path -LiteralPath $indexPath)) {
    Write-Check -Status 'FAIL' -Message '缺少 changes/index.json，无法校验关联变更'
}
else {
    $indexDoc = Get-Content -LiteralPath $indexPath -Raw | ConvertFrom-Json
    if ($null -eq $indexDoc -or -not ($indexDoc.PSObject.Properties.Name -contains 'changes')) {
        Write-Check -Status 'FAIL' -Message 'index.json 结构异常（缺 changes 数组），无法校验关联变更'
    }
    else {
        $knownChanges = @($indexDoc.changes | ForEach-Object { $_.id })
        if ($knownChanges.Count -eq 0) {
            Write-Check -Status 'FAIL' -Message 'changes/index.json 里没有任何变更，无法校验关联变更'
        }
        else {
            $indexUsable = $true
        }
    }
}

$today = (Get-Date).Date
$asOfUsable = $true
if (-not [string]::IsNullOrWhiteSpace($AsOf)) {
    if (Test-RealDate -Value $AsOf) {
        $today = [datetime]::ParseExact($AsOf, 'yyyy-MM-dd', $null).Date
    }
    else {
        # 判定日期都不能解析时，逾期结论没有意义——报 FAIL 且不再输出 PASS
        $asOfUsable = $false
        Write-Check -Status 'FAIL' -Message "-AsOf 不是合法日期（应 YYYY-MM-DD）：$AsOf"
    }
}

$required = @('id', 'changeId', 'item', 'owner', 'raisedAt', 'dueAt', 'status')
$ids = @{}
$badField = @()
$badChange = @()
$badStatus = @()
$overdue = @()
$closedNoEvidence = @()

foreach ($it in @($doc.items)) {
    foreach ($f in $required) {
        if (-not ($it.PSObject.Properties.Name -contains $f) -or [string]::IsNullOrWhiteSpace([string]$it.$f)) {
            $badField += "$($it.id) 缺 $f"
        }
    }

    if ($it.id -and ($it.id -notmatch '^OI-[0-9]{3,}$')) { $badField += "$($it.id) 形态应为 OI-NNN" }
    if ($it.raisedAt -and (-not (Test-RealDate -Value $it.raisedAt))) { $badField += "$($it.id) raisedAt 不是真实日期" }

    if ($it.id) {
        if ($ids.ContainsKey($it.id)) { $badField += "ID 重复：$($it.id)" } else { $ids[$it.id] = 1 }
    }

    if ($it.changeId -and $indexUsable -and ($knownChanges -notcontains $it.changeId)) {
        $badChange += "$($it.id) 关联的 $($it.changeId) 未在 index.json 登记"
    }

    if ($it.status -and @('open', 'closed') -notcontains $it.status) {
        $badStatus += "$($it.id) 状态非法：$($it.status)"
    }

    if ($it.status -eq 'closed') {
        $evid = [string]$it.evidence
        if ([string]::IsNullOrWhiteSpace([string]$it.closedAt) -or
            [string]::IsNullOrWhiteSpace([string]$it.closedBy) -or
            [string]::IsNullOrWhiteSpace($evid)) {
            $closedNoEvidence += $it.id
        }
        elseif (-not (Test-RealDate -Value $it.closedAt)) {
            $badField += "$($it.id) closedAt 不是真实日期：$($it.closedAt)"
        }
        elseif ($evid -match '^(无|无证据|暂无|N/A|待补)$') {
            $closedNoEvidence += "$($it.id)（证据写成占位词）"
        }
        elseif ($evid -notmatch '[/\\]') {
            # 自由文本不可复核：证明「关了」必须有文件
            $closedNoEvidence += "$($it.id)（证据应为存在的文件路径，不接受自由文本）"
        }
        else {
            $evidPath = if ([System.IO.Path]::IsPathRooted($evid)) { $evid } else { Join-Path (Split-Path -Parent $root) $evid }
            if (-not (Test-Path -LiteralPath $evidPath)) { $closedNoEvidence += "$($it.id)（证据文件不存在：$evid）" }
        }
    }

    if ($it.status -eq 'open' -and $it.dueAt) {
        if (-not (Test-RealDate -Value $it.dueAt)) {
            $badField += "$($it.id) dueAt 不是真实日期：$($it.dueAt)"
        }
        else {
            $due = [datetime]::ParseExact([string]$it.dueAt, 'yyyy-MM-dd', $null).Date
            if ($due -lt $today) { $overdue += "$($it.id) 已于 $($it.dueAt) 到期（$($it.owner)）" }
        }
    }
}

if ($badField.Count -eq 0) { Write-Check -Status 'PASS' -Message '字段齐全、ID 唯一、日期为真实日期' }
else { Write-Check -Status 'FAIL' -Message ("字段问题：" + ($badField -join '；')) }

if (-not $indexUsable) {
    # 索引不可用时上面已报 FAIL，这里不输出 PASS，避免假断言
}
elseif ($badChange.Count -eq 0) { Write-Check -Status 'PASS' -Message '关联变更均已在索引登记' }
else { Write-Check -Status 'FAIL' -Message ("关联变更问题：" + ($badChange -join '；')) }

if ($badStatus.Count -eq 0) { Write-Check -Status 'PASS' -Message '状态取值合法（open/closed）' }
else { Write-Check -Status 'FAIL' -Message ("状态问题：" + ($badStatus -join '；')) }

if ($closedNoEvidence.Count -eq 0) { Write-Check -Status 'PASS' -Message '已关闭条目均填了 closedAt/closedBy/有效证据' }
else { Write-Check -Status 'FAIL' -Message ("已关闭但缺证据：" + ($closedNoEvidence -join '、')) }

if (-not $asOfUsable) {
    # 已在上面报 FAIL，这里不输出任何逾期结论
}
elseif ($overdue.Count -eq 0) { Write-Check -Status 'PASS' -Message "无逾期欠账（截至 $($today.ToString('yyyy-MM-dd'))）" }
else { Write-Check -Status 'FAIL' -Message ("逾期欠账：" + ($overdue -join '；')) }

$open = @($doc.items | Where-Object { $_.status -eq 'open' })
Write-Check -Status 'SKIP' -Message "未关闭 $($open.Count) 条 / 已关闭 $(@($doc.items).Count - $open.Count) 条"

Write-Output ''
Write-Output "Summary: PASS=$script:PassCount FAIL=$script:FailCount SKIP=$script:SkipCount"
if ($script:FailCount -gt 0) { exit 1 }
exit 0
