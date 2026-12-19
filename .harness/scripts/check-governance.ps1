#Requires -Version 7.0
<#
.SYNOPSIS
  校验受治理变更的目录、元数据、档位门禁、豁免与证据路径。
.DESCRIPTION
  只验证结构与已登记事实，不执行项目构建、测试、部署或回滚命令。
  规则来源：同级 .harness 的 治理契约.md（本脚本实现其可机检部分）。
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ChangeId,

    [Parameter(Mandatory = $false)]
    [ValidateSet('local', 'ci')]
    [string]$Mode = 'local',

    [Parameter(Mandatory = $false)]
    [string]$HarnessRoot = '',

    # 对**全部**变更强制验收记录内容校验（含存量）。默认只校验编号 >= 129 的变更。
    [Parameter(Mandatory = $false)]
    [switch]$StrictAcceptance,

    # v1.4：只打印每条验证命令对应输出文件的 SHA-256，方便复制进 change.json 的 outputSha256。
    # 为什么做成开关而不是自动回填：自动改写 change.json 会绕过「变更记录只能由人确认」的约定。
    [Parameter(Mandatory = $false)]
    [switch]$EmitEvidenceHashes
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

function Test-EvidenceRelativePath {
    param([string]$RelativePath)
    if ([string]::IsNullOrWhiteSpace($RelativePath)) { return $false }
    if ($RelativePath -notmatch '^evidence/') { return $false }
    if ($RelativePath -match '\.\.|\\|^\s*/') { return $false }
    return $true
}

