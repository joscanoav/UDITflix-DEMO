# Laboratorio integrador · UDITflix-DEMO

## Administración de MySQL 8.4: roles, privilegios y copias de seguridad

| | |
|---|---|
| **Módulo** | 0377 · Administración de Sistemas Gestores de Bases de Datos |
| **Curso** | 2.º ASIR · 2026/2027 |
| **Proyecto** | UDITflix |
| **Entorno** | MySQL 8.4 + Windows 11 + máquina virtual + Git Bash + DBeaver + Spring Boot |
| **Duración orientativa** | 3 horas |

---

## 1. Objetivo del laboratorio

En este laboratorio trabajarás con una aplicación real de demostración: **UDITflix-DEMO**.

El profesor te proporcionará un repositorio con una API REST desarrollada con Java y Spring Boot, junto con los scripts SQL necesarios para reproducir su base de datos.

Tu responsabilidad **no** es desarrollar la aplicación Java. Tu responsabilidad es **administrar MySQL**: preparar la base de datos, configurar cuentas y privilegios y garantizar que la información pueda recuperarse después de una incidencia.

### Objetivo A. Seguridad y administración de MySQL

- Recrear una base de datos existente mediante scripts SQL.
- Crear tablas y cargar datos ficticios.
- Crear roles y usuarios.
- Aplicar el principio de mínimo privilegio.
- Comprobar qué operaciones puede realizar cada usuario.
- Conseguir que la API se conecte a MySQL con una cuenta restringida.

### Objetivo B. Protección y recuperación de datos

- Generar una copia de seguridad de MySQL.
- Comprobar que el archivo de copia existe.
- Simular una incidencia sin destruir la base original.
- Restaurar la información en una base de datos independiente.
- Verificar que los registros recuperados coinciden con los originales.

Al terminar, deberás poder demostrar que tu base de datos funciona, que la API accede únicamente a la información autorizada y que puedes recuperar los datos desde una copia de seguridad.

---

## 2. Escenario profesional

Trabajas como administrador de bases de datos en una empresa con una aplicación de catálogo multimedia.

La aplicación UDITflix consulta información almacenada en MySQL. El equipo de desarrollo necesita que la base de datos esté disponible, pero no quiere que la cuenta de la aplicación tenga permisos administrativos.

Debes preparar el servidor MySQL para que:

- La aplicación pueda consultar el catálogo.
- La cuenta de servicio no pueda modificar ni eliminar información.
- Los administradores puedan gestionar la base de datos.
- Exista un procedimiento de copia de seguridad.
- Se pueda recuperar la información después de una incidencia.

Este laboratorio usa datos ficticios y una estructura preparada para UDITflix-DEMO. No representa todavía el modelo de datos definitivo de cada equipo.

---

## 3. Arquitectura del laboratorio

Se mantiene el mismo entorno de los retos anteriores.

### 3.1. Máquina virtual: servidor MySQL

La máquina virtual Windows 11 contiene MySQL Server 8.4, la base `uditflix`, la tabla `contenidos`, los usuarios y roles y los archivos de copia de seguridad. Actúa como **servidor de bases de datos**.

### 3.2. Máquina física: cliente

En el equipo físico trabajarás con:

- **Git Bash**: clonar el repositorio y ejecutar los scripts SQL contra la VM.
- **DBeaver**: administración y consultas SQL.
- **IntelliJ IDEA**: ejecución de la API Java.
- **Postman**: comprobación de los endpoints.

### 3.3. Comunicación entre máquinas

La conexión se realiza por la red **Host-Only** configurada en los retos anteriores.

```
EQUIPO FÍSICO (Windows 11)
│
├── Git Bash / DBeaver ──┐
│                        │
├── API Spring Boot ─────┤
│                        │
│                  RED HOST-ONLY
│                        │
│                        ▼
│                MÁQUINA VIRTUAL
│                        │
│                  MySQL 8.4
│                        │
│                    uditflix
│                        │
│                   contenidos
│
└── Postman
```

> **Importante:** MySQL no se ejecuta en el equipo físico. El servidor sigue estando dentro de la máquina virtual. La API, Git Bash y DBeaver se conectan remotamente a él.

