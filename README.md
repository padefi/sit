# S.I.T. — Sistema Integral de Tesorería

Aplicación web para la gestión y administración financiera de pequeñas y medianas empresas (PyMEs).

S.I.T. permite administrar ingresos, egresos, comprobantes, proveedores y movimientos de tesorería desde una única plataforma. Incluye herramientas de consulta, búsqueda, filtrado y generación de informes para facilitar el control financiero y el seguimiento de las operaciones.

El proyecto utiliza **Laravel, Vue.js, Inertia.js y Docker**, con un entorno de ejecución preparado para levantar la aplicación sin instalar PHP, Composer, Node.js ni MySQL en el equipo local.

---

## Índice

- [Funcionalidades](#funcionalidades)
- [Tecnologías](#tecnologías)
- [Requisitos](#requisitos)
- [Instalación con Docker](#instalación-con-docker)
- [Acceso al sistema](#acceso-al-sistema)
- [Comandos útiles](#comandos-útiles)
- [Persistencia de datos](#persistencia-de-datos)
- [Solución de problemas](#solución-de-problemas)
- [Autor](#autor)

---

## Funcionalidades

### Inicio

- Resumen de comprobantes pendientes de tesorería.
- Resumen de movimientos diarios.
- Resumen de facturas pendientes de proveedores.

### Configuración

**Bancos**

- Alta, baja y modificación de bancos.
- Administración de cuentas bancarias.

**Relaciones**

- Relación entre tipos y subtipos.
- Administración de subtipos.
- Relación entre subtipos y gastos.
- Relación entre subtipos y proveedores.
- Administración de gastos.

**Retenciones**

- Administración de retenciones de Ganancias.
- Administración de retenciones SUSS.
- Administración de retenciones de IVA.

### Operaciones

**Comprobantes**

- Administración de comprobantes de tesorería.

**Movimientos diarios**

- Registro y consulta de movimientos de ingresos y egresos.

**Proveedores**

- Administración de proveedores.
- Administración de facturas.
- Generación de órdenes de pago y cobro para tesorería.

### Panel de usuarios

- Administración de usuarios.
- Gestión de accesos según roles y permisos.
- Funcionalidad disponible para los perfiles autorizados.

---

## Tecnologías

| Tecnología                | Uso                              |
| ------------------------- | -------------------------------- |
| Laravel 11                | Backend y lógica de negocio      |
| PHP 8.2                   | Lenguaje del backend             |
| Vue.js                    | Interfaz de usuario              |
| Inertia.js                | Integración entre Laravel y Vue  |
| PrimeVue 3.53             | Componentes de interfaz          |
| Tailwind CSS              | Estilos                          |
| Vite                      | Compilación de recursos frontend |
| MySQL 8.4                 | Base de datos                    |
| Laravel Reverb            | Comunicación en tiempo real      |
| Laravel Sanctum           | Autenticación                    |
| Spatie Laravel Permission | Roles y permisos                 |
| mPDF                      | Generación de documentos PDF     |
| Maatwebsite Excel         | Exportación de información       |
| Docker Compose            | Entorno de ejecución             |

---

## Requisitos

Para ejecutar el proyecto necesitás:

- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- Git, para clonar el repositorio.

Docker Desktop debe estar iniciado y configurado para utilizar contenedores Linux.

No es necesario instalar PHP, Composer, Node.js, Apache ni MySQL en el equipo local.

---

## Instalación con Docker

### 1. Clonar el repositorio

```bash
git clone https://github.com/padefi/sit.git
```

Ingresar al directorio del proyecto:

```bash
cd sit
```

### 2. Configurar las variables de entorno

Crear el archivo `.env` a partir del archivo de ejemplo:

```bash
cp .env.example .env
```

En Windows PowerShell también podés utilizar:

```powershell
Copy-Item .env.example .env
```

Revisar la configuración del archivo `.env` y verificar especialmente los siguientes valores para el entorno Docker:

```dotenv
APP_ENV=production
APP_DEBUG=false
APP_URL=http://localhost:8080

DB_CONNECTION=mysql
DB_HOST=db
DB_PORT=3306
DB_DATABASE=sit
DB_USERNAME=sit_user
DB_PASSWORD=una_contraseña
MYSQL_ROOT_PASSWORD=otra_contraseña

REVERB_HOST=reverb
REVERB_PORT=8081
REVERB_SCHEME=http

VITE_REVERB_HOST=localhost
VITE_REVERB_PORT=8081
VITE_REVERB_SCHEME=http
```

**Importante:** Los valores de base de datos deben coincidir con las credenciales configuradas en `docker-compose.yml`. Si modificás alguna credencial, actualizala también en ambos archivos.

### 3. Construir e iniciar los contenedores

Desde la raíz del proyecto, ejecutar:

```bash
docker compose up -d --build
```

Docker descargará las imágenes necesarias, construirá la aplicación e iniciará los servicios configurados.

La primera ejecución puede demorar algunos minutos.

### 4. Generar la clave de Laravel

Una vez iniciado el contenedor de la aplicación:

```bash
docker compose exec -u root app php artisan key:generate
```

Este comando genera automáticamente `APP_KEY` y la guarda en el archivo `.env`. No es necesario copiarla manualmente.

### 5. Preparar la base de datos

Ejecutar las migraciones:

```bash
docker compose exec -u www-data app php artisan migrate --seed
```

Este comando crea la estructura de la base de datos y ejecuta los seeders disponibles.

### 6. Acceder a la aplicación

Cuando los contenedores estén funcionando, ingresar desde el navegador:

**Aplicación:** http://localhost:8080

**Laravel Reverb:** puerto `8081` (comunicación en tiempo real).

---

## Acceso al sistema

El proyecto incluye usuarios de prueba creados mediante los seeders:

| Usuario   | Contraseña    | Perfil         |
| --------- | ------------- | -------------- |
| admin     | administrador | Admin          |
| jperez    | 12345678      | Tesorero       |
| jgonzalez | 12345678      | Auxiliar       |
| rgomez    | 12345678      | Administrativo |

Estas credenciales son únicamente para pruebas y demostración. No deben utilizarse en un entorno real.

---

## Comandos útiles

Todos los comandos de Laravel se ejecutan dentro del contenedor `app`.

**Consultar el estado de los contenedores:**

```bash
docker compose ps
```

**Ver los registros de la aplicación:**

```bash
docker compose logs -f app
```

**Ver los registros de Reverb:**

```bash
docker compose logs -f reverb
```

**Ejecutar comandos de Artisan:**

```bash
docker compose exec -u www-data app php artisan
```

**Limpiar las cachés de Laravel:**

```bash
docker compose exec -u www-data app php artisan optimize:clear
```

**Muestra el registro de errores de Laravel:**

```bash
docker compose exec app sh -c "cat storage/logs/laravel.log"
```

**Reiniciar los servicios:**

```bash
docker compose restart
```

**Detener los contenedores:**

```bash
docker compose down
```

Para volver a iniciar el proyecto:

```bash
docker compose up -d
```

---

## Persistencia de datos

Docker Compose utiliza volúmenes para conservar información entre ejecuciones:

- **mysql_data:** almacena los datos de MySQL.
- **storage_data:** conserva los archivos almacenados por Laravel.

Al detener los contenedores con `docker compose down`, los volúmenes se mantienen.

**Advertencia:** No ejecutar `docker compose down -v` salvo que se desee eliminar también los volúmenes y perder los datos persistidos.

---

## Solución de problemas

**La aplicación no inicia**

Verificar que Docker Desktop esté funcionando y consultar:

```bash
docker compose ps
docker compose logs app
```

**No se puede conectar a la base de datos**

Comprobar que el servicio `db` esté iniciado y que las credenciales de `.env` coincidan con las de `docker-compose.yml`.

**Los cambios del frontend no aparecen**

Reconstruir la imagen:

```bash
docker compose build --no-cache app
docker compose up -d --force-recreate app
```

**Se necesita consultar el log de Laravel**

```bash
docker compose exec app tail -n 100 storage/logs/laravel.log
```

---

## Autor

**Desarrollado por Pablo De Filpo**
