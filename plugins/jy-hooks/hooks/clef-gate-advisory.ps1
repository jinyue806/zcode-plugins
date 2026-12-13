# clef-gate-advisory.ps1  (PreToolUse / Bash)
# Advisory-only hook (2026-12-14): when a Bash command looks like a decision-gate
# action (git merge / tag / revert / cherry-pick, deploy, rollback, merge_pr,
# release_gate), emit a flat additionalContext reminding to run the clef-judgment
# decision gate first. Never blocks. Fail-open on every path. Pure ASCII source
# (PowerShell may decode UTF-8-without-BOM as GBK on this machine).
$ErrorActionPreference = 'Continue'
try {
    $raw = [Console]::In.ReadToEnd()
    if (-not $raw) { exit 0 }
    $j = $raw | ConvertFrom-Json
    if ($j.tool_name -ne 'Bash') { exit 0 }
    $cmd = [string]$j.tool_input.command
    if (-not $cmd) { exit 0 }

    $patterns = @(
        'git\s+merge',
        'git\s+tag',
        'git\s+revert',
        'git\s+cherry-pick',
        '\bdeploy',
        '\brollback',
        'merge_pr',
        'release_gate'
    )
    $hit = $null
    foreach ($p in $patterns) { if ($cmd -match $p) { $hit = $p; break } }
    if (-not $hit) { exit 0 }

    $msg = "CLEF GATE: command matches '$hit' (merge/deploy/rollback/tag/closeout class). Run the clef-judgment decision gate BEFORE executing: first the self-check (claim / strongest counterexample / falsifying evidence / independent review / rollback), then judge.mjs on the redacted state (skill: ~/.agents/skills/clef-judgment/, rule: the major-decision-gate section of ~/.zcode/AGENTS.md). Advisory only: it neither authorizes nor blocks."
    $out = @{ additionalContext = $msg } | ConvertTo-Json -Compress
    [Console]::Out.Write($out)
} catch { }
exit 0