---

## 4. Requisitos previos

- Máquina virtual de Windows 11 de los retos anteriores.
- MySQL Server 8.4 instalado y funcionando en la VM.
- Cliente `mysql.exe` disponible en el equipo físico (MySQL Shell o MySQL Server/Client instalado), para usarlo desde Git Bash.
- DBeaver, IntelliJ IDEA, Git y Postman instalados.
- Red Host-Only configurada.
- Dirección IP de la máquina virtual.
- Acceso administrativo a MySQL.

> No cambies la configuración de red ni reinstales MySQL si el entorno de los retos anteriores ya funciona.

### 4.1. Comprobar MySQL en la máquina virtual

En PowerShell, dentro de la VM:

```powershell
Get-Service *MySQL*
```

El servicio debe estar en estado `Running`. Comprueba también el puerto:

```powershell
Get-NetTCPConnection -LocalPort 3306 -State Listen
```

### 4.2. Comprobar la dirección IP

En la VM:

```powershell
ipconfig
```

Identifica la IPv4 del adaptador **Host-Only**. No uses una IP inventada ni la de NAT.

### 4.3. Comprobar la conexión desde el equipo físico

En PowerShell del equipo físico:

```powershell
Test-NetConnection IP_DE_LA_VM -Port 3306
```

Resultado esperado: `TcpTestSucceeded : True`.

Si aparece `False`, revisa la red Host-Only, el servicio MySQL y el firewall de la VM. **No continúes sin conectividad.**

### 4.4. Averiguar la IP del equipo físico en la red Host-Only

La necesitarás para crear las cuentas. En PowerShell del equipo físico:

```powershell
ipconfig
```

Localiza el adaptador Host-Only (suele llamarse *VirtualBox Host-Only Network* o *VMware Network Adapter*) y anota su IPv4.

---

## 5. Clonar el repositorio UDITflix-DEMO

En **Git Bash**, en el equipo físico:

```bash
git clone https://github.com/joscanoav/UDITflix-DEMO.git
cd UDITflix-DEMO
ls
```

Identifica las carpetas:

```
backend/   chat/   database/   mobile/   docs/
```

En este laboratorio usaremos `backend/` (API REST Java), `database/` (scripts SQL) y `docs/`. No necesitas modificar el código de Java, Flutter ni el chat.

---

## 6. Identificar los scripts SQL

```
database/
│
├── 01-instalacion/
├── 02-modelo-y-datos/
│   ├── 01_recrear_base.sql
│   ├── 02_esquema.sql
│   ├── 03_datos_ficticios.sql
│   └── README.md
├── 03-usuarios-roles-privilegios/
│   ├── 01_usuarios.sql
│   └── README.md
├── 04-proteccion-basica/
│   └── README.md
└── 05-pruebas-y-evidencias/
    ├── 01_comprobacion.sql
    └── README.md
```

Lee los README correspondientes antes de ejecutar los scripts.

**Orden de ejecución:**

1. `02-modelo-y-datos/01_recrear_base.sql`
2. `02-modelo-y-datos/02_esquema.sql`
3. `02-modelo-y-datos/03_datos_ficticios.sql`
4. Script de usuarios y roles **adaptado** a la IP del cliente (apartado 11).
5. `05-pruebas-y-evidencias/01_comprobacion.sql`, siguiendo las indicaciones de cada apartado.

> **ATENCIÓN:** el primer script contiene `DROP DATABASE IF EXISTS uditflix`. Elimina la base existente con **todos sus datos**. Ejecútalo solo en el laboratorio y tras asegurarte de que no contiene información que debas conservar.

---

## 7. Levantar la base de datos desde Git Bash

Este apartado te permite crear toda la base de datos **desde Git Bash en el equipo físico**, ejecutando los scripts del repositorio contra MySQL en la VM.

### 7.1. Preparación única en la VM: cuenta administrativa remota

Los scripts originales usan `root` y `uditflix_admin@localhost`, que no sirven para conectarse desde otro equipo. Crea en la VM una cuenta de administración **solo para este laboratorio**, limitada a la IP del equipo físico.

Abre el cliente MySQL **en la VM** con `root`:

