# Empacota o LivreTV e instala no Roku em modo desenvolvedor.
# Uso: powershell -ExecutionPolicy Bypass -File scripts\instalar.ps1 -RokuIP 192.168.0.50 -Senha minhasenha
param(
    [Parameter(Mandatory = $true)] [string]$RokuIP,
    [string]$Senha = $env:ROKU_DEV_PASSWORD
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem

if (-not $Senha) { throw 'Informe -Senha (a senha definida ao ativar o modo desenvolvedor) ou a variável ROKU_DEV_PASSWORD.' }

$root = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $root 'out'
New-Item -ItemType Directory -Force $outDir | Out-Null
$zipPath = Join-Path $outDir 'LivreTV.zip'
if (Test-Path $zipPath) { Remove-Item $zipPath }

# Compress-Archive do PowerShell 5 grava caminhos com "\", que o Roku rejeita
$zip = [System.IO.Compression.ZipFile]::Open($zipPath, 'Create')
try {
    foreach ($item in 'manifest', 'source', 'components', 'images', 'web') {
        $files = Get-ChildItem (Join-Path $root $item) -Recurse -File
        foreach ($f in $files) {
            $entry = $f.FullName.Substring($root.Length + 1).Replace('\', '/')
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, $entry) | Out-Null
        }
    }
} finally {
    $zip.Dispose()
}
Write-Host "Pacote criado: $zipPath"

Write-Host "Enviando para o Roku em $RokuIP..."
$resp = & curl.exe -s -S -w "`nHTTP_STATUS=%{http_code}" --digest --user "rokudev:$Senha" -F 'mysubmit=Install' -F "archive=@$zipPath" "http://$RokuIP/plugin_install"
if ($LASTEXITCODE -ne 0) { throw "Falha ao conectar no Roku ($RokuIP). O modo desenvolvedor está ativo?" }
$resp = $resp -join "`n"

if ($resp -match 'HTTP_STATUS=401') {
    throw 'Senha incorreta. É a senha criada ao ativar o modo desenvolvedor (usuário rokudev).'
} elseif ($resp -match 'Install Success') {
    Write-Host 'Instalado! O LivreTV já deve estar abrindo na TV.' -ForegroundColor Green
} elseif ($resp -match 'Identical to previous version') {
    Write-Host 'Nada mudou desde a última instalação.' -ForegroundColor Yellow
} elseif ($resp -match 'Unauthorized|401') {
    throw 'Senha incorreta.'
} else {
    $msg = [regex]::Matches($resp, '<font color="red">(.*?)</font>') | ForEach-Object { $_.Groups[1].Value }
    throw "O Roku recusou o pacote: $($msg -join ' ')"
}
