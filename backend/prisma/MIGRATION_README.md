# Guía de Migración Completa - Sistema de Reclutamiento

## Archivo de Migración

El archivo `complete_migration.sql` contiene toda la migración completa del sistema de base de datos, incluyendo:

- ✅ Todas las tablas del ERD
- ✅ Todas las tablas existentes (Candidate, Education, WorkExperience, Resume)
- ✅ Todos los índices (incluyendo optimizaciones de performance)
- ✅ Todas las restricciones y claves foráneas
- ✅ Índices parciales para consultas comunes
- ✅ Comentarios de documentación

## Cómo Ejecutar la Migración

### Opción 1: Usando psql (Recomendado)

```bash
# Conectar a la base de datos y ejecutar el script
psql -d your_database_name -U your_username -f backend/prisma/complete_migration.sql

# O con contraseña en línea de comandos
PGPASSWORD=your_password psql -d your_database_name -U your_username -h localhost -f backend/prisma/complete_migration.sql
```

### Opción 2: Desde Docker

Si estás usando Docker Compose:

```bash
# Ejecutar el script dentro del contenedor de PostgreSQL
docker-compose exec postgres psql -U postgres -d your_database -f /path/to/complete_migration.sql

# O copiar el archivo y ejecutarlo
docker cp backend/prisma/complete_migration.sql container_name:/tmp/
docker-compose exec postgres psql -U postgres -d your_database -f /tmp/complete_migration.sql
```

### Opción 3: Usando Prisma Migrate (Alternativa)

Si prefieres usar Prisma Migrate en lugar del script SQL directo:

```bash
cd backend
npx prisma migrate dev
npx prisma generate
```

## Estructura de la Base de Datos

### Tablas Principales

1. **Candidate** - Candidatos que aplican a posiciones
2. **Education** - Historial educativo de candidatos
3. **WorkExperience** - Experiencia laboral de candidatos
4. **Resume** - Archivos de CV subidos por candidatos
5. **Company** - Empresas que ofrecen posiciones
6. **Employee** - Empleados de empresas que conducen entrevistas
7. **Position** - Posiciones de trabajo ofrecidas
8. **InterviewFlow** - Flujos de entrevista definidos
9. **InterviewStep** - Pasos dentro de un flujo de entrevista
10. **InterviewType** - Tipos de entrevistas (técnica, HR, etc.)
11. **Application** - Aplicaciones enviadas por candidatos
12. **Interview** - Registros de entrevistas

### Índices de Performance

El script incluye índices optimizados para:

- **Consultas de dashboard**: Agregaciones por empresa, posición, estado
- **Búsquedas complejas**: Filtros múltiples en posiciones y aplicaciones
- **Pipeline de reclutamiento**: Consultas de estado ordenadas por fecha
- **Historial de candidatos**: Ordenamiento por fecha de actualización
- **Reportes de entrevistas**: Agregaciones por empleado y periodo
- **Búsquedas de candidatos**: Por experiencia y educación

### Índices Parciales

El script incluye índices parciales que solo indexan filas relevantes:

- `idx_application_active` - Solo aplicaciones activas (pending, reviewing, shortlisted)
- `idx_position_published_visible` - Solo posiciones publicadas y visibles
- `idx_employee_active` - Solo empleados activos

## Verificación Post-Migración

Después de ejecutar la migración, verifica que todo se creó correctamente:

```sql
-- Verificar que todas las tablas existen
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;

-- Verificar índices creados
SELECT indexname, tablename 
FROM pg_indexes 
WHERE schemaname = 'public' 
ORDER BY tablename, indexname;

-- Verificar foreign keys
SELECT
    tc.table_name, 
    kcu.column_name, 
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name 
FROM information_schema.table_constraints AS tc 
JOIN information_schema.key_column_usage AS kcu
  ON tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage AS ccu
  ON ccu.constraint_name = tc.constraint_name
WHERE tc.constraint_type = 'FOREIGN KEY'
ORDER BY tc.table_name;
```

## Búsqueda Full-Text (Opcional)

Si necesitas búsqueda full-text, descomenta las líneas al final del script SQL:

```sql
-- Primero habilita la extensión
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- Luego descomenta los índices GIN en el script
```

## Notas Importantes

1. **El script usa `CREATE TABLE IF NOT EXISTS`**: Esto significa que no eliminará tablas existentes si ya existen.

2. **Nombres de tablas**: Algunas tablas usan comillas dobles para preservar mayúsculas (ej: "Candidate", "Education") para compatibilidad con Prisma.

3. **Timestamps**: Las tablas usan `TIMESTAMP(3)` para compatibilidad con Prisma, excepto `application_date` e `interview_date` que usan `DATE`.

4. **Índices**: Todos los índices usan `CREATE INDEX IF NOT EXISTS` para evitar errores si se ejecuta múltiples veces.

## Solución de Problemas

### Error: "relation already exists"
- Esto es normal si las tablas ya existen. El script está diseñado para ser idempotente.

### Error: "permission denied"
- Asegúrate de tener permisos de creación de tablas e índices en la base de datos.

### Error: "foreign key constraint"
- Verifica que las tablas se creen en el orden correcto (el script ya lo hace).

## Próximos Pasos

Después de ejecutar la migración:

1. Genera el cliente de Prisma:
   ```bash
   cd backend
   npx prisma generate
   ```

2. Verifica la conexión:
   ```bash
   npx prisma db pull  # Verifica que puede leer el schema
   ```

3. Inicia la aplicación y prueba las funcionalidades.