```powershell
& "C:\Program Files\MySQL\MySQL Server 8.4\bin\mysql.exe" -u root -p
```

Y ejecuta (sustituye la IP y la contraseña):

```sql
CREATE USER IF NOT EXISTS 'uditflix_dba'@'IP_DEL_EQUIPO_FISICO'
    IDENTIFIED BY 'CAMBIA_ESTA_CLAVE';

GRANT ALL PRIVILEGES ON *.* TO 'uditflix_dba'@'IP_DEL_EQUIPO_FISICO'
    WITH GRANT OPTION;

SHOW GRANTS FOR 'uditflix_dba'@'IP_DEL_EQUIPO_FISICO';
```

> `uditflix_dba` tiene privilegios globales porque necesita crear bases, usuarios y roles. Es **solo para el laboratorio** y está restringida a una IP. Nunca la uses en la configuración de la API. Bórrala al terminar: `DROP USER 'uditflix_dba'@'IP_DEL_EQUIPO_FISICO';`

### 7.2. Localizar `mysql.exe` en Git Bash

En Git Bash las rutas de Windows se escriben con `/c/...` y las barras normales:

```bash
export MYSQL_BIN="/c/Program Files/MySQL/MySQL Server 8.4/bin"
export PATH="$PATH:$MYSQL_BIN"

mysql --version
```

Si no aparece la versión, busca dónde está el cliente en tu equipo y ajusta `MYSQL_BIN`.

> **Si el prompt de contraseña se queda colgado** en Git Bash, antepón `winpty` a los comandos interactivos (`winpty mysql ...`). Con la variable `MYSQL_PWD` del apartado 7.3 no hace falta.

### 7.3. Definir variables de conexión

Sustituye los valores por los reales:

```bash
export VM_IP="IP_DE_LA_VM"
export DBA_USER="uditflix_dba"

# Pide la contraseña sin mostrarla en pantalla
read -s -p "Contraseña de $DBA_USER: " MYSQL_PWD; echo
export MYSQL_PWD
```

> `MYSQL_PWD` solo existe en esta ventana de Git Bash. No la escribas en ningún script ni la subas a GitHub. Al terminar, ejecuta `unset MYSQL_PWD`.

### 7.4. Probar la conexión

```bash
mysql -h "$VM_IP" -P 3306 -u "$DBA_USER" -e "SELECT VERSION(), CURRENT_USER();"
```

Debe mostrar la versión `8.4.x` y el usuario con tu IP como host.

### 7.5. Ejecutar los scripts (crear base, esquema y datos)

Desde la raíz del repositorio clonado:

```bash
cd database/02-modelo-y-datos

mysql -h "$VM_IP" -P 3306 -u "$DBA_USER" < 01_recrear_base.sql
mysql -h "$VM_IP" -P 3306 -u "$DBA_USER" < 02_esquema.sql
mysql -h "$VM_IP" -P 3306 -u "$DBA_USER" < 03_datos_ficticios.sql
```

Si algún script falla, **detente y lee el error**. No sigas con el siguiente.

### 7.6. Comprobar que la base está levantada

```bash
mysql -h "$VM_IP" -P 3306 -u "$DBA_USER" -e "SHOW DATABASES LIKE 'uditflix';"
mysql -h "$VM_IP" -P 3306 -u "$DBA_USER" -e "DESCRIBE uditflix.contenidos;"
mysql -h "$VM_IP" -P 3306 -u "$DBA_USER" -e "SELECT COUNT(*) AS total_contenidos FROM uditflix.contenidos;"
mysql -h "$VM_IP" -P 3306 -u "$DBA_USER" -t -e "SELECT tipo, COUNT(*) AS cantidad FROM uditflix.contenidos GROUP BY tipo ORDER BY tipo;"
```

Resultado esperado: 12 registros y `COMIC 3, IMAGEN 2, JUEGO 3, VIDEO 4`.

### 7.7. Crear el rol y la cuenta de la API desde Git Bash

Define la IP del equipo físico y la contraseña de la cuenta de servicio, y envía el SQL directamente a MySQL **sin guardarlo en ningún archivo** (así la contraseña no acaba en el repositorio):

