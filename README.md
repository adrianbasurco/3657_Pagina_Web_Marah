# Marah – Sitio web de venta de kéfir

Sitio web de Marah, emprendimiento de kéfir de leche artesanal. Incluye una tienda pública, un panel de administración con inicio de sesión y una API REST desarrollada en PHP + MySQL.

**Curso:** Programación Web Básica · ISIL · Periodo 2026-20  
**Alumno:** Adrian Basurco

## Funcionalidades

- **Tienda (`index.html`):** catálogo y buscador con filtros por nombre, categoría, stock y rango de precio, cargados desde la base de datos.
- **Panel de administración (`admin.html`):** crear, editar y eliminar productos (CRUD completo).
- **Inicio de sesión (`login.html`):** solo un usuario autenticado puede acceder al panel y modificar productos.
- **API REST:** responde en formato JSON y protege mediante sesiones los endpoints que modifican datos.

## Tecnologías

| Capa | Tecnología |
|---|---|
| Presentación | HTML, Tailwind CSS 3, JavaScript (`fetch`) |
| Servicio | PHP 8.1 (POO, MVC simple, Composer con autoload PSR-4) |
| Datos | MySQL 8.0 con PDO y procedimientos almacenados |
| Seguridad | `password_hash` / `password_verify`, sesiones de PHP |

## Requisitos