function Get-FileSha256 {
    param([string]$Path)
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Test-GateOpen {
    # 门禁灰度开关：GateFrom=0 表示该门禁关闭（存量项目用）；否则只有编号 >= 分界的变更才强制。
    param([int]$GateFrom, [int]$Number)
    if ($GateFrom -eq 0) { return $false }
    return ($Number -ge $GateFrom)
}

function Get-ActiveWaiver {
    # 取一条未过期的豁免；过期或缺到期日的豁免一律视为无效（与治理契约一致）。
    param($Change, [string]$Gate)
    if (-not $Change.approval) { return $null }
    if (-not ($Change.approval.PSObject.Properties.Name -contains 'waivers')) { return $null }
    foreach ($w in @($Change.approval.waivers)) {
        if (-not ($w.PSObject.Properties.Name -contains 'gate')) { continue }
        if ($w.gate -ne $Gate) { continue }
        if (-not ($w.PSObject.Properties.Name -contains 'expiresAt')) { continue }
        if ([string]::IsNullOrWhiteSpace([string]$w.expiresAt)) { continue }
        try {
            $exp = [datetime]::Parse([string]$w.expiresAt)
            if ($exp.Date -ge (Get-Date).Date) { return $w }
        }
        catch { }
    }
    return $null
}

function Resolve-HarnessRoot {
    param([string]$ExplicitRoot)
    if (-not [string]::IsNullOrWhiteSpace($ExplicitRoot)) {
        return (Resolve-Path -LiteralPath $ExplicitRoot).Path
    }
    # 脚本位于 .harness/scripts/check-governance.ps1
    $candidate = Split-Path -Parent (Split-Path -Parent $PSCommandPath)
    return $candidate
}

$allowedStatuses = @(
    'draft', 'in_progress', 'ready_for_review',
    'accepted', 'released', 'rolled_back', 'waived'
)
$idPattern = '^CHG-[0-9]{3,}-[a-z0-9-]+$'
$requiredTopFields = @(
    'id', 'title', 'tier', 'status', 'owner',
    'riskLevel', 'approval', 'verification', 'evidence', 'rollback'
)
$nonWaivableStrictGates = @('sensitive_data', 'permission', 'rollback', 'release_approval')

# 验收记录内容校验的灰度分界（CHG-129）：从该编号起必须含结论/验收人/日期。
# 为什么分界：存量 108 笔的验收措辞不统一（"已验收""验收通过"等），一刀切会一次打红 35 笔，
# 门禁长期红灯等于没有门禁。存量用 -StrictAcceptance 显式全查，随清理逐批收紧。
$acceptanceContentGateFrom = 129

# v1.4 新增两档灰度门禁。默认 1 = 新项目从第一笔变更起就强制；存量项目在 governance-config.json 里设大或 0。
#   0 = 关闭该门禁（存量项目专用，必须显式写进配置，不能靠"没配"蒙过去）
#   1 = 母版骨架默认值（新项目）
$evidenceHashGateFrom = 1
$costGateFrom = 1



$harnessRoot = Resolve-HarnessRoot -ExplicitRoot $HarnessRoot
# 分界可由 <harness>/scripts/governance-config.json 覆盖：
#   { "acceptanceContentGateFrom": 1 }   —— 新项目（母版默认），从第一笔起就校验
#   { "acceptanceContentGateFrom": 129 } —— 存量项目，灰度放开
# 注意：要按「被检查的 harness」解析，不能按脚本所在目录——否则跨 harness 调用会读错配置。
$governanceConfigPath = Join-Path $harnessRoot 'scripts\governance-config.json'
if (Test-Path -LiteralPath $governanceConfigPath) {
    try {
        $governanceConfig = Get-Content -LiteralPath $governanceConfigPath -Raw | ConvertFrom-Json
        if ($null -ne $governanceConfig.acceptanceContentGateFrom) {
            $acceptanceContentGateFrom = [int]$governanceConfig.acceptanceContentGateFrom
        }
        if ($governanceConfig.PSObject.Properties.Name -contains 'evidenceHashGateFrom') {
            $evidenceHashGateFrom = [int]$governanceConfig.evidenceHashGateFrom
        }
        if ($governanceConfig.PSObject.Properties.Name -contains 'costGateFrom') {
            $costGateFrom = [int]$governanceConfig.costGateFrom
        }
    }
    catch {
        # 配置存在却读不了 → 直接 FAIL：静默回退会让新项目以为门禁开着，实际没开
        Write-Check -Status 'FAIL' -Message "governance-config.json 解析失败：$($_.Exception.Message)"
    }
}
$changesRoot = Join-Path $harnessRoot 'changes'
$indexPath = Join-Path $changesRoot 'index.json'

Write-Check -Status 'PASS' -Message "Mode=$Mode HarnessRoot=$harnessRoot ChangeId=$ChangeId"

# --- 项目定制是否已按本项目改写（OI-v14-01）---
# 为什么机检：骨架里的 rules/项目定制.md 是空白模板。项目复制骨架后若不改写，
# AI 会拿"别人的技术栈、别人的红线"当本项目的规则，而且从报错里看不出来。
$customRulesPath = Join-Path $harnessRoot 'rules\项目定制.md'
if (-not (Test-Path -LiteralPath $customRulesPath)) {
    Write-Check -Status 'SKIP' -Message '项目无 rules/项目定制.md（沿用母版默认，本次不判）'
}
else {
    $customRulesText = Get-Content -LiteralPath $customRulesPath -Raw
    if ($customRulesText -match 'TEMPLATE:UNFILLED') {
        Write-Check -Status 'FAIL' -Message 'rules/项目定制.md 仍是未改写的通用模板（含 TEMPLATE:UNFILLED）：先把档位、测试命令、红线填成真值，再删掉标记行'
    }
    else {
        Write-Check -Status 'PASS' -Message '项目定制已按本项目改写（无未填标记）'
    }
}

if (-not (Test-Path -LiteralPath $indexPath)) {
    Write-Check -Status 'FAIL' -Message "缺少变更索引: $indexPath"
    exit 1
}

try {
    $index = Get-Content -Raw -LiteralPath $indexPath | ConvertFrom-Json
}
catch {
    Write-Check -Status 'FAIL' -Message "无法解析 index.json: $($_.Exception.Message)"
    exit 1
}

if (-not $index.changes) {
    Write-Check -Status 'FAIL' -Message 'index.json 缺少 changes 数组'
    exit 1
}

$indexEntry = $index.changes | Where-Object { $_.id -eq $ChangeId } | Select-Object -First 1
if (-not $indexEntry) {
    Write-Check -Status 'FAIL' -Message "index.json 未登记变更 ID: $ChangeId（禁止按目录排序推断）"
    exit 1
}
Write-Check -Status 'PASS' -Message "索引已登记变更: $ChangeId -> $($indexEntry.directory)"

$changeDir = Join-Path $changesRoot $indexEntry.directory
if (-not (Test-Path -LiteralPath $changeDir)) {
    Write-Check -Status 'FAIL' -Message "索引目录不存在: $changeDir"
    exit 1
}

$changeJsonPath = Join-Path $changeDir 'change.json'
if (-not (Test-Path -LiteralPath $changeJsonPath)) {
    Write-Check -Status 'FAIL' -Message "缺少 change.json: $changeJsonPath"
    exit 1
}

try {
    $change = Get-Content -Raw -LiteralPath $changeJsonPath | ConvertFrom-Json
}
catch {
    Write-Check -Status 'FAIL' -Message "无法解析 change.json: $($_.Exception.Message)"
    exit 1
}

if ($EmitEvidenceHashes) {
    # 只读模式：算出输出文件哈希供人工填写，既不判定也不改写 change.json。
    if (-not ($change.PSObject.Properties.Name -contains 'verification')) {
        Write-Output 'change.json 缺少 verification，无输出文件可计算'
        exit 1
    }
    $emitted = 0
    foreach ($cmd in @($change.verification.commands)) {
        if ($null -eq $cmd) { continue }
        if (-not ($cmd.PSObject.Properties.Name -contains 'outputPath')) { continue }
        if ([string]::IsNullOrWhiteSpace([string]$cmd.outputPath)) { continue }
        $emitFull = Join-Path $changeDir $cmd.outputPath
        if (Test-Path -LiteralPath $emitFull) {
            Write-Output ("{0}  {1}" -f (Get-FileSha256 -Path $emitFull), $cmd.outputPath)
            $emitted++
        }
        else {
            Write-Output ("MISSING  {0}" -f $cmd.outputPath)
        }
    }
    Write-Output ''
    Write-Output ("共 {0} 个输出文件已计算哈希，请填入 change.json 的 verification.commands[].outputSha256。" -f $emitted)
    exit 0
}

foreach ($field in $requiredTopFields) {
    if (-not ($change.PSObject.Properties.Name -contains $field)) {
        Write-Check -Status 'FAIL' -Message "change.json 缺少必填字段: $field"
    }
}
if ($script:FailCount -gt 0 -and -not ($change.PSObject.Properties.Name -contains 'id')) {
    exit 1
}

if ($change.id -ne $ChangeId) {
    Write-Check -Status 'FAIL' -Message "change.json.id ($($change.id)) 与请求 ChangeId ($ChangeId) 不一致"
}
elseif ($change.id -notmatch $idPattern) {
    Write-Check -Status 'FAIL' -Message "变更 ID 不符合正则 $idPattern : $($change.id)"
}
else {
    Write-Check -Status 'PASS' -Message "变更 ID 格式与索引一致: $($change.id)"
}

if ($indexEntry.id -ne $change.id -or
    $indexEntry.tier -ne $change.tier -or
    $indexEntry.status -ne $change.status -or
    $indexEntry.owner -ne $change.owner) {
    Write-Check -Status 'FAIL' -Message 'index.json 与 change.json 的 id/tier/status/owner 不一致'
}
else {
    Write-Check -Status 'PASS' -Message '索引与 change.json 双向字段一致'
}

if ($allowedStatuses -notcontains $change.status) {
    Write-Check -Status 'FAIL' -Message "不允许的自由文本状态: $($change.status)"
}
else {
    Write-Check -Status 'PASS' -Message "状态合法: $($change.status)"
}

$tier = $change.tier
if (@('lightweight', 'standard', 'strict') -notcontains $tier) {
    Write-Check -Status 'FAIL' -Message "未知档位: $tier"
    exit 1
}
Write-Check -Status 'PASS' -Message "档位: $tier"

# --- v1.4 门禁灰度状态（按变更编号判定，避免一刀切打红存量）---
$changeNumber = 0
if ($change.id -match '^CHG-([0-9]{3,})-') { $changeNumber = [int]$Matches[1] }

$hashGateOpen = ($tier -eq 'strict') -and (Test-GateOpen -GateFrom $evidenceHashGateFrom -Number $changeNumber)
if ($hashGateOpen) {
    $hashWaiver = Get-ActiveWaiver -Change $change -Gate 'evidence_hash'
    if ($hashWaiver) {
        Write-Check -Status 'SKIP' -Message "证据哈希豁免（负责人 $($hashWaiver.approver)，到期 $($hashWaiver.expiresAt)）：$($hashWaiver.reason)"
        $hashGateOpen = $false
    }
}
elseif ($tier -eq 'strict') {
    Write-Check -Status 'SKIP' -Message "证据哈希门禁：按 governance-config.json 分界 $evidenceHashGateFrom 未覆盖 CHG-$changeNumber（0 表示已关闭）"
}

$costGateOpen = ($tier -eq 'strict') -and (Test-GateOpen -GateFrom $costGateFrom -Number $changeNumber)
if ($costGateOpen) {
    $costWaiver = Get-ActiveWaiver -Change $change -Gate 'cost'
    if ($costWaiver) {
        Write-Check -Status 'SKIP' -Message "成本账豁免（负责人 $($costWaiver.approver)，到期 $($costWaiver.expiresAt)）：$($costWaiver.reason)"
        $costGateOpen = $false
    }
}

# --- 必需文件 ---
$alwaysRequired = @('change.json', 'summary.md', 'test-report.md')
foreach ($f in $alwaysRequired) {
    $p = Join-Path $changeDir $f
    if (Test-Path -LiteralPath $p) {
        Write-Check -Status 'PASS' -Message "必需文件存在: $f"
    }
    else {
        Write-Check -Status 'FAIL' -Message "缺少必需文件: $f"
    }
}

$needReviewAcceptance = $tier -in @('standard', 'strict')
$needRollback = $tier -in @('standard', 'strict')
$needReleaseOnReleased = ($tier -in @('standard', 'strict')) -and ($change.status -eq 'released')
$needStrictReleaseApproval = ($tier -eq 'strict') -and ($change.status -in @('released', 'accepted', 'ready_for_review'))

if ($needReviewAcceptance) {
    foreach ($f in @('review.md', 'acceptance.md')) {
        $p = Join-Path $changeDir $f
        if (Test-Path -LiteralPath $p) {
            Write-Check -Status 'PASS' -Message "档位必需文件存在: $f"
        }
        else {
            Write-Check -Status 'FAIL' -Message "档位 $tier 缺少必需文件: $f"
        }
    }

    # --- 验收记录内容校验（CHG-129）---
    # 目的：堵住「一份格式正确的占位文件骗过门禁」——2026-10 有 30 笔验收写着「待验收」却全绿。
    $accFile = Join-Path $changeDir 'acceptance.md'
    if (Test-Path -LiteralPath $accFile) {
        $changeNumber = 0
        if ($change.id -match '^CHG-([0-9]{3,})-') { $changeNumber = [int]$Matches[1] }
        $enforceContent = $StrictAcceptance -or ($changeNumber -ge $acceptanceContentGateFrom)

        # 存量豁免：change.json.approval.waivers 里登记了 gate=acceptance_content 且未过期的，按 SKIP 放行
        $acceptanceWaiver = $null
        if ($change.approval -and ($change.approval.PSObject.Properties.Name -contains 'waivers')) {
            foreach ($w in @($change.approval.waivers)) {
                if ($w.gate -ne 'acceptance_content') { continue }
                if ($w.expiresAt) {
                    try {
                        $exp = [datetime]::Parse([string]$w.expiresAt)
                        if ($exp.Date -ge (Get-Date).Date) { $acceptanceWaiver = $w; break }
                    }
                    catch {
                        # 到期日解析不了 → 视为无效豁免（契约：过期或无到期日的豁免一律无效）
                    }
                }
            }
        }

        if (-not $enforceContent) {
            Write-Check -Status 'SKIP' -Message "存量验收（CHG-$changeNumber < $acceptanceContentGateFrom）：内容校验未强制，可用 -StrictAcceptance 全查"
        }
        elseif ($acceptanceWaiver) {
            Write-Check -Status 'SKIP' -Message "验收内容豁免（负责人 $($acceptanceWaiver.approver)，到期 $($acceptanceWaiver.expiresAt)）：$($acceptanceWaiver.reason)"
        }
        else {
            $accText = Get-Content -LiteralPath $accFile -Raw

            # 把 Markdown 加粗、全角标点统一掉，避免「**验收人**：」这类写法被判不认识。
            $flat = $accText -replace '\*\*', '' -replace '：', ':' -replace '｜', '|'

            $titles = '验收人|批准人|验收角色|验收方|验收者|签核人'

            # 1) 结论：兼容「结论: 通过」「| 总体结论 | 有条件通过 |」「| 验收角色 / 日期 |」合列
            $flatNoNeg = $flat -replace '(未|不能|无法|不予|尚待)[ \t]*(视为|算作|作为|当作)?[ \t]*验收通过', ''
            $conclOk = (
                $flat -match '(结论|总体结论|验收结论|验收状态|状态)\s*[:|]\s*(通过|有条件通过|不通过|已验收)' -or
                ($flatNoNeg -match '验收通过')
            )
            $placeholder = (
                $flat -match '\|\s*验收状态\s*\|\s*(待验收|尚未验收)' -or
                $flat -match '验收状态\s*:\s*(待验收|尚未验收)'
            )

            if ($placeholder) {
                Write-Check -Status 'FAIL' -Message '验收记录仍是「待验收/尚未验收」占位，不是结论'
            }
            elseif ($conclOk) {
                Write-Check -Status 'PASS' -Message '验收记录含明确结论'
            }
            else {
                Write-Check -Status 'FAIL' -Message '验收记录缺少明确结论（需「结论: 通过/有条件通过/不通过」）'
            }

            # 2) 验收人：行内或表格；值不能是空、无、待定、TBD
            # 标签可能出现在行首、列表符后、表格单元格或引用块里，因此不限定前导字符；
            # 值为「无/待定/TBD/暂无」时不算有效验收人。
            $personOk = $false
            foreach ($pm in [regex]::Matches($flat, "($titles)[ \t]*[:|][ \t]*([^\r\n|]{1,40})")) {
                $pv = $pm.Groups[2].Value.Trim()
                # 空值、以及「无 / 待定 / 暂无… / TBD / N/A」等占位一律不算验收人
                if ($pv -and $pv -notmatch '^(无|待|暂无|TBD|N/A|NA|（待定）|\(待定\)|暂无数据)') { $personOk = $true; break }
            }
            # 合列写法：「| 验收角色 / 日期 | acceptance（独立验收会话） / 2026-10-16 |」
            if (-not $personOk) {
                foreach ($pm in [regex]::Matches($flat, "\|[ \t]*($titles)([ \t]*/[^|]*)?\|[ \t]*([^|\r\n]{1,60})")) {
                    $pv = $pm.Groups[3].Value.Trim()
                    if ($pv -and $pv -notmatch '^(无|待|暂无|TBD|N/A|NA|（待定）|\(待定\)|暂无数据)') { $personOk = $true; break }
                }
            }
            if ($personOk) {
                Write-Check -Status 'PASS' -Message '验收记录含验收人'
            }
            else {
                Write-Check -Status 'FAIL' -Message '验收记录缺少验收人（或写成「无/待定」）'
            }

            # 3) 日期：必须是真的日期，2026-13-99 这类不算
            $dateOk = $false
            foreach ($m in [regex]::Matches($flat, '([0-9]{4})-([0-9]{2})-([0-9]{2})')) {
                $y = [int]$m.Groups[1].Value; $mo = [int]$m.Groups[2].Value; $d = [int]$m.Groups[3].Value
                if ($mo -ge 1 -and $mo -le 12 -and $d -ge 1 -and $d -le 31) {
                    try {
                        $null = [datetime]::new($y, $mo, $d)
                        $dateOk = $true
                        break
                    }
                    catch { }
                }
            }
            if ($dateOk) {
                Write-Check -Status 'PASS' -Message '验收记录含有效日期'
            }
            else {
                Write-Check -Status 'FAIL' -Message '验收记录缺少有效日期（YYYY-MM-DD）'
            }
        }
    }
}
else {
    Write-Check -Status 'SKIP' -Message '轻量档：review.md / acceptance.md 可选'
}

if ($needRollback) {
    $rb = Join-Path $changeDir 'rollback.md'
    if (Test-Path -LiteralPath $rb) {
        Write-Check -Status 'PASS' -Message '档位必需文件存在: rollback.md'
    }
    else {
        Write-Check -Status 'FAIL' -Message "档位 $tier 缺少必需文件: rollback.md"
    }
}
else {
    Write-Check -Status 'SKIP' -Message '轻量档：rollback.md 可简记或不适用'
}

if ($needReleaseOnReleased) {
    $rel = Join-Path $changeDir 'release.md'
    if (Test-Path -LiteralPath $rel) {
        Write-Check -Status 'PASS' -Message '发布状态必需文件存在: release.md'
    }
    else {
        Write-Check -Status 'FAIL' -Message '状态为 released 时缺少 release.md'
    }
}
elseif ($tier -in @('standard', 'strict')) {
    $rel = Join-Path $changeDir 'release.md'
    if (Test-Path -LiteralPath $rel) {
        Write-Check -Status 'PASS' -Message 'release.md 存在（发布时适用）'
    }
    else {
        Write-Check -Status 'SKIP' -Message '当前未 released，release.md 可选'
    }
}

# --- 验证命令记录（不执行） ---
$commands = @($change.verification.commands)
if ($commands.Count -lt 1) {
    if ($tier -eq 'lightweight') {
        Write-Check -Status 'SKIP' -Message '轻量档：无验证命令（适用时再登记）'
    }
    else {
        Write-Check -Status 'FAIL' -Message '标准/严格档必须登记至少一条 verification.commands'
    }
}
else {
    $cmdOk = $true
    foreach ($cmd in $commands) {
        foreach ($cf in @('name', 'command', 'executedAt', 'exitCode', 'outputPath')) {
            if (-not ($cmd.PSObject.Properties.Name -contains $cf)) {
                Write-Check -Status 'FAIL' -Message "验证命令缺少字段: $cf"
                $cmdOk = $false
            }
        }
        if ($cmd.PSObject.Properties.Name -contains 'outputPath') {
            if (-not (Test-EvidenceRelativePath -RelativePath $cmd.outputPath)) {
                Write-Check -Status 'FAIL' -Message "验证输出路径非法或不在 evidence/: $($cmd.outputPath)"
                $cmdOk = $false
            }
            else {
                $outFull = Join-Path $changeDir $cmd.outputPath
                if (-not (Test-Path -LiteralPath $outFull)) {
                    Write-Check -Status 'FAIL' -Message "验证输出证据不存在: $($cmd.outputPath)"
                    $cmdOk = $false
                }
            }
        }

        # v1.4：outputSha256 把"这份输出文件就是当时那一份"钉死，防止事后改证据去迁就结论。
        $declaredHash = $null
        if ($cmd.PSObject.Properties.Name -contains 'outputSha256') { $declaredHash = [string]$cmd.outputSha256 }
        if (-not [string]::IsNullOrWhiteSpace($declaredHash)) {
            if ($declaredHash -notmatch '^[a-f0-9]{64}$') {
                Write-Check -Status 'FAIL' -Message "outputSha256 不是 64 位小写十六进制: $declaredHash"
                $cmdOk = $false
            }
            else {
                $hashFull = Join-Path $changeDir ([string]$cmd.outputPath)
                if (Test-Path -LiteralPath $hashFull) {
                    $actualHash = Get-FileSha256 -Path $hashFull
                    if ($actualHash -ne $declaredHash) {
                        Write-Check -Status 'FAIL' -Message "证据哈希不匹配（文件事后被改动？）: $($cmd.outputPath) 声明=$($declaredHash.Substring(0, 8)) 实际=$($actualHash.Substring(0, 8))"
                        $cmdOk = $false
                    }
                    else {
                        Write-Check -Status 'PASS' -Message "证据哈希匹配: $($cmd.outputPath)"
                    }
                }
            }
        }
        elseif ($hashGateOpen) {
            Write-Check -Status 'FAIL' -Message "严格档验证命令缺少 outputSha256（先跑 -EmitEvidenceHashes 生成）: $($cmd.name)"
            $cmdOk = $false
        }
        if ($null -eq $cmd.exitCode) {
            Write-Check -Status 'FAIL' -Message "验证命令未记录 exitCode: $($cmd.name)"
            $cmdOk = $false
        }
    }
    if ($cmdOk) {
        Write-Check -Status 'PASS' -Message "验证命令记录完整（共 $($commands.Count) 条，未执行）"
    }
}

# --- 成本账（v1.4）：回答「这次改动到底花了多少」 ---
# 只对 strict 且未被灰度/豁免覆盖的变更强制；token 一律可选——
# 不同 provider 的计数口径不同，强填只会逼人写假数，那比不填更糟。
$hasCost = ($change.PSObject.Properties.Name -contains 'cost')
if (-not $hasCost -or $null -eq $change.cost) {
    if ($costGateOpen) {
        Write-Check -Status 'FAIL' -Message '严格档缺少 cost（至少 modelCalls / wallClockMinutes / measurementSource）'
    }
    else {
        Write-Check -Status 'SKIP' -Message '成本账：本笔未要求登记（非严格档或未覆盖分界）'
    }
}
else {
    $costObj = $change.cost
    $costMissing = @()
    foreach ($cf in @('modelCalls', 'wallClockMinutes', 'measurementSource')) {
        if (-not ($costObj.PSObject.Properties.Name -contains $cf)) { $costMissing += $cf }
    }
    if ($costMissing.Count -gt 0) {
        if ($costGateOpen) {
            Write-Check -Status 'FAIL' -Message "cost 缺少字段: $($costMissing -join ', ')"
        }
        else {
            Write-Check -Status 'SKIP' -Message "cost 字段不全（$($costMissing -join ', ')），本笔未强制"
        }
    }
    else {
        $costBad = @()
        if ($costObj.modelCalls -isnot [int] -and $costObj.modelCalls -isnot [long]) { $costBad += 'modelCalls 必须是整数' }
        elseif ([double]$costObj.modelCalls -lt 0) { $costBad += 'modelCalls 不能为负' }
        if ($costObj.wallClockMinutes -isnot [int] -and $costObj.wallClockMinutes -isnot [long] -and
            $costObj.wallClockMinutes -isnot [double] -and $costObj.wallClockMinutes -isnot [decimal]) {
            $costBad += 'wallClockMinutes 必须是数字'
        }
        elseif ([double]$costObj.wallClockMinutes -lt 0) { $costBad += 'wallClockMinutes 不能为负' }
        if ([string]::IsNullOrWhiteSpace([string]$costObj.measurementSource)) { $costBad += 'measurementSource 不能为空' }
        if ([string]$costObj.measurementSource -eq '未测') { $costBad += 'measurementSource 写了「未测」却仍在 strict 档：要么真测，要么走豁免' }
        foreach ($tk in @('inputTokens', 'outputTokens')) {
            if ($costObj.PSObject.Properties.Name -contains $tk -and $null -ne $costObj.$tk) {
                if ([double]$costObj.$tk -lt 0) { $costBad += "$tk 不能为负" }
            }
        }
        if ($costBad.Count -gt 0) {
            Write-Check -Status 'FAIL' -Message "cost 字段不合法: $($costBad -join '；')"
        }
        else {
            Write-Check -Status 'PASS' -Message "成本账完整（模型调用 $($costObj.modelCalls) 次，耗时 $($costObj.wallClockMinutes) 分钟，来源：$($costObj.measurementSource)）"
        }
    }
}

# --- 证据路径 ---
$evidenceList = @($change.evidence)
$evOk = $true
if ($evidenceList.Count -lt 1 -and $tier -ne 'lightweight') {
    Write-Check -Status 'FAIL' -Message 'evidence 数组为空'
    $evOk = $false
}
foreach ($ev in $evidenceList) {
    if (-not (Test-EvidenceRelativePath -RelativePath $ev)) {
        Write-Check -Status 'FAIL' -Message "证据路径非法或不在 evidence/: $ev"
        $evOk = $false
        continue
    }
    $evFull = Join-Path $changeDir $ev
    if (-not (Test-Path -LiteralPath $evFull)) {
        Write-Check -Status 'FAIL' -Message "证据文件不存在: $ev"
        $evOk = $false
    }
}
if ($evOk -and $evidenceList.Count -ge 1) {
    Write-Check -Status 'PASS' -Message "证据路径均位于变更目录 evidence/ 且可访问"
}

# --- 豁免 ---
$waivers = @()
if ($change.approval -and ($change.approval.PSObject.Properties.Name -contains 'waivers')) {
    $waivers = @($change.approval.waivers)
}
$today = Get-Date
$waiverOk = $true
foreach ($w in $waivers) {
    foreach ($wf in @('gate', 'reason', 'approver', 'approvedAt', 'expiresAt')) {
        if (-not ($w.PSObject.Properties.Name -contains $wf) -or [string]::IsNullOrWhiteSpace([string]$w.$wf)) {
            Write-Check -Status 'FAIL' -Message "豁免缺少必填字段: $wf"
            $waiverOk = $false
        }
    }
    if ($w.PSObject.Properties.Name -contains 'expiresAt' -and -not [string]::IsNullOrWhiteSpace([string]$w.expiresAt)) {
        try {
            $exp = [datetime]::Parse($w.expiresAt)
            if ($exp.Date -lt $today.Date) {
                Write-Check -Status 'FAIL' -Message "豁免已过期: gate=$($w.gate) expiresAt=$($w.expiresAt)"
                $waiverOk = $false
            }
        }
        catch {
            Write-Check -Status 'FAIL' -Message "豁免 expiresAt 无法解析: $($w.expiresAt)"
            $waiverOk = $false
        }
    }
    if ($tier -eq 'strict' -and ($nonWaivableStrictGates -contains $w.gate)) {
        Write-Check -Status 'FAIL' -Message "严格档不可豁免门禁: $($w.gate)"
        $waiverOk = $false
    }
}
if ($waiverOk) {
    if ($waivers.Count -eq 0) {
        Write-Check -Status 'PASS' -Message '无豁免，或豁免字段完整且未过期'
    }
    else {
        Write-Check -Status 'PASS' -Message "豁免完整且未过期（共 $($waivers.Count) 条）"
    }
}

# --- 严格档：敏感数据 / 权限 / 回滚 / 发布批准 ---
if ($tier -eq 'strict') {
    # 回滚计划
    if (-not $change.rollback -or
        [string]::IsNullOrWhiteSpace([string]$change.rollback.planPath) -or
        -not (Test-Path -LiteralPath (Join-Path $changeDir 'rollback.md'))) {
        Write-Check -Status 'FAIL' -Message '严格档缺少 rollback.md 或 rollback 元数据'
    }
    else {
        Write-Check -Status 'PASS' -Message '严格档回滚资料齐全'
    }

    # 敏感数据与权限字段：要求 change.json 中有 security 对象，或 evidence/approval 中有明确标记
    $hasSecurity = $false
    if ($change.PSObject.Properties.Name -contains 'security') {
        $sec = $change.security
        if ($sec -and
            ($sec.PSObject.Properties.Name -contains 'sensitiveDataChecked') -and
            ($sec.PSObject.Properties.Name -contains 'permissionChecked') -and
            $sec.sensitiveDataChecked -eq $true -and
            $sec.permissionChecked -eq $true) {
            $hasSecurity = $true
        }
    }
    # 兼容：在 approval.basisPath 旁用 evidence 名称约定，或 rollback 已验证时仍要求显式 security
    if (-not $hasSecurity) {
        # 也接受在 change.json 顶层的布尔字段
        if (($change.PSObject.Properties.Name -contains 'sensitiveDataChecked') -and
            ($change.PSObject.Properties.Name -contains 'permissionChecked') -and
            $change.sensitiveDataChecked -eq $true -and
            $change.permissionChecked -eq $true) {
            $hasSecurity = $true
        }
    }
    if ($hasSecurity) {
        Write-Check -Status 'PASS' -Message '严格档敏感数据与权限检查字段已声明'
    }
    else {
        Write-Check -Status 'FAIL' -Message '严格档缺少敏感数据/权限检查字段（security.sensitiveDataChecked / permissionChecked）'
    }

    # 安全声明不能替代可复核证据。四份证据允许写“不适用”，但必须说明范围和依据。
    $requiredSecurityEvidence = @(
        'evidence/security/secrets-scan.txt',
        'evidence/security/deps-audit.txt',
        'evidence/security/permission-matrix.md',
        'evidence/security/data-leak-check.md'
    )
    $securityEvidenceOk = $true
    foreach ($relativePath in $requiredSecurityEvidence) {
        $securityEvidencePath = Join-Path $changeDir $relativePath
        if (-not (Test-Path -LiteralPath $securityEvidencePath)) {
            Write-Check -Status 'FAIL' -Message "安全证据文件不存在: $relativePath"
            $securityEvidenceOk = $false
            continue
        }
        $securityEvidenceText = Get-Content -LiteralPath $securityEvidencePath -Raw
        if ([string]::IsNullOrWhiteSpace($securityEvidenceText) -or $securityEvidenceText -match '(?i)<填入>|TODO|TEMPLATE:UNFILLED|待补') {
            Write-Check -Status 'FAIL' -Message "安全证据文件为空或含占位符: $relativePath"
            $securityEvidenceOk = $false
        }
    }
    if ($securityEvidenceOk) {
        Write-Check -Status 'PASS' -Message '严格档四类安全证据文件齐全且无占位符'
    }

    # 严格档必须将确定性步骤从母版模板改成项目实际命令。
    $deterministicStepsPath = Join-Path $HarnessRoot 'rules/确定性步骤表.md'
    if (-not (Test-Path -LiteralPath $deterministicStepsPath)) {
        Write-Check -Status 'FAIL' -Message '严格档缺少 rules/确定性步骤表.md'
    }
    else {
        $deterministicStepsText = Get-Content -LiteralPath $deterministicStepsPath -Raw
        if ([string]::IsNullOrWhiteSpace($deterministicStepsText) -or $deterministicStepsText -match '(?i)<填入>|TEMPLATE:UNFILLED') {
            Write-Check -Status 'FAIL' -Message '严格档确定性步骤表仍含模板占位'
        }
        elseif ($deterministicStepsText -notmatch 'node tests/run-tests\.mjs|npm test|pytest|go test|cargo test|mvn test|gradlew test') {
            Write-Check -Status 'FAIL' -Message '严格档确定性步骤表未声明可执行测试命令'
        }
        elseif ($deterministicStepsText -notmatch 'check-governance\.ps1') {
            Write-Check -Status 'FAIL' -Message '严格档确定性步骤表未声明治理校验命令'
        }
        else {
            Write-Check -Status 'PASS' -Message '严格档确定性步骤表已定制且含测试、治理命令'
        }
    }

    # 发布批准：released 必须有；accepted 也建议有审批人（契约：严格档发布时必需）
    $release = $null
    if ($change.approval -and ($change.approval.PSObject.Properties.Name -contains 'release')) {
        $release = $change.approval.release
    }
    $needsReleaseApproval = $change.status -in @('released')
    if ($needsReleaseApproval) {
        if (-not $release -or
            [string]::IsNullOrWhiteSpace([string]$release.approver) -or
            [string]::IsNullOrWhiteSpace([string]$release.approvedAt)) {
            Write-Check -Status 'FAIL' -Message '严格档 released 状态缺少发布批准（approval.release.approver/approvedAt）'
        }
        else {
            Write-Check -Status 'PASS' -Message '严格档发布批准齐全'
        }
    }
    else {
        Write-Check -Status 'SKIP' -Message '严格档当前非 released，发布批准待发布时再填'
    }
}
else {
    Write-Check -Status 'SKIP' -Message '非严格档：跳过严格专用门禁'
}

# --- accepted 状态批准 ---
if ($change.status -in @('accepted', 'released', 'waived')) {
    $acc = $null
    if ($change.approval -and ($change.approval.PSObject.Properties.Name -contains 'acceptance')) {
        $acc = $change.approval.acceptance
    }
    if ($tier -in @('standard', 'strict')) {
        if (-not $acc -or
            [string]::IsNullOrWhiteSpace([string]$acc.approver) -or
            [string]::IsNullOrWhiteSpace([string]$acc.approvedAt)) {
            Write-Check -Status 'FAIL' -Message "状态 $($change.status) 缺少验收批准字段"
        }
        else {
            Write-Check -Status 'PASS' -Message "状态 $($change.status) 验收批准字段齐全"
        }
    }
}

Write-Output ""
Write-Output "Summary: PASS=$script:PassCount FAIL=$script:FailCount SKIP=$script:SkipCount"

if ($script:FailCount -gt 0) {
    exit 1
}
exit 0
