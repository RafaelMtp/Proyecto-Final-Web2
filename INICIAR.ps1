$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    & (Join-Path $PSScriptRoot 'CONFIGURAR.ps1') -SoloSiFalta
    $proyecto = Join-Path $PSScriptRoot 'TiendaWeb2\TiendaWeb2.csproj'
    Write-Host 'Abre http://localhost:5187 cuando aparezca Now listening.'
    & dotnet run --project $proyecto --launch-profile http
    if ($LASTEXITCODE -ne 0) { throw 'No pudo arrancar. Revisa el mensaje anterior.' }
}
finally { Pop-Location }
