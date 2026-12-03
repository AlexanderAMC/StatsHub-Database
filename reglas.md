# StatsHub Database

Repositorio oficial de la capa de datos de StatsHub Deportivo.

---

# Tecnologías

- PostgreSQL 17
- Migraciones con node-pg-migrate (Node.js)
- Modelo estrella (esquema `analytics`, carga manual desde `warehouse/`)

---

# Requisitos

- PostgreSQL 17
- Node.js 20.11 o superior
- Git
- pgAdmin 4 o DBeaver (opcional)

---

# Instalación

Clonar repositorio:

```bash
git clone https://github.com/AlexanderAMC/StatsHub-Database.git
```

Entrar:

```bash
cd StatsHub-Database
```

---

# Estructura

```txt
migrations/   esquema completo, en orden (única fuente de verdad)
seeds/        datos iniciales
scripts/      migrate.js y seed.js
test/         tests de migraciones y seeds
warehouse/    carga del modelo estrella (analytics)
docs/         arquitectura, diagramas y diccionario de datos
```

---

# Creación Base de Datos

```bash
createdb -U postgres statshub_deportivo
cp .env.example .env
npm install
npm run migrate:up
npm run seed
```

Detalle completo en el [README](README.md).

---

# Validación

```bash
npm test        # con TEST_DATABASE_URL apuntando a una base desechable
```

Consulta rápida (las tablas viven en esquemas, no en `public`):

```sql
SELECT nombre FROM seguridad.roles;
SELECT COUNT(*) FROM deportivo.torneos;
SELECT COUNT(*) FROM deportivo.equipos;
SELECT COUNT(*) FROM deportivo.partidos;
```

---

# Estructura de ramas

```txt
main
develop

feature/AlexanderMendez
feature/DanielBalcarce
feature/JuanVillagran
feature/DanielPincheira
```

---

# Flujo de Trabajo

Actualizar develop:

```bash
git checkout develop

git pull origin develop
```

Cambiar a rama personal:

```bash
git checkout feature/TuNombre
```

Actualizar rama:

```bash
git merge develop
```

Subir cambios:

```bash
git add .

git commit -m "feat: descripción"

git push
```

---

# Pull Request

Todos los Pull Request deben apuntar a:

```txt
develop
```

Debe incluir:

- Scripts afectados
- Tablas modificadas
- Evidencia SQL
- Impacto esperado

Checklist:

- [ ] Script ejecuta sin errores
- [ ] Relaciones verificadas
- [ ] Índices revisados
- [ ] Documentación actualizada

---

# Convención de migraciones

```bash
npm run migrate:create -- nombre-descriptivo
# crea migrations/<timestamp>_nombre-descriptivo.sql con secciones -- Up Migration y -- Down Migration
```

Nunca se edita una migración ya aplicada: cada cambio de esquema es una migración nueva.

---

# Convención de Commits

```txt
feat:
fix:
docs:
refactor:
```

Ejemplo:

```txt
feat: tabla jugadores
```

---

# Prohibido

❌ Modificar main

❌ Modificar develop

❌ Eliminar tablas sin consenso

❌ Reescribir scripts históricos

❌ Eliminar diagramas

---

# Objetivo

Gestionar la estructura de datos, migraciones, scripts SQL y modelo analítico de StatsHub Deportivo.