```bash
export CLIENT_IP="IP_DEL_EQUIPO_FISICO"
read -s -p "Contraseña para uditflix_api: " API_PWD; echo

mysql -h "$VM_IP" -P 3306 -u "$DBA_USER" <<SQL
CREATE ROLE IF NOT EXISTS 'rol_uditflix_lectura';
GRANT SELECT ON uditflix.contenidos TO 'rol_uditflix_lectura';

CREATE USER IF NOT EXISTS 'uditflix_api'@'${CLIENT_IP}'
    IDENTIFIED BY '${API_PWD}';

GRANT 'rol_uditflix_lectura' TO 'uditflix_api'@'${CLIENT_IP}';
SET DEFAULT ROLE 'rol_uditflix_lectura' TO 'uditflix_api'@'${CLIENT_IP}';

SHOW GRANTS FOR 'rol_uditflix_lectura';
SHOW GRANTS FOR 'uditflix_api'@'${CLIENT_IP}';
SQL

unset API_PWD
```

Comprueba que el rol solo tiene `SELECT` sobre `uditflix.contenidos` y que la cuenta lo tiene asignado.

### 7.8. Resumen: todo el proceso en un bloque

Cuando ya entiendas cada paso, este bloque levanta la base completa:

```bash
export PATH="$PATH:/c/Program Files/MySQL/MySQL Server 8.4/bin"
export VM_IP="IP_DE_LA_VM"
export DBA_USER="uditflix_dba"
read -s -p "Contraseña de $DBA_USER: " MYSQL_PWD; echo; export MYSQL_PWD

cd UDITflix-DEMO/database/02-modelo-y-datos
for f in 01_recrear_base.sql 02_esquema.sql 03_datos_ficticios.sql; do
  echo ">> Ejecutando $f"
  mysql -h "$VM_IP" -P 3306 -u "$DBA_USER" < "$f" || { echo "ERROR en $f"; break; }
done

mysql -h "$VM_IP" -u "$DBA_USER" -e "SELECT COUNT(*) AS total FROM uditflix.contenidos;"
```

**Evidencias 01, 02 y 03:** capturas de Git Bash con la base creada, la estructura de la tabla y los 12 registros con su distribución por tipos.

---

## 8. Recrear la base de datos (qué hace el script)

El script `01_recrear_base.sql` elimina la base anterior y crea:

```sql
CREATE DATABASE uditflix
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
```

Si prefieres usar DBeaver en lugar de Git Bash, conecta con `uditflix_dba` y abre y ejecuta los scripts en el mismo orden.

---

## 9. El esquema

Se crea la tabla `uditflix.contenidos`:

| Campo | Tipo |
|---|---|
| `id_contenido` | VARCHAR(40) |
| `titulo` | VARCHAR(120) |
| `descripcion` | VARCHAR(500) |
| `tipo` | VARCHAR(10) |
| `genero` | VARCHAR(40) |
| `anio` | SMALLINT UNSIGNED |
| `caratula` | VARCHAR(120) |
| `fecha_alta` | TIMESTAMP |

La clave primaria es `id_contenido`. Una restricción `CHECK` limita `tipo` a `VIDEO`, `COMIC`, `IMAGEN` y `JUEGO`.

---

## 10. Los datos ficticios

Se insertan 12 registros inventados. Resultado esperado:

| Tipo | Cantidad |
|---|---|
| COMIC | 3 |
| IMAGEN | 2 |
| JUEGO | 3 |
| VIDEO | 4 |

---

## 11. Roles y usuarios con privilegios mínimos

La aplicación Java **no** debe conectarse con `root` ni con una cuenta administrativa. Usará exclusivamente una cuenta de servicio.

### 11.1. Por qué hay que adaptar el script original

El script `03-usuarios-roles-privilegios/01_usuarios.sql` del repositorio:

- Crea `uditflix_api@localhost`. Pero la API se ejecuta en el **equipo físico** y MySQL en la **VM**, así que `localhost` no sirve: la cuenta debe crearse con la IP real del equipo físico.
- Concede `SELECT` directamente al usuario. Para practicar roles (Sprint 2), se concede al **rol** `rol_uditflix_lectura` y se asigna el rol a la cuenta.

