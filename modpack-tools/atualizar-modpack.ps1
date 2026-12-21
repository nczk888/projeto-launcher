# Atualiza o modpack do Projeto Cobblemon para todos os jogadores.
# 1. Copia os mods do seu perfil do Modrinth App para o modpack.
# 2. Gera a lista nova (distribution.json) com o Nebula.
# 3. Troca os links pelos do Modrinth e envia tudo pro GitHub.
# Na próxima vez que os jogadores abrirem o launcher, ele baixa só o que mudou.
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$cfg = Get-Content (Join-Path $PSScriptRoot 'config.json') -Raw | ConvertFrom-Json
$root = Join-Path $repo 'modpack'
$server = Get-ChildItem (Join-Path $root 'servers') -Directory | Select-Object -First 1
$baseUrl = 'https://raw.githubusercontent.com/nczk888/projeto-launcher/main/modpack/'

Write-Host "Servidor: $($server.Name)"
$modsDest = Join-Path $server.FullName 'fabricmods\required'
New-Item -ItemType Directory -Force $modsDest | Out-Null
Get-ChildItem $modsDest -Filter *.jar | Remove-Item
Copy-Item (Join-Path $cfg.perfilModrinth 'mods\*.jar') $modsDest
# Mods que ficam só no seu perfil e não vão para os jogadores (campo "excluir" do config.json).
foreach ($padrao in @($cfg.excluir | Where-Object { $_ })) {
    Get-ChildItem $modsDest -Filter *.jar | Where-Object { $_.Name -like $padrao } | ForEach-Object {
        Write-Host "Fora do modpack: $($_.Name)"
        Remove-Item $_.FullName
    }
}
Write-Host "Mods copiados: $((Get-ChildItem $modsDest -Filter *.jar).Count)"

foreach ($pasta in $cfg.pastasDoPerfil) {
    if ($pasta -eq 'mods') { continue }
    $dest = Join-Path $server.FullName "files\$pasta"
    if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
    Copy-Item (Join-Path $cfg.perfilModrinth $pasta) $dest -Recurse
}

$env:JAVA_EXECUTABLE = $cfg.java
$env:ROOT = $root
$env:BASE_URL = $baseUrl
$env:HELIOS_DATA_FOLDER = Join-Path $env:APPDATA 'Projeto Cobblemon'
Push-Location $cfg.nebula
node dist/index.js g distro
Pop-Location

node (Join-Path $PSScriptRoot 'trocar-links-modrinth.mjs') $root $baseUrl

Push-Location $repo
git add modpack/distribution.json modpack/hospedar.txt modpack/servers/*/servermeta.json
Get-Content (Join-Path $root 'hospedar.txt') | Where-Object { $_ } | ForEach-Object { git add -f -- (Join-Path 'modpack' $_) }
git commit -m "Modpack atualizado $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
git push
Pop-Location
Write-Host 'Pronto. Os jogadores recebem a atualização ao abrir o launcher.'
