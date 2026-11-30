VISUAL STUDIO 2022 • .NET 8 • 30 NOVIEMBRE 2026

# Proyecto finalWeb 2

Equipo: Rafael Martínez Pérez, Juan Pablo y Axel Rosas.Docente: Patricia Vega. Instituto Tecnológico Superior del Sur de Guanajuato.

Tienda de tecnología con ASP.NET Core 8, SQLite, JWT, API Key y HTML/CSS/JavaScript. Esta guía sigue los 13 puntos de la captura y permite localizarlos dentro del código.

## Primero: abrir la versión corregida

1. Extrae todo el ZIP en una carpeta nueva. No ejecutes el proyecto dentro del archivo comprimido.

2. En Visual Studio Installer actualiza Visual Studio 2022 e instala Desarrollo de ASP.NET y web y el SDK .NET 8. El Runtime solo no compila.

3. Ejecuta CONFIGURAR_WINDOWS.cmd una vez. Elige y recuerda el correo y la contraseña del primer administrador.

4. Abre Proyecto_Final_Web2.sln, en la carpeta principal. Proyecto de inicio: TiendaWeb2. Perfil: http. Presiona F5 o Ctrl+F5.

5. Entra a http://localhost:5187. La base SQLite y 34 productos se crean automáticamente. No necesitas instalar un servidor de base de datos.

Alternativa rápida: doble clic en INICIAR_WINDOWS.cmd; deja esa ventana abierta. VERIFICAR_WINDOWS.cmd compila la solución sin arrancar el servidor.

## Qué se corrigió

La versión anterior apuntaba a .NET 10. Esta apunta a net8.0, usa paquetes compatibles y añade una solución .sln con la ruta correcta al proyecto. Los iniciadores usan rutas completas. La configuración inicial ahora también se carga al ejecutar desde Visual Studio.

Para ubicar un requisito: Ctrl+Shift+F y busca, por ejemplo, PUNTO 6:. Para saltar a una línea: abre el archivo, Ctrl+G y escribe el número. Las rutas de esta guía parten de la carpeta de la solución.


---


GUÍA DE REVISIÓN • PROGRAMACIÓN WEB 2

# 01-02 / Usuarios y ventas

## PUNTO 1. Registro, login, JWT y personal

TiendaWeb2/Controllers/AuthController.cs : 16

Registro: POST /api/auth/registro siempre crea rol Cliente; el cliente no puede elegir un rol superior.

TiendaWeb2/Controllers/AuthController.cs : 31

Login: compara la contraseña con su hash y emite el token si la cuenta está activa y no está bloqueada.

TiendaWeb2/Services/Seguridad.cs : 32

Tokens.Generar: firma el JWT, incluye usuario y rol, y establece vencimiento de dos horas.

TiendaWeb2/Controllers/AuthController.cs : 94

Empleado: [Authorize(Roles = "Administrador")] protege el alta de empleados y de otros administradores.

TiendaWeb2/Program.cs : 136

Primer arranque: crea al administrador en Usuarios y también en Empleados. El personal nuevo también queda en ambas tablas.

TiendaWeb2/Controllers/ProductosController.cs : 90

API Key adicional: GET /api/productos/integracion exige x-api-key. La clave se configura en el servidor; no va en el JavaScript.

Qué decir: “El JWT acredita la sesión. Lleva sub (usuario), role, name, iss, aud, nbf, exp y jti. Está firmado, no cifrado: se puede leer, pero modificarlo invalida la firma. No guarda la contraseña”.

## PUNTO 2. Ventas y baja lógica de clientes

TiendaWeb2/Controllers/VentasController.cs : 30

Crear: registra venta, detalles y reducción de existencias dentro de una transacción.

TiendaWeb2/Controllers/ClientesController.cs : 21

Estado: cambia Activo; no borra la fila del cliente ni sus ventas.

Demostración: compra como cliente, abre Mis ventas y después desactiva ese cliente desde Administración. El registro queda guardado y la API rechaza su token mientras esté inactivo.


---


GUÍA DE REVISIÓN • PROGRAMACIÓN WEB 2

# 03-05 / Permisos y respuestas

## PUNTO 3. Autorización de API y URL

TiendaWeb2/Program.cs : 43

AddJwtBearer valida firma, emisor, audiencia, vigencia, cuenta activa y coincidencia del rol con la base.

TiendaWeb2/Controllers/ProductosController.cs : 39

Los atributos [Authorize] y Roles se revisan en el backend; ocultar botones no concede ni quita permisos.

TiendaWeb2/Program.cs : 189

