# Validación de la versión .NET 8 - 30 de noviembre de 2026

- SDK real .NET 8.0.428 y runtime ASP.NET Core 8.0.34 en Linux.
- Solución Proyecto_Final_Web2.sln: Debug y Release sin errores ni advertencias.
- dotnet publish Release completado.
- 86 comprobaciones API con servidor y SQLite reales: registro, JWT, roles, URL, validaciones, API Key, compras, bloqueo y concurrencia.
- 19 comprobaciones de navegador Chromium/Playwright: formularios reales, compras, roles, pantalla móvil, filtro, scroll y sin errores JavaScript.
- Arranque del perfil http en Debug desde otra carpeta con espacios.
- Primer administrador leído desde User Secrets sin ADMIN_EMAIL/ADMIN_PASSWORD; contraseña Unicode conservada.
- Auditoría NuGet de dependencias directas y transitivas: no reportó paquetes vulnerables.
- Evidencias detalladas: RESULTADOS_API.json, RESULTADOS_INTERFAZ.json y RESULTADOS_ARRANQUE.json.
- La compilación local usa el SDK de .NET 8. No se automatizó la ventana de Visual Studio. El workflow incluye Windows 2022 con MSBuild de VS 2022; su resultado se consulta en GitHub Actions.
- Hosting público, dominio y certificado no se probaron: siguen pendientes de despliegue real.

## Cambios para resolver el problema comunicado

La entrega anterior apuntaba a net10.0. Esta apunta a net8.0 y fija C# 12.
La solución .sln queda en la raíz con referencia relativa al .csproj. global.json
selecciona SDK 8 sin saltar a .NET 10. .vsconfig solicita la carga de trabajo web.
CONFIGURAR_WINDOWS.cmd prepara los datos del primer administrador fuera del proyecto,
para que funcionen tanto con F5 como con los iniciadores de terminal. Los iniciadores
resuelven rutas desde su propia carpeta, incluso si contienen espacios.

## Repetir pruebas

Ejecutar `python pruebas/verificar_todo.py`. Para incluir el navegador, seguir README.md.
Las pruebas usan credenciales aleatorias y una base temporal; no contienen datos del equipo.
No se modifican ni se borran las cuentas y ventas de DatosLocal.

Se corrigieron dos casos encontrados en la verificación adicional: las conexiones
SQLite del verificador se cierran explícitamente para liberar la base temporal
en Windows, y el filtro de URL privadas también reconoce barras repetidas.
Las seis pruebas nuevas cubren usuarios anónimos, clientes sin permiso y
clientes autorizados usando esas variantes de URL.
