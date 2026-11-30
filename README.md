# Tienda Web 2 - proyecto final

**Equipo:** Rafael Martínez Pérez, Juan Pablo y Axel Rosas.
**Materia:** Programación Web 2. **Docente:** Patricia Vega.

Tienda de tecnología: ASP.NET Core 8, SQLite, JWT y HTML/CSS/JavaScript. Retoma los conceptos de CRUD, paginación y JWT/API Key del semestre. Es una aplicación independiente: no modifica `nwind` ni necesita el túnel del otro equipo.

Repositorio: https://github.com/RafaelMtp/Proyecto-Final-Web2

## Abrir en Visual Studio 2022 (.NET 8)

1. Extrae **todo** el ZIP en una carpeta nueva. No abras archivos dentro del ZIP.
2. En Visual Studio Installer actualiza **Visual Studio 2022** e instala **Desarrollo de ASP.NET y web** y el **SDK .NET 8** (no solo el Runtime).
3. Haz doble clic en **CONFIGURAR_WINDOWS.cmd** una vez. Elige el correo y la contraseña del primer administrador. Se guardan como secretos de usuario de desarrollo fuera del proyecto; no se suben a Git.
4. Abre **Proyecto_Final_Web2.sln**, ubicado en la carpeta principal. El proyecto de inicio es **TiendaWeb2** y el perfil es **http**.
5. Presiona **F5** o **Ctrl+F5**. Abre **http://localhost:5187** y deja el servidor encendido.

Sin Visual Studio: abre **INICIAR_WINDOWS.cmd**. Para verificar solo la compilación, abre **VERIFICAR_WINDOWS.cmd**.

.NET 8 requiere Visual Studio 2022 17.8 o posterior; algunos SDK 8.0.4xx requieren una actualización posterior. Actualiza VS 2022 desde su instalador si no reconoce el SDK. Descarga: https://dotnet.microsoft.com/download/dotnet/8.0 . No se necesita Visual Studio 2026 para esta versión.

Si Windows bloquea la ejecución por haber descargado el ZIP, revisa sus Propiedades y desbloquéalo antes de extraerlo. El iniciador usa una política de ejecución limitada a su propio proceso.

### Si dice que no encuentra el proyecto

La solución debe conservar a su lado la carpeta `TiendaWeb2` con `TiendaWeb2.csproj`. No muevas solo el `.sln`. Los iniciadores incluidos usan rutas completas, incluso si la carpeta tiene espacios. Desde una terminal en esta carpeta, también puedes ejecutar:

```powershell
dotnet build Proyecto_Final_Web2.sln -c Release
dotnet run --project TiendaWeb2/TiendaWeb2.csproj --launch-profile http
```

La primera compilación necesita Internet para restaurar NuGet. El primer arranque crea SQLite en `TiendaWeb2/DatosLocal/tienda.db`, una clave JWT local y 34 productos de ejemplo. No necesitas SQL Server, MySQL ni Node.js para ejecutar la app.

`CONFIGURAR_WINDOWS.cmd` prepara al **primer** administrador. Ejecutarlo de nuevo no cambia la contraseña de una cuenta que ya existe. Conserva `DatosLocal` para no perder cuentas y ventas; no lo compartas ni borres una base con datos reales. Para esta entrega usa la carpeta nueva del ZIP y no copies una base de versiones anteriores. Si el puerto 5187 está ocupado, detén otra ejecución del proyecto.

Linux/macOS: `bash INICIAR.sh`. Producción: configura variables de entorno; los secretos de usuario solo se cargan en Development.

## Recorrido para hoy

1. Registra un cliente en **Ingresar**; inicia sesión, agrega un producto y registra una compra.
2. En **Mis ventas**, comprueba su historial. Cierra sesión.
3. Entra como administrador; en **Administración**, crea un empleado y otro administrador si hace falta.
4. Crea un producto, registra una venta manual con los selectores y descontinúa el producto vendido.
5. Intenta eliminarlo: debe aparecer que un producto vendido no se elimina.
6. Con el empleado, comprueba que no aparecen altas de personal ni botones de eliminar.
7. Con el cliente, visita `/gestion.html`: debe responder **403**. Sin sesión redirige al login.
8. Prueba tres contraseñas incorrectas en otra cuenta: el tercer fallo y los siguientes intentos devuelven **429** durante 15 minutos.

## Permisos

| Acción | Cliente | Empleado | Administrador |
|---|---|---|---|
| Consultar catálogo | Sí | Sí | Sí |
| Comprar / ver compras propias | Sí | No usa cuenta cliente | No usa cuenta cliente |
| Registrar ventas para clientes / ver todas | No | Sí | Sí |
| Crear y modificar productos | No | Sí | Sí |
| Borrar producto nunca vendido | No | No | Sí |
| Dar de baja / reactivar clientes | No | Sí | Sí |
| Crear empleados o administradores / suspender personal | No | No | Sí |

Los clientes se guardan en `Usuarios` con rol `Cliente`. Todo el personal, incluido el administrador inicial, tiene además un registro en `Empleados`.

## Archivos que deben estudiar

La guía `documentacion/Guia_Proyecto_Final_Web2.pdf` localiza los 13 puntos con archivos y líneas. En Visual Studio usa **Ctrl+Shift+F** y busca `PUNTO 1:` o el número correspondiente. Las rutas siguientes parten de `TiendaWeb2/`.

