# Envia a URL da lista M3U do computador para o LivreTV, sem digitar no controle.
# Uso: powershell -ExecutionPolicy Bypass -File scripts\enviar-lista.ps1 -RokuIP 192.168.0.50 -Url "http://.../lista.m3u"
param(
    [Parameter(Mandatory = $true)] [string]$RokuIP,
    [Parameter(Mandatory = $true)] [string]$Url
)
$ErrorActionPreference = 'Stop'

$encoded = [uri]::EscapeDataString($Url)
& curl.exe -s -S -d '' "http://${RokuIP}:8060/launch/dev?playlist=$encoded" | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw 'Não consegui falar com o Roku. Em Configurações > Sistema > Configurações avançadas do sistema > Controle por apps móveis, deixe o acesso à rede como "Permissivo".'
}
Write-Host 'Lista enviada! O LivreTV vai abrir e carregar os canais.' -ForegroundColor Green