Antes de servir HTML: /gestion.html admite personal; /cuenta.html admite clientes. Sin sesión redirige al login; rol incorrecto recibe 403. También cubre URL con barras repetidas.

TiendaWeb2/Controllers/VentasController.cs : 22

Lista filtra por ClienteId cuando quien consulta es un cliente.

JWT y cookie: sessionStorage conserva el token para Authorization: Bearer. Una cookie HttpOnly permite comprobar la URL al navegar directamente. La cookie por sí sola no autoriza las APIs.

## PUNTO 4. Mensajes adecuados

TiendaWeb2/Program.cs : 37

Los errores de validación regresan un mensaje claro y los campos que requieren revisión.

TiendaWeb2/wwwroot/js/comun.js : 7

mensaje muestra texto de éxito o error; api comunica los errores HTTP al formulario.

Respuesta corta: 400 = datos inválidos; 401 = falta sesión válida; 403 = sin permiso; 409 = conflicto; 429 = bloqueo o exceso de intentos.

## PUNTO 5. Solo los datos necesarios

TiendaWeb2/Models/Requests.cs : 6

DTO de entrada: define los campos aceptados, sin recibir toda la entidad de base de datos.

TiendaWeb2/Controllers/AuthController.cs : 124

Ver devuelve Id, Nombre, Correo, Rol y Activo. No devuelve hash, salt ni contadores de intentos.

Demostración: en Herramientas del navegador, Red/Network, revisa la respuesta del login. Envía token y datos públicos del usuario; la contraseña y su hash no aparecen.


---


GUÍA DE REVISIÓN • PROGRAMACIÓN WEB 2

# 06 / Reglas de negocio

La API aplica estas reglas aunque alguien modifique los formularios o envíe peticiones sin usar la interfaz.

| Regla | Dónde y qué comprobar |

| --- | --- |

| Precio real | TiendaWeb2/Controllers/VentasController.cs:64 / Calcula el subtotal con PrecioCentavos consultado en SQLite. No acepta el precio del carrito. |

| Disponibilidad y stock | TiendaWeb2/Controllers/VentasController.cs:59 / Rechaza productos inexistentes, descontinuados o sin existencia suficiente. |

| Productos repetidos | TiendaWeb2/Controllers/VentasController.cs:38 / Rechaza repetir el mismo producto en los detalles de una venta. |

| Código duplicado | TiendaWeb2/Controllers/ProductosController.cs:45 / Normaliza el código a mayúsculas y comprueba que no exista. |

| Historial de ventas | TiendaWeb2/Controllers/ProductosController.cs:75 / No elimina un producto que ya aparece en una venta. Puede descontinuarse. |

| Duplicados en la base | TiendaWeb2/Data/TiendaDb.cs:16 / Índices únicos para correos, códigos y vínculo de empleados. |

## Ejemplo para defender el precio

El producto cuesta $299.00 en la base. Si un usuario intenta enviar un precio de $1.00, el servidor sigue calculando con 29900 centavos. Dos unidades suman 59800 centavos. El precio recibido del navegador no decide la venta.

TiendaWeb2/Controllers/VentasController.cs : 50

La transacción agrupa venta, detalles y stock. Si falla, no queda una compra guardada a medias.

Prueba realizada: dos compras simultáneas de la última unidad producen una compra aceptada y un conflicto 409. El stock final queda en cero, nunca negativo.

Demostración: crea un producto, repite su código, véndelo, intenta eliminarlo y después descontinúalo. Explica que las ventas históricas deben conservarse.


---


GUÍA DE REVISIÓN • PROGRAMACIÓN WEB 2

# 07-09 / Protección del acceso

## PUNTO 7. Evitar clickjacking / iframe

TiendaWeb2/Program.cs : 165

Cabecera X-Frame-Options: DENY. La CSP agrega frame-ancestors 'none'.

```

X-Frame-Options: DENY
Content-Security-Policy: ... frame-ancestors 'none'

```

Qué decir: “El navegador impide que otro sitio incruste nuestra página dentro de un iframe para engañar al usuario”. Mostrar las cabeceras en Network.

## PUNTO 8. Validar entradas y prevenir XSS

TiendaWeb2/Services/TextoPlanoAttribute.cs : 6

TextoPlanoAttribute rechaza etiquetas y caracteres de control en campos de texto. No admite HTML enriquecido.

TiendaWeb2/Models/Requests.cs : 7

Los DTO aplican TextoPlano, longitudes, correo, rangos numéricos y formatos permitidos.

TiendaWeb2/wwwroot/js/comun.js : 15

elemento usa textContent: los valores se muestran como texto y no se interpretan como HTML.

TiendaWeb2/Program.cs : 169