- PHP 8.1 o superior.
- [Composer](https://getcomposer.org/).
- MySQL 8.0.
- Apache con `mod_rewrite` activo (por ejemplo, XAMPP).
- Node.js 18 o superior (solo para compilar el CSS de Tailwind).

## Instalación

1. **Clonar el proyecto** dentro de `htdocs`:

   ```bash
   cd C:\xampp\htdocs
   git clone https://github.com/adrianbasurco/3657_Pagina_Web_Marah.git marah
   cd marah
   ```

2. **Instalar las dependencias de PHP** (genera la carpeta `vendor/` y el autoload):

   ```bash
   composer install
   ```

3. **Crear la base de datos:**

   Abrir MySQL Workbench y ejecutar el archivo `PA3_Marah_BD.sql`.

   Este archivo contiene toda la estructura de la base de datos `marah_db` en un solo script, incluyendo:

   - Todas las tablas del sistema, incluida `usuarios`.
   - Relaciones y claves foráneas.
   - Registros de prueba.
   - Índices y restricciones.
   - Procedimientos almacenados, incluido `sp_registrar_pedido` y `sp_validar_usuario`.

   **Importante:** la base de datos se encuentra unificada en un único archivo SQL. Ya no es necesario ejecutar un archivo adicional para crear la tabla de usuarios, porque `usuarios.sql` fue eliminado del proyecto.

   ⚠️ El script elimina y vuelve a crear `marah_db` si ya existe. Esto borra los datos anteriores de esa base de datos.

4. **Crear el usuario administrador:**

   Primero, generar el hash de la contraseña desde la terminal de Windows con XAMPP:

   ```bash
   C:\xampp\php\php.exe -r "echo password_hash('tu_clave', PASSWORD_DEFAULT);"
   ```

   Luego, insertar el usuario en MySQL utilizando el hash generado:

   ```sql
   INSERT INTO usuarios (nombre, correo, password)
   VALUES ('Nombre', 'correo@ejemplo.com', 'HASH_GENERADO');
   ```

   ⚠️ Nunca guardar la contraseña en texto plano ni escribirla directamente en archivos del proyecto.

5. **Configurar la conexión a la base de datos:**

   Copiar `config/env.example.php` como `config/env.php` y completar los datos de conexión:

   ```php
   'DB_USER' => 'root',
   'DB_PASS' => 'tu_contraseña',
   ```

   El archivo `env.php` está incluido en `.gitignore`, por lo que no se sube al repositorio.

6. **Compilar el CSS** (solo si se modifican clases de Tailwind):

   ```bash
   npm install
   npm run build
   ```

   Durante el desarrollo, ejecutar `npm run dev` para regenerar el CSS automáticamente al guardar los cambios.

## Páginas

| Página | URL | Acceso |
|---|---|---|
| Tienda | `http://localhost/marah/public/` | Público |
| Iniciar sesión | `http://localhost/marah/public/login.html` | Público |
| Panel de administración | `http://localhost/marah/public/admin.html` | Requiere sesión |

## Endpoints de la API

**Base:** `http://localhost/marah/public/api`

| Método | Ruta | Descripción | Acceso |
|---|---|---|---|
| GET | `/productos` | Lista los productos activos con su categoría | Público |
| GET | `/productos/{id}` | Obtiene un producto por su ID | Público |
| POST | `/productos` | Crea un producto nuevo | 🔐 |
| PUT | `/productos/{id}` | Actualiza todos los datos de un producto | 🔐 |
| DELETE | `/productos/{id}` | Desactiva un producto (borrado lógico) | 🔐 |
| GET | `/categorias` | Lista las categorías activas | Público |
| GET | `/clientes` | Lista los clientes | 🔐 |
| POST | `/login` | Inicia sesión con `correo` y `password` | Público |
| POST | `/logout` | Cierra la sesión | Público |
| GET | `/sesion` | Indica si hay una sesión activa y el nombre del usuario | Público |

🔐 = requiere haber iniciado sesión. Sin sesión, la API responde con **401**.

### Formato de respuesta

Todas las respuestas tienen la misma estructura:

```json
{
  "success": true,
  "message": "Productos obtenidos correctamente",
  "data": []
}
```

Si ocurre un error, `success` es `false`, no se devuelve `data` y se utiliza el código HTTP correspondiente.

| Código | Significado |
|---|---|
| 200 | Operación exitosa |
| 201 | Recurso creado (POST) |
| 400 | Datos enviados incorrectos o incompletos |
| 401 | No autenticado o credenciales incorrectas |
| 404 | Recurso o ruta no encontrados |
| 500 | Error del servidor (por ejemplo, falla la conexión a la BD) |

## Estructura del proyecto

```text
├── app/
│   ├── Controllers/        # Reciben la petición, validan y responden
│   ├── Middleware/         # CORS y AuthMiddleware (protección con sesión)
│   └── Models/             # Consultas SQL y llamadas a procedimientos
├── config/                 # Conexión a la BD (env.php, no se sube)
├── core/                   # Router, Request, Response
├── public/                 # Raíz web: todo lo que ve el navegador
│   ├── index.php           # Punto de entrada de la API
│   ├── .htaccess           # Redirige /api/... a index.php
│   ├── index.html          # Tienda
│   ├── login.html          # Inicio de sesión
│   ├── admin.html          # Panel de administración
│   ├── js/                 # app.js, login.js, admin.js
│   ├── css/output.css      # CSS generado por Tailwind
│   └── img/
├── routes/api.php          # Definición de rutas
├── src/styles.css          # Entrada de Tailwind (@tailwind + @apply)
├── PA3_Marah_BD.sql        # Script único de creación de la base de datos
├── composer.json
└── package.json
```

## Problemas comunes

- **"Ruta no encontrada" en todas las URLs:** revisar que en `httpd.conf` de Apache esté habilitado `AllowOverride All`.
- **"Error al conectar con la base de datos":** revisar los datos de `config/env.php` y comprobar que MySQL esté encendido.
- **Error con `vendor/autoload.php`:** ejecutar `composer install`.
- **La página se ve sin estilos o con imágenes gigantes:** ejecutar `npm run build` y recargar con `Ctrl + F5`.
- **La API dice "Faltan datos obligatorios" aunque se enviaron:** revisar que el JSON esté correctamente escrito.
- **"Credenciales incorrectas" con la contraseña correcta:** comprobar que el usuario administrador se haya registrado utilizando un hash generado con `password_hash`, y no la contraseña en texto plano.