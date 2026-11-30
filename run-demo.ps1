param([switch]$UseRunningDatabase)

$ErrorActionPreference = 'Stop'
$project = $PSScriptRoot
$backend = Join-Path $project 'backend'
$frontend = Join-Path $project 'frontend'
$runtime = Join-Path $project '.demo-runtime'
New-Item -ItemType Directory -Force -Path $runtime | Out-Null
Push-Location $project
try {
    if (-not (Test-Path -LiteralPath .env)) {
        $randomHex = { [Convert]::ToHexString([System.Security.Cryptography.RandomNumberGenerator]::GetBytes(32)) }
        @(
            'DB_USER=ssp_owner'
            "DB_PASSWORD=$(& $randomHex)"
            "DB_APP_PASSWORD=$(& $randomHex)"
            'DB_NAME=ssp'
            'DB_PORT=55437'
            'APP_PORT=18080'
            'WEB_PORT=18081'
            "JWT_SECRET=$(& $randomHex)"
            'CORS_ALLOWED_ORIGINS=http://127.0.0.1:4173'
            'COOKIE_SECURE=false'
            'PASSWORD_RESET_LOG_LINK=false'
        ) | Set-Content -LiteralPath .env
    }
    $settings = @{}
    foreach ($line in Get-Content -LiteralPath .env) {
        if ($line -match '^([A-Z_]+)=(.*)$') { $settings[$Matches[1]] = $Matches[2] }
    }
    if (-not $UseRunningDatabase) {
        docker compose -p demo-sen-support up -d --wait db
        if ($LASTEXITCODE -ne 0) { throw 'PostgreSQL startup failed.' }
    }
    $env:JWT_SECRET = $settings.JWT_SECRET
    $env:COOKIE_SECURE = 'false'
    $env:PASSWORD_RESET_LOG_LINK = 'false'
    $env:CORS_ALLOWED_ORIGINS = 'http://127.0.0.1:4173'
    $env:API_ADDR = "127.0.0.1:$($settings.APP_PORT)"
    $env:AUTO_MIGRATE = 'false'
    $env:VITE_API_PROXY = "http://$($env:API_ADDR)"
    $owner = [uri]::EscapeDataString($settings.DB_PASSWORD)
    $app = [uri]::EscapeDataString($settings.DB_APP_PASSWORD)
    $database = "127.0.0.1:$($settings.DB_PORT)/$($settings.DB_NAME)?sslmode=disable"
    $env:DATABASE_URL = "postgres://$($settings.DB_USER):${owner}@$database"
    $apiExe = Join-Path $runtime 'api.exe'
    Set-Location $backend
    go build -o $apiExe ./cmd/api
    if ($LASTEXITCODE -ne 0) { throw 'Go build failed.' }
    & $apiExe migrate
    if ($LASTEXITCODE -ne 0) { throw 'Migrations failed.' }
    & $apiExe seed
    if ($LASTEXITCODE -ne 0) { throw 'Synthetic seed failed.' }
    $env:DATABASE_URL = "postgres://ssp_app:${app}@$database"
    $api = Start-Process -FilePath $apiExe -ArgumentList 'serve' -WorkingDirectory $backend -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $runtime 'api.stdout.log') -RedirectStandardError (Join-Path $runtime 'api.stderr.log')
    $api.Id | Set-Content -LiteralPath (Join-Path $runtime 'api.pid')
    Set-Location $frontend
    if (-not (Test-Path -LiteralPath 'node_modules/.bin/vite.cmd')) {
        npm.cmd ci --no-fund --no-audit
        if ($LASTEXITCODE -ne 0) { throw 'Frontend dependency installation failed.' }
    }
    npm.cmd run build
    if ($LASTEXITCODE -ne 0) { throw 'Frontend build failed.' }
    $vite = Join-Path $frontend 'node_modules/vite/bin/vite.js'
    $web = Start-Process -FilePath (Get-Command node.exe).Source -ArgumentList @("`"$vite`"", 'preview', '--strictPort') -WorkingDirectory $frontend -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $runtime 'web.stdout.log') -RedirectStandardError (Join-Path $runtime 'web.stderr.log')
    $web.Id | Set-Content -LiteralPath (Join-Path $runtime 'web.pid')
    Write-Output "Frontend: http://127.0.0.1:4173 (process $($web.Id)); API: $env:VITE_API_PROXY (process $($api.Id))"
} finally {
    Pop-Location
}
