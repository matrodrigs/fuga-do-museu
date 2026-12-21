param(
    [string]$Godot = 'godot'
)

$ErrorActionPreference = 'Stop'
$projeto = Join-Path (Split-Path $PSScriptRoot -Parent) 'jogo'

& $Godot --headless --path $projeto --import --quiet
if ($LASTEXITCODE -ne 0) {
    throw 'Falha ao importar o projeto.'
}

$testes = Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.gd' -File | Sort-Object Name
foreach ($teste in $testes) {
    Write-Host "[$($teste.BaseName)]"
    $saida = & $Godot --headless --path $projeto --quit-after 3600 --script $teste.FullName 2>&1
    $saida
    $concluido = $saida -match ' 0 falhas$'
    if ($LASTEXITCODE -ne 0 -or -not $concluido -or $saida -match '^(SCRIPT )?ERROR:') {
        throw "Falha em $($teste.Name)."
    }
}

Write-Host "$($testes.Count) testes passaram."