Trabajas sobre una copia de laboratorio. No modifiques los scripts originales del proyecto sin revisar antes la diferencia.

No uses `localhost` para esta conexión remota. Tampoco `%` sin una justificación y autorización expresa.

### 11.2. Pasos

Los comandos para hacerlo desde Git Bash están en el apartado **7.7**. Si prefieres DBeaver o el cliente de la VM, el SQL equivalente es:

```sql
CREATE ROLE IF NOT EXISTS 'rol_uditflix_lectura';
GRANT SELECT ON uditflix.contenidos TO 'rol_uditflix_lectura';

CREATE USER IF NOT EXISTS 'uditflix_api'@'IP_DEL_EQUIPO_FISICO'
    IDENTIFIED BY 'CAMBIA_ESTA_CLAVE';

GRANT 'rol_uditflix_lectura' TO 'uditflix_api'@'IP_DEL_EQUIPO_FISICO';
SET DEFAULT ROLE 'rol_uditflix_lectura' TO 'uditflix_api'@'IP_DEL_EQUIPO_FISICO';

SHOW GRANTS FOR 'uditflix_api'@'IP_DEL_EQUIPO_FISICO';
```

Si el usuario ya existe, usa `ALTER USER` para cambiar la contraseña. **No concedas privilegios adicionales para solucionar errores de conexión** sin identificar primero su causa.

### 11.3. Sobre el usuario administrativo

`uditflix_admin@localhost` del script original solo sirve para conexiones locales dentro de la VM. Para administración remota usa una cuenta autorizada para el host correspondiente (en este laboratorio, `uditflix_dba`). **Nunca uses `root` como usuario de conexión de la API.**

**Evidencia 04:** captura del rol y sus privilegios.
**Evidencia 05:** captura del usuario de servicio y de la asignación del rol.

---

## 12. Comprobar los privilegios (Git Bash o DBeaver)

Usa una conexión **nueva** con `uditflix_api`, no la administrativa.

### 12.1. Desde Git Bash

```bash
unset MYSQL_PWD
read -s -p "Contraseña de uditflix_api: " MYSQL_PWD; echo; export MYSQL_PWD

mysql -h "$VM_IP" -P 3306 -u uditflix_api uditflix -e "SELECT CURRENT_USER(), CURRENT_ROLE();"
mysql -h "$VM_IP" -P 3306 -u uditflix_api uditflix -e "SHOW GRANTS;"
```

`CURRENT_ROLE()` debe mostrar `rol_uditflix_lectura`.

### 12.2. Operación permitida

```bash
mysql -h "$VM_IP" -u uditflix_api -t uditflix -e "SELECT * FROM contenidos;"
```

Debe funcionar y devolver 12 filas.

### 12.3. Operaciones prohibidas

Ejecuta **cada sentencia por separado**. Todas deben dar error de permiso denegado (error 1142):

```bash
mysql -h "$VM_IP" -u uditflix_api uditflix -e "INSERT INTO contenidos (id_contenido, titulo, descripcion, tipo, genero, anio, caratula) VALUES ('tst-0001','Prueba','Registro de prueba','VIDEO','Prueba',2026,'tst-0001.jpg');"

mysql -h "$VM_IP" -u uditflix_api uditflix -e "UPDATE contenidos SET titulo = 'Modificado' WHERE id_contenido = 'no-existe';"

mysql -h "$VM_IP" -u uditflix_api uditflix -e "DELETE FROM contenidos WHERE id_contenido = 'no-existe';"
```

No concedas `INSERT`, `UPDATE` ni `DELETE` a la cuenta de la API para que funcionen.

Para las pruebas completas (B0 a B9), usa `05-pruebas-y-evidencias/01_comprobacion.sql` **sentencia a sentencia en DBeaver** (Ctrl + Enter), nunca con "ejecutar script", porque las sentencias prohibidas dan error a propósito.

**Evidencia 06:** SELECT permitido.
**Evidencia 07:** INSERT, UPDATE y DELETE denegados.

---

## 13. Configurar y ejecutar la API

La API es Spring Boot. No modifiques controladores ni lógica de negocio. Tu tarea es configurar la conexión con tu servidor MySQL.

### 13.1. Revisar la configuración

En `backend/` localiza `.env.example` y la documentación del backend, e identifica los parámetros de conexión JDBC:

- Dirección del servidor, puerto, nombre de la base de datos, usuario y contraseña.

Usa los **nombres de variables que realmente utilice el proyecto**. La conexión debe apuntar a:

```
IP_DE_LA_VM:3306   ·   base: uditflix   ·   usuario: uditflix_api
```

No introduzcas contraseñas reales en GitHub. No modifiques la configuración de otro compañero.

### 13.2. Arrancar la API

Abre `backend/` en IntelliJ IDEA, espera la descarga de dependencias y ejecuta la aplicación según el README del backend. Comprueba que arranca sin errores de conexión.

Si aparece *acceso denegado*, revisa: usuario, contraseña, host autorizado en MySQL, IP del equipo físico, rol predeterminado, privilegios, firewall y conectividad. **No lo resuelvas con permisos globales.**

### 13.3. Probar los endpoints

Con Postman (o `curl` desde Git Bash), usa las rutas documentadas en el backend:

- Consulta del catálogo.
- Consulta del detalle.
- Búsqueda de contenidos.

Deben corresponder a los 12 registros de tu base y la API debe funcionar con `uditflix_api`.

**Evidencia 08:** captura de la API ejecutándose.
**Evidencia 09:** captura de las peticiones GET y sus respuestas.

---

## 14. Copias de seguridad de MySQL

Corresponde al entregable del Sprint 2: *Copias automáticas y prueba de restauración · ASGBD, SAD #39*.

No basta con tener un archivo SQL: hay que **demostrar que se puede recuperar la información**. Haremos una copia lógica con `mysqldump`.

### 14.1. Localizar las herramientas (PowerShell en la VM)

```powershell
$mysqlBin = "C:\Program Files\MySQL\MySQL Server 8.4\bin"
Test-Path "$mysqlBin\mysqldump.exe"
```

Debe devolver `True`. Si tu instalación está en otra ruta, usa la real.

### 14.2. Preparar la carpeta de copias

```powershell
New-Item -ItemType Directory -Force -Path "C:\Backups\UDITflix"
```

### 14.3. Generar la copia

```powershell
$fecha  = Get-Date -Format "yyyyMMdd_HHmmss"
$backup = "C:\Backups\UDITflix\uditflix_$fecha.sql"

& "$mysqlBin\mysqldump.exe" `
  -u root -p `
  --single-transaction `
  --routines `
  --triggers `
  --events `
  --no-create-db `
  uditflix `
  --result-file="$backup"
```

- `--single-transaction`: copia consistente de tablas InnoDB sin bloquearlas durante toda la operación.
- `--no-create-db`: evita incluir la creación de la base original, para poder restaurar en otra base independiente.

### 14.4. Comprobar que la copia existe

```powershell
Get-ChildItem "C:\Backups\UDITflix"
Get-Item $backup | Select-Object Name, Length, LastWriteTime
Get-Content $backup -TotalCount 20
```

Comprueba que existe, que es `.sql`, que pesa más de cero bytes y que contiene instrucciones SQL de estructura y datos.

> Una copia lógica de la base **no** incluye las cuentas y privilegios del servidor. Los usuarios y roles deben documentarse y poder reproducirse con sus scripts.

**Evidencia 10:** captura del archivo generado y su tamaño.

---

## 15. Simular una incidencia y restaurar la copia

No eliminaremos la base original. Restauraremos en una segunda base llamada `uditflix_restaurada`, para compararlas sin riesgo.

### 15.1. Crear la base de restauración

Desde Git Bash (con `MYSQL_PWD` de `uditflix_dba` definido, ver 7.3):

```bash
mysql -h "$VM_IP" -u "$DBA_USER" -e "CREATE DATABASE uditflix_restaurada CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci; SHOW DATABASES LIKE 'uditflix_restaurada';"
```

### 15.2. Restaurar la copia (PowerShell en la VM)

```powershell
$restoreFile = "C:\Backups\UDITflix\NOMBRE_REAL_DE_TU_COPIA.sql"
$source = $restoreFile.Replace('\','/')

& "$mysqlBin\mysql.exe" `
  -u root -p `
  --database=uditflix_restaurada `
  --execute="source $source"