- `Program.cs`: configura servicios, base, primer administrador, JWT, permisos de URL y cabeceras.
- `Controllers/AuthController.cs`: registro, login, bloqueo, altas de personal y baja de cuentas.
- `Controllers/ProductosController.cs`: catálogo, paginación, CRUD y endpoint API Key.
- `Controllers/ClientesController.cs`: lista y baja lógica de clientes.
- `Controllers/VentasController.cs`: valida cliente/productos, consulta precios y guarda venta/stock en una transacción.
- `Models/Requests.cs`: DTO de entrada y sus validaciones.
- `Data/TiendaDb.cs`: tablas, índices únicos y relaciones.
- `Services/Seguridad.cs`: hash PBKDF2 y firma de JWT.
- `wwwroot/js/comun.js`: función `api` que añade Bearer, mensajes y sesión.
- `wwwroot/js/catalogo.js`: carrito, búsqueda, scroll y compra.
- `wwwroot/js/gestion.js`: formularios de productos, ventas y personal.

## Autenticación y seguridad

El login devuelve un JWT de dos horas. `sessionStorage` permite enviarlo con `Authorization: Bearer` a las APIs. Una cookie `HttpOnly` con el mismo JWT permite al servidor proteger las URL HTML antes de entregarlas. Esa cookie **no** autoriza la API por sí sola. Se usa `SameSite=Strict` y `Secure` cuando la conexión es HTTPS. El cierre de sesión borra ambas copias del navegador; no revoca copias de tokens previamente robadas. Una cuenta desactivada no puede usar su token mientras permanezca inactiva.

La API valida firma HS256, emisor, audiencia, caducidad, cuenta activa y rol actual. Un JWT está **firmado**, no cifrado: su contenido se puede leer; no lleva contraseña ni API Key. El servidor calcula los precios de las ventas; los enviados por el navegador no se utilizan. Los importes se guardan en centavos enteros.

Textos normalizados y validados, rechazo de etiquetas en campos de texto, `textContent` y CSP reducen el riesgo XSS. La política `frame-ancestors 'none'` y `X-Frame-Options: DENY` bloquean iframes. Las contraseñas nuevas usan PBKDF2-SHA256, salt individual y 600 000 iteraciones. Tres fallos bloquean una cuenta 15 minutos; hay además un límite de 30 peticiones de registro/login por minuto e IP.

## API Key

Configura `INTEGRATION_API_KEY` antes de arrancar la app. No la pongas en HTML/JS ni Git. El endpoint es `GET /api/productos/integracion` con cabecera `x-api-key`. Ejemplo en PowerShell, usando variables de tu sesión:

```powershell
$env:INTEGRATION_API_KEY="CLAVE_ALEATORIA_COMPARTIDA_CON_EL_OTRO_SERVIDOR"
# Reinicia el servidor con esa variable y prueba desde otra terminal:
Invoke-RestMethod http://localhost:5187/api/productos/integracion -Headers @{"x-api-key"="LA_MISMA_CLAVE"}
```

Este endpoint solo entrega código, nombre y existencias de productos disponibles. La API Key identifica a un sistema, no concede permisos de administrador y no sustituye el JWT de un usuario. Si no se configura, se rechaza el acceso.

## Pruebas reproducibles

```powershell
python pruebas/verificar_todo.py
```

Compila y arranca una instancia real aislada con SQLite temporal; no toca la base del equipo ni necesita que su servidor esté encendido. Requiere Python 3 y el SDK .NET 8. Si Python se llama `py`, utiliza `py pruebas/verificar_todo.py`.

Pruebas opcionales de navegador (requieren Node.js):

```powershell
npm install
npx playwright install chromium
$env:PROBAR_NAVEGADOR="1"
python pruebas/verificar_todo.py
```

Resultados de la revisión del 30/11/2026: 80 comprobaciones API y 19 de interfaz con servidor real. La compilación final se realiza sin errores ni advertencias. Detalle en `documentacion/RESULTADOS_API.json` y `RESULTADOS_INTERFAZ.json`. Estas pruebas no verifican un hosting externo.

## Publicación y Git

Lee `documentacion/PUBLICAR_Y_SEGURIDAD.md`. Hay plantillas para Linux con Nginx y systemd en `despliegue/`. Hosting, dominio adquirido y certificado público **siguen pendientes**: no se contrataron servicios ni se gastó dinero. GitHub Pages no ejecuta esta API .NET.

Para trabajar en el repositorio compartido, ejecuta `git clone https://github.com/RafaelMtp/Proyecto-Final-Web2.git`.

Para importar el historial local del bundle: `git clone Proyecto_Final_Web2_Git.bundle Proyecto_Final_Web2`. Para subirlo a un repositorio vacío, consulta `documentacion/COMO_SUBIR_GITHUB.txt`.

## Límites de la práctica

Es un registro de ventas académico: no cobra tarjetas ni procesa pagos. SQLite está pensado aquí para una instancia pequeña con almacenamiento persistente. `EnsureCreated` crea la base inicial; no migra una base antigua al cambiar tablas. El token en `sessionStorage` mantiene el estilo de la práctica, pero sigue siendo accesible al JavaScript de su origen. No se implementaron recuperación de contraseña ni renovación automática de JWT: tras dos horas hay que volver a ingresar.
