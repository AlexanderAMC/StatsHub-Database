# Versiones de StatsHub Deportivo

Versiones con las que se desarrolla y prueba el sistema. Las versiones exactas de cada librería
están fijadas en el `package-lock.json` de cada repositorio.

| Componente | Versión | Dónde se define |
|---|---|---|
| Node.js | 22.19.0 | `.nvmrc` del backend; el CI de los tres repositorios usa Node 22 |
| PostgreSQL | 17 | Imagen `postgres:17` del CI; Railway / RDS en producción |
| Python (servicio de ML) | 3.12 | `StatsHub-Backend/ml-service/` y CI del backend |
| Express | 5 | `StatsHub-Backend/package.json` |
| React | 19 | `StatsHub-Frontend/package.json` |
| node-pg-migrate | 9 | `StatsHub-Database/package.json` |