La Content-Security-Policy restringe scripts y recursos al propio sitio.

Demostración: intenta registrar un nombre con &lt;script&gt;. La API lo rechaza. Explica las tres capas: validación del servidor, salida como texto y CSP.

## PUNTO 9. Tres intentos de acceso

TiendaWeb2/Controllers/AuthController.cs : 44

Login guarda IntentosFallidos; al tercero fija BloqueadoHastaUtc a 15 minutos. Durante ese tiempo responde 429.

TiendaWeb2/Program.cs : 94

Límite adicional de 30 peticiones de registro/login por minuto y dirección IP.

Demostración: usa una cuenta de prueba y escribe tres contraseñas incorrectas. La tercera bloquea; ni la contraseña correcta entra durante el bloqueo. No bloqueen al administrador para la exposición. Se eligieron tres intentos; no se añadió CAPTCHA.


---


GUÍA DE REVISIÓN • PROGRAMACIÓN WEB 2

# 10-12 / Publicación y HTTPS

Estado real: pendientes de completar en un servidor público. El proyecto incluye configuración y guía, pero no se contrató hosting, no se adquirió un dominio y no se instaló un certificado público. GitHub almacena el código; no ejecuta esta API.

## PUNTO 10. Publicar en Azure o hosting

despliegue/nginx.conf.example : 1

Plantilla Nginx para enviar las peticiones al proceso .NET. Es configuración preparada, no evidencia de una publicación.

despliegue/web2.env.example : 1

Variables de entorno para producción. Los valores de ejemplo deben reemplazarse en el servidor.

despliegue/web2.service : 4

Plantilla systemd para mantener la aplicación ejecutándose.

```

dotnet publish TiendaWeb2/TiendaWeb2.csproj -c Release -o publicar

```

Para demostrarlo: URL pública accesible desde otro dispositivo y registro/login/venta funcionando después de reiniciar el servidor.

## PUNTO 11. Dominio adquirido

despliegue/nginx.conf.example : 4

server_name debe usar el dominio real y su DNS debe apuntar al hosting.

Para demostrarlo: dominio propio adquirido, DNS configurado y navegación con ese nombre. El valor .example incluido no es un dominio comprado ni operativo.

## PUNTO 12. Certificado y HTTPS

TiendaWeb2/Program.cs : 157

En producción activa HSTS y redirección HTTPS. El certificado se instala en el hosting o proxy.

Para demostrarlo: certificado válido en el navegador, dirección https:// y redirección desde HTTP. Un certificado local de desarrollo no demuestra este requisito público.

Procedimiento y precauciones: documentacion/PUBLICAR_Y_SEGURIDAD.md. Conserven SQLite en almacenamiento persistente y configuren secretos fuera de Git. .NET 8 se mantiene aquí por su entorno de clase; para una publicación permanente usen una versión soportada y repitan las pruebas. Su soporte terminó el 10/11/2026.


---


GUÍA DE REVISIÓN • PROGRAMACIÓN WEB 2

# 13 / Interfaz y asincronismo

## PUNTO 13. Frontend que puedan explicar

TiendaWeb2/Program.cs : 213

UseDefaultFiles y UseStaticFiles sirven los archivos de wwwroot.

TiendaWeb2/wwwroot/js/comun.js : 23

api: realiza fetch, añade Bearer, espera JSON y comunica errores.

TiendaWeb2/wwwroot/js/catalogo.js : 101

Botón Comprar: envía productoId y cantidad; la API responde el total real.

TiendaWeb2/wwwroot/js/gestion.js : 56

Formulario de productos: crea o modifica desde el panel del personal.

| Archivo en TiendaWeb2/wwwroot/ | Función |

| --- | --- |

| index.html + js/catalogo.js | Catálogo, filtro, páginas al hacer scroll, carrito y compra. |

| login.html + js/login.js | Registro y login; guarda el JWT y abre la pantalla permitida. |

| cuenta.html + js/cuenta.js | Historial de ventas del cliente autenticado. |

| gestion.html + js/gestion.js | Productos, clientes, ventas y personal según el rol. |

| css/estilos.css | Colores, espacios, tamaños, formularios y adaptación móvil. |

## Qué pasa al presionar un botón

El evento submit/click captura los datos. JavaScript llama a api(); esta usa fetch para enviar HTTP. El controlador valida permisos y datos, consulta SQLite y devuelve JSON. El frontend muestra el resultado.

async/await: permite esperar la respuesta de una operación asíncrona sin bloquear por esa espera la ejecución del resto de la página. El código que necesita el resultado continúa después de await. El botón se deshabilita durante la petición y se habilita al terminar.

