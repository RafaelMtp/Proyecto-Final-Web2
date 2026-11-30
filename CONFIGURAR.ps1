param([switch]$SoloSiFalta)
$ErrorActionPreference = 'Stop'
# Conserva acentos al enviar la configuracion a dotnet.
$OutputEncoding = [System.Text.UTF8Encoding]::new($false)
Push-Location $PSScriptRoot
try {
    if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
        throw 'Instala el SDK .NET 8 y vuelve a abrir la terminal.'
    }
    $version = & dotnet --version
    if ($LASTEXITCODE -ne 0 -or $version -notmatch '^8\.') {
        throw 'Falta un SDK .NET 8. En Visual Studio Installer instala Desarrollo de ASP.NET y web.'
    }
    $proyecto = Join-Path $PSScriptRoot 'TiendaWeb2\TiendaWeb2.csproj'
    if ($SoloSiFalta) {
        if ($env:ADMIN_EMAIL -and $env:ADMIN_PASSWORD) { return }
        $guardados = & dotnet user-secrets list --project $proyecto
        if ($LASTEXITCODE -ne 0) { throw 'No se pudo consultar la configuracion local.' }
        if (($guardados -match '^Admin:Correo = ') -and ($guardados -match '^Admin:Clave = ')) { return }
    }
    Write-Host 'Primer administrador: estos datos se guardan fuera del proyecto.'
    Write-Host 'Si la base ya tiene administrador, esto NO cambia su contrasena.'
    $correo = (Read-Host 'Correo del administrador').Trim().ToLowerInvariant()
    if ($correo -notmatch '^[^\s@]+@[^\s@]+\.[^\s@]+$') { throw 'Escribe un correo valido.' }
    $segura = Read-Host 'Contrasena (8 a 72 caracteres)' -AsSecureString
    $clave = [System.Net.NetworkCredential]::new('', $segura).Password
    if ($clave.Length -lt 8 -or $clave.Length -gt 72) { throw 'La contrasena debe tener de 8 a 72 caracteres.' }
    # PUNTO 1: prepara el primer administrador sin poner su clave en Git.
    @{ 'Admin:Correo' = $correo; 'Admin:Clave' = $clave } | ConvertTo-Json -Compress |
        & dotnet user-secrets set --project $proyecto
    if ($LASTEXITCODE -ne 0) { throw 'No se guardo la configuracion. Revisa el error anterior.' }
    Write-Host 'Listo. Abre Proyecto_Final_Web2.sln y ejecuta TiendaWeb2 con el perfil http.'
}
finally {
    $clave = $null
    $guardados = $null
    Pop-Location
}
