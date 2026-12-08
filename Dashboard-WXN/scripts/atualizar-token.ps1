$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '..')
$previousOverride = $env:WHATSAPP_ACCESS_TOKEN
try {
    $path = (Resolve-Path '.env').Path
    $original = [IO.File]::ReadAllText($path)
    $settings = ConvertFrom-StringData (($original -split '\r?\n' |
        Where-Object { $_ -match '^WHATSAPP_(API_VERSION|PHONE_NUMBER_ID)=' }) -join "`n")
    $pattern = '(?m)^WHATSAPP_ACCESS_TOKEN=[^\r\n]*'
    if ([regex]::Matches($original, $pattern).Count -ne 1) {
        throw 'Esperada uma entrada WHATSAPP_ACCESS_TOKEN no .env.'
    }
    [void](Read-Host 'Clique em Copiar no painel da Meta e depois pressione Enter aqui')
    $token = ([string](Get-Clipboard -Raw)).Trim()
    if ($token -notmatch '^EAA[A-Za-z0-9_-]{50,}$') {
        throw 'A area de transferencia nao contem o token da Meta.'
    }
    $uri = 'https://graph.facebook.com/{0}/{1}?fields=id' -f $settings.WHATSAPP_API_VERSION, $settings.WHATSAPP_PHONE_NUMBER_ID
    $phone = Invoke-RestMethod -Uri $uri -Headers @{ Authorization = "Bearer $token" } -TimeoutSec 20
    if ($phone.id -ne $settings.WHATSAPP_PHONE_NUMBER_ID) { throw 'Numero nao confirmado pela Meta.' }
    docker compose ps --services | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Docker indisponivel.' }
    $temp = Join-Path (Split-Path $path) ('.env.' + [guid]::NewGuid() + '.tmp')
    try {
        [IO.File]::WriteAllText($temp, [regex]::Replace($original, $pattern, "WHATSAPP_ACCESS_TOKEN=$token"))
        [IO.File]::Replace($temp, $path, [System.Management.Automation.Language.NullString]::Value)
    } finally {
        if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp }
    }
    $env:WHATSAPP_ACCESS_TOKEN = $token
    docker compose up -d --no-deps app
    if ($LASTEXITCODE -ne 0) { throw 'Token salvo. Falha ao recriar o servico app.' }
    $active = docker compose exec -T app printenv WHATSAPP_ACCESS_TOKEN
    if ($LASTEXITCODE -ne 0 -or $active -cne $token) { throw 'Token no aplicativo ainda nao confirmado.' }
    if (([string](Get-Clipboard -Raw)).Trim() -ceq $token) { Set-Clipboard -Value ' ' }
    Write-Host 'Token aceito pela Meta para o numero de producao e confirmado no container.'
} finally {
    $env:WHATSAPP_ACCESS_TOKEN = $previousOverride
    Pop-Location
}