```

Comprueba que no aparecen errores durante la importación.

### 15.3. Verificar la restauración

```bash
mysql -h "$VM_IP" -u "$DBA_USER" -e "SHOW TABLES FROM uditflix_restaurada;"

mysql -h "$VM_IP" -u "$DBA_USER" -t -e "
SELECT COUNT(*) AS total_original   FROM uditflix.contenidos;
SELECT COUNT(*) AS total_restaurado FROM uditflix_restaurada.contenidos;"

mysql -h "$VM_IP" -u "$DBA_USER" -t -e "
SELECT tipo, COUNT(*) AS cantidad
FROM uditflix_restaurada.contenidos
GROUP BY tipo ORDER BY tipo;"

mysql -h "$VM_IP" -u "$DBA_USER" -t -e "
SELECT id_contenido FROM uditflix_restaurada.contenidos ORDER BY id_contenido;"
```

Ambos totales deben ser **12**, y la distribución debe ser COMIC 3, IMAGEN 2, JUEGO 3, VIDEO 4.

**Evidencia 11:** captura de la base restaurada.
**Evidencia 12:** captura de la comparación entre originales y restaurados.

### 15.4. Comprobar la seguridad después de restaurar

Restaurar una base **no** restaura usuarios ni privilegios del servidor. Comprueba que la cuenta de servicio sigue existiendo y que el rol está asignado:

```bash
mysql -h "$VM_IP" -u "$DBA_USER" -e "SHOW GRANTS FOR 'uditflix_api'@'${CLIENT_IP}';"
```

El host debe coincidir con el usado al crear la cuenta. Si se quisiera usar la base restaurada desde una aplicación, habría que conceder y comprobar los privilegios necesarios sobre ella. No concedas permisos adicionales de forma global.

---

## 16. Registro de la copia y restauración

Documenta la operación en `docs/retos/reto05-copias-seguridad.md` e incluye:

- Fecha y hora.
- Nombre, ubicación y tamaño del archivo generado.
- Comando utilizado.
- Base original y base de restauración.
- Número de registros originales y restaurados.
- Resultado de la comprobación.
- Incidencias encontradas y soluciones aplicadas.

No incluyas contraseñas. No subas copias de seguridad con información sensible al repositorio público.

---

## 17. Trasladar el laboratorio al proyecto del equipo

UDITflix-DEMO sirve para aprender el procedimiento. Ahora debes aplicarlo al proyecto de tu equipo. **No copies automáticamente** la estructura de `uditflix` a la base definitiva.

Identifica:

- Qué base de datos utiliza vuestro proyecto y qué tablas necesita.
- Qué usuarios deben existir y qué operaciones necesita cada uno.
- Qué privilegios son imprescindibles.
- Qué datos de prueba deben cargarse.
- Cómo se hará la copia de seguridad y cómo se comprobará la restauración.

La configuración definitiva debe adaptarse al modelo de datos acordado con el subequipo DAM.

**Entregable #38 · Roles y privilegios mínimos; carga de los datos de DAM.**
Terminado cuando cada usuario acceda únicamente a lo autorizado y los datos de prueba de DAM estén cargados. Evidencia: scripts de usuarios y permisos.

**Entregable #39 · Copias automáticas y prueba de restauración.**
Terminado cuando la base de datos pueda restaurarse desde una copia. Evidencia: copia, prueba de restauración y registro. La automatización se coordina con el subequipo SAD.

---

## 18. Organización de los archivos del equipo

```
database/
├── reto05/
│   ├── 01_recrear_base.sql
│   ├── 02_esquema.sql
│   ├── 03_datos.sql
│   ├── 04_roles_usuarios.sql
│   ├── 05_comprobaciones.sql
│   └── README.md
└── backups/
    └── README.md

docs/retos/
├── reto05-asgbd.md
└── reto05-copias-seguridad.md