Reparto sugerido: Rafa: interfaz y carrito. Juan Pablo: JWT, API Key y permisos. Axel: ventas, base, stock y baja lógica. Los tres deben poder explicar el recorrido completo de una compra.


---


GUÍA DE REVISIÓN • PROGRAMACIÓN WEB 2

# Pruebas y errores de arranque

Revisión del 30 de noviembre de 2026, con SDK .NET 8.0.428. Las pruebas locales usan SQLite real y cuentas temporales, sin modificar una base del equipo.

| Comprobación | Resultado observado |

| --- | --- |

| Compilación Debug y Release | Correctas: cero errores y cero advertencias. |

| Publicación Release | dotnet publish generó los archivos para el servidor. |

| API real | 86 comprobaciones correctas: roles, JWT, API Key, validaciones, ventas, stock y bloqueo. |

| Interfaz Chromium | 19 comprobaciones correctas: formularios, compras, permisos, vista móvil, filtros y scroll. |

| Arranque de desarrollo | Perfil http desde otra carpeta; primer administrador desde User Secrets; contraseña Unicode. |

| NuGet | La consulta de vulnerabilidades, incluidas dependencias transitivas, no reportó paquetes vulnerables. |

Evidencias: documentacion/RESULTADOS_API.json, RESULTADOS_INTERFAZ.json y RESULTADOS_ARRANQUE.json. La verificación local se hizo en Linux con el SDK 8; no automatiza la ventana de Visual Studio. El repositorio incluye además una tarea de compilación con MSBuild de VS 2022 en Windows.

```

python pruebas/verificar_todo.py

```

Requiere Python 3 y SDK .NET 8. Compila y arranca otra instancia con una base temporal. Las pruebas opcionales del navegador y sus dependencias están explicadas en README.md. No se necesita Node.js para usar la tienda.

| Si aparece... | Qué revisar |

| --- | --- |

| No se encuentra el proyecto | Extraer todo el ZIP y abrir Proyecto_Final_Web2.sln; mantener TiendaWeb2/TiendaWeb2.csproj en su ruta. |

| SDK no encontrado / NETSDK1045 | Instalar SDK .NET 8 y actualizar VS 2022; reiniciar Visual Studio. |

| Error NuGet / NU1301 | La primera restauración requiere Internet y acceso a nuget.org. |

| Primer administrador sin configurar | Ejecutar CONFIGURAR_WINDOWS.cmd antes de F5. |

| Puerto 5187 ocupado | Detener la otra ejecución antes de iniciar esta. |


---


GUÍA DE REVISIÓN • PROGRAMACIÓN WEB 2

# Guion para defender el proyecto

Presentación breve: “Nuestra tienda tiene una API en ASP.NET Core 8. Los clientes se registran y compran. El personal trabaja según su rol. El servidor comprueba permisos, usa el precio de la base y guarda cada venta con su actualización de existencias”.

## Recorrido de 8 a 10 minutos

1. Registrar un cliente y comprar. Mostrar el historial y explicar precio/stock.

2. Entrar como administrador, crear un empleado y mostrar dónde se permite otro administrador.

3. Crear un producto, repetir su código, venderlo y mostrar el rechazo al eliminarlo.

4. Dar de baja un cliente. Explicar que sus ventas permanecen guardadas.

5. Abrir /gestion.html como cliente: 403. Abrirlo sin sesión: redirección al login.

6. Bloquear una cuenta de prueba con tres fallos. Mostrar los comentarios PUNTO 1 a PUNTO 9 y PUNTO 13.

7. Para PUNTO 10 a PUNTO 12, distinguir las plantillas de la evidencia pública todavía pendiente.

## Respuestas que deben dominar

| Pregunta | Respuesta |

| --- | --- |

| ¿Autenticación o autorización? | Autenticación comprueba quién eres; autorización decide qué puedes hacer. |

| ¿Qué es un endpoint? | Un método HTTP y una ruta: POST /api/ventas registra una venta. |

| ¿Por qué no confiar en el carrito? | El usuario controla el navegador. El servidor valida y vuelve a consultar el precio. |

| ¿Salir invalida todo JWT? | Borra la sesión de ese navegador. Una copia del JWT sigue vigente hasta vencer; una cuenta inactiva es rechazada. |

| ¿Qué es baja lógica? | Marcar Activo=false, conservando el registro y el historial. |

## Referencias técnicas

Microsoft: requisitos de .NET 8 y Visual Studio

Microsoft: secretos de desarrollo

Microsoft: JWT Bearer

Microsoft: soporte de .NET

OWASP: prevención de XSS

Repositorio: github.com/RafaelMtp/Proyecto-Final-Web2