capturas/reto05/
├── 01_base_datos.png
├── 02_esquema.png
├── 03_datos.png
├── 04_rol.png
├── 05_usuario.png
├── 06_select.png
├── 07_escritura_denegada.png
├── 08_api.png
├── 09_get.png
├── 10_backup.png
├── 11_restauracion.png
└── 12_comparacion.png
```

No es obligatorio mantener estos nombres: respeta la estructura acordada por tu equipo.

> **Importante:** no subas contraseñas, archivos `.env` reales ni copias de seguridad con datos sensibles.

---

## 19. Entrega en GitHub

1. Comprueba la issue correspondiente.
2. Crea una rama de trabajo (la de tu equipo).
3. Añade los scripts SQL, la documentación y las capturas.
4. Haz commits claros.
5. Abre una Pull Request hacia `main` y solicita revisión a un compañero.
6. Corrige las observaciones.
7. Incluye `Closes #N` en la descripción de la PR cuando corresponda.

No marques la issue como terminada hasta que el trabajo esté revisado, integrado y documentado.

---

## 20. Checklist final

**Bloque A · Base de datos y seguridad**

- [ ] Repositorio UDITflix-DEMO clonado.
- [ ] MySQL 8.4 funcionando en la VM.
- [ ] Conectividad Host-Only comprobada.
- [ ] Cuenta administrativa remota de laboratorio creada.
- [ ] Base `uditflix` creada desde Git Bash.
- [ ] Tabla `contenidos` creada.
- [ ] 12 registros ficticios cargados.
- [ ] Rol de lectura creado.
- [ ] Usuario de servicio creado con la IP del equipo físico.
- [ ] Rol asignado como predeterminado.
- [ ] `CURRENT_USER()` y `CURRENT_ROLE()` comprobados.
- [ ] SELECT permitido.
- [ ] INSERT, UPDATE y DELETE denegados.
- [ ] API conectada a MySQL.
- [ ] Endpoints GET comprobados.

**Bloque B · Copias de seguridad**

- [ ] Carpeta de copias preparada.
- [ ] Copia lógica generada con `mysqldump`.
- [ ] Archivo de copia comprobado.
- [ ] Base de restauración creada.
- [ ] Copia restaurada correctamente.
- [ ] Registros originales y restaurados comparados.
- [ ] Procedimiento documentado y evidencias guardadas.

**Bloque C · Proyecto del equipo**

- [ ] Procedimiento adaptado al modelo de datos del equipo.
- [ ] Roles y usuarios documentados.
- [ ] Privilegios mínimos comprobados.
- [ ] Datos de prueba de DAM cargados.
- [ ] Copia y restauración documentadas.
- [ ] Coordinación con SAD realizada.
- [ ] Pull Request abierta y revisada.

**Limpieza final**

- [ ] `unset MYSQL_PWD` ejecutado en Git Bash.
- [ ] Cuenta `uditflix_dba` eliminada si ya no se necesita.

---

## 21. Criterios de evaluación

| Criterio | Evidencia |
|---|---|
| Preparación del entorno | Conexión física-VM |
| Modelo de datos | Base, tabla y registros |
| Seguridad | Roles y privilegios |
| Usuario de servicio | Acceso restringido |
| Integración | API conectada y GET funcional |
| Copia de seguridad | Archivo SQL generado |
| Restauración | Recuperación comprobada |
| Documentación | README y registro técnico |
| GitHub | Commits y Pull Request |

---

## 22. Conclusión

Administrar una base de datos no consiste solo en crear tablas y ejecutar consultas. Un administrador debe garantizar que:

- Los datos estén correctamente organizados.
- Las aplicaciones tengan acceso únicamente a lo necesario.
- Los usuarios dispongan de los privilegios adecuados.
- Las copias de seguridad se realicen correctamente.
- La información pueda recuperarse ante una incidencia.

El objetivo final del Sprint 2 es trasladar estos procedimientos a la base de datos de vuestro propio proyecto, coordinando el trabajo con DAM y SAD.


***NOTA*** : 
export MYSQL_HOST="localhost"
export MYSQL_PORT="3306"
export MYSQL_DATABASE="uditflix"
export DB_USER="uditflix_api"
read -s -p "Contraseña de uditflix_api: " DB_PASSWORD; echo
export DB_PASSWORD

./mvnw spring-boot:run
