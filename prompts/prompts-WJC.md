# Prompts WJC - Conversión de ERD a PostgreSQL y Prisma

## Prompt Original

Actúa como un experto en arquitectura de software y diseño de base de datos relacional. A partir del siguiente ERD en formato Mermaid, realiza los siguientes pasos:

1. Convierte el ERD a un script SQL compatible con PostgreSQL, asegurando:
   - Creación de todas las entidades con claves primarias, foráneas y tipos adecuados.
   - Aplicación de buenas prácticas como:
     - Normalización de datos.
     - Definición de índices en claves foráneas y campos usados para búsqueda o filtrado.
     - Uso de `NOT NULL` donde aplique.
     - Restricciones (`CHECK`, `UNIQUE`) si son razonables según los campos.

2. Analiza la base de datos actual definida en el esquema Prisma (extrae desde el código si es posible) y detecta si algunas de estas tablas ya existen parcial o totalmente.

3. Expande la base de datos utilizando migraciones de Prisma:
   - Genera el modelo `schema.prisma` actualizado.
   - Crea las migraciones necesarias para introducir las nuevas entidades y relaciones sin romper la estructura existente.
   - Aplica nombres explícitos a relaciones y claves foráneas cuando sea conveniente.

## ERD en Formato Mermaid

```mermaid
erDiagram
     COMPANY {
         int id PK
         string name
     }
     EMPLOYEE {
         int id PK
         int company_id FK
         string name
         string email
         string role
         boolean is_active
     }
     POSITION {
         int id PK
         int company_id FK
         int interview_flow_id FK
         string title
         text description
         string status
         boolean is_visible
         string location
         text job_description
         text requirements
         text responsibilities
         numeric salary_min
         numeric salary_max
         string employment_type
         text benefits
         text company_description
         date application_deadline
         string contact_info
     }
     INTERVIEW_FLOW {
         int id PK
         string description
     }
     INTERVIEW_STEP {
         int id PK
         int interview_flow_id FK
         int interview_type_id FK
         string name
         int order_index
     }
     INTERVIEW_TYPE {
         int id PK
         string name
         text description
     }
     CANDIDATE {
         int id PK
         string firstName
         string lastName
         string email
         string phone
         string address
     }
     APPLICATION {
         int id PK
         int position_id FK
         int candidate_id FK
         date application_date
         string status
         text notes
     }
     INTERVIEW {
         int id PK
         int application_id FK
         int interview_step_id FK
         int employee_id FK
         date interview_date
         string result
         int score
         text notes
     }
     COMPANY ||--o{ EMPLOYEE : employs
     COMPANY ||--o{ POSITION : offers
     POSITION ||--|| INTERVIEW_FLOW : assigns
     INTERVIEW_FLOW ||--o{ INTERVIEW_STEP : contains
     INTERVIEW_STEP ||--|| INTERVIEW_TYPE : uses
     POSITION ||--o{ APPLICATION : receives
     CANDIDATE ||--o{ APPLICATION : submits
     APPLICATION ||--o{ INTERVIEW : has
     INTERVIEW ||--|| INTERVIEW_STEP : consists_of
     EMPLOYEE ||--o{ INTERVIEW : conducts
```

## Análisis del Estado Actual

### Modelos Existentes en Prisma

Al analizar el código base, se encontraron los siguientes modelos en `backend/prisma/schema.prisma`:

1. **Candidate** - Parcialmente coincide con el ERD
   - Campos existentes: `id`, `firstName`, `lastName`, `email`, `phone`, `address`
   - Relaciones existentes: `educations`, `workExperiences`, `resumes`
   - **Decisión**: Se preserva el modelo existente y se agrega la relación `applications`

2. **Education** - No está en el ERD
   - Campos: `id`, `institution`, `title`, `startDate`, `endDate`, `candidateId`
   - **Decisión**: Se preserva para no romper funcionalidad existente

3. **WorkExperience** - No está en el ERD
   - Campos: `id`, `company`, `position`, `description`, `startDate`, `endDate`, `candidateId`
   - **Decisión**: Se preserva para no romper funcionalidad existente

4. **Resume** - No está en el ERD
   - Campos: `id`, `filePath`, `fileType`, `uploadDate`, `candidateId`
   - **Decisión**: Se preserva para no romper funcionalidad existente

### Modelos Nuevos Requeridos del ERD

Los siguientes modelos no existían y fueron creados:

1. **Company** - Empresas que ofrecen posiciones
2. **Employee** - Empleados de empresas que conducen entrevistas
3. **Position** - Posiciones de trabajo ofrecidas por empresas
4. **InterviewFlow** - Flujos de entrevista definidos
5. **InterviewStep** - Pasos dentro de un flujo de entrevista
6. **InterviewType** - Tipos de entrevistas (técnica, HR, etc.)
7. **Application** - Aplicaciones enviadas por candidatos para posiciones
8. **Interview** - Registros de entrevistas para aplicaciones

## Decisiones de Diseño

### 1. Tipos de Datos

- **`numeric` → `Decimal`**: Los campos `salary_min` y `salary_max` se mapearon a `Decimal(10, 2)` en Prisma para precisión monetaria.
- **`date` → `DateTime`**: Los campos de fecha se mapearon a `DateTime` en Prisma, con `@db.Date` para campos que solo requieren fecha sin hora.
- **`text` → `String @db.Text`**: Los campos de texto largo se mapearon a `String` con `@db.Text` en Prisma.
- **`boolean` → `Boolean`**: Los campos booleanos se mapearon directamente.

### 2. Índices Creados

Se crearon índices en:

- **Claves foráneas**: Todas las claves foráneas tienen índices para optimizar las consultas JOIN.
- **Campos de búsqueda**:
  - `company.name`
  - `employee.email`, `employee.is_active`, `employee.role`
  - `interview_type.name`
  - `position.status`, `position.is_visible`, `position.application_deadline`, `position.location`
  - `interview_step.order_index` (índice compuesto con `interview_flow_id`)
  - `application.status`, `application.application_date`
  - `interview.interview_date`, `interview.result`

### 3. Restricciones Aplicadas

- **UNIQUE**:
  - `candidate.email` (ya existía)
  - `employee.email`
  - `application(position_id, candidate_id)` - Evita aplicaciones duplicadas

- **CHECK**:
  - `position`: Validación de rango de salario (`salary_min <= salary_max`)
  - `position.status`: Valores permitidos ('draft', 'published', 'closed', 'archived')
  - `application.status`: Valores permitidos ('pending', 'reviewing', 'shortlisted', 'rejected', 'withdrawn', 'hired')
  - `interview.result`: Valores permitidos ('pending', 'passed', 'failed', 'cancelled', 'rescheduled')
  - `interview.score`: Rango 0-100
  - `interview_step.order_index`: Valor >= 0

### 4. Relaciones y OnDelete

- **CASCADE**: Se aplica cuando la eliminación del padre debe eliminar los hijos:
  - `Company → Employee`, `Company → Position`
  - `InterviewFlow → InterviewStep`
  - `Position → Application`
  - `Candidate → Application`
  - `Application → Interview`

- **SET NULL**: Se aplica cuando la relación es opcional:
  - `Position.interview_flow_id` (si se elimina el flujo, la posición puede quedar sin flujo)

- **RESTRICT**: Se aplica cuando no se debe permitir la eliminación si hay referencias:
  - `InterviewType → InterviewStep`
  - `InterviewStep → Interview`
  - `Employee → Interview`

### 5. Campos Adicionales

Se agregaron campos de auditoría estándar a todas las tablas nuevas:
- `created_at`: Timestamp de creación
- `updated_at`: Timestamp de última actualización (auto-actualizado)

### 6. Naming Conventions

- **Tablas**: Nombres en minúsculas con guiones bajos (snake_case) para coincidir con convenciones SQL estándar.
- **Modelos Prisma**: Nombres en PascalCase para coincidir con convenciones TypeScript.
- **Mapeo**: Se usa `@map()` para mapear nombres de modelos Prisma a nombres de tablas SQL.

## Archivos Generados

### 1. `backend/prisma/erd_schema.sql`

Script SQL completo con:
- Creación de todas las tablas
- Definición de claves primarias y foráneas
- Índices en claves foráneas y campos de búsqueda
- Restricciones CHECK y UNIQUE
- Comentarios de documentación

### 2. `backend/prisma/schema.prisma` (Actualizado)

Schema de Prisma actualizado con:
- Modelos existentes preservados (Candidate, Education, WorkExperience, Resume)
- Nuevos modelos agregados (Company, Employee, Position, InterviewFlow, InterviewStep, InterviewType, Application, Interview)
- Relación `applications` agregada a `Candidate`
- Índices definidos con `@@index`
- Mapeo de nombres con `@map()`

### 3. `backend/prisma/migrations/20251201014344_add_recruitment_models/migration.sql`

Migración de Prisma generada automáticamente que incluye:
- Creación de todas las nuevas tablas
- Creación de índices
- Creación de claves foráneas
- Restricciones UNIQUE

## Estructura Final del Schema

### Modelos Principales

```
Company (1) ──< (N) Employee
Company (1) ──< (N) Position

InterviewFlow (1) ──< (N) Position
InterviewFlow (1) ──< (N) InterviewStep

InterviewType (1) ──< (N) InterviewStep

Position (1) ──< (N) Application
Candidate (1) ──< (N) Application

Application (1) ──< (N) Interview
InterviewStep (1) ──< (N) Interview
Employee (1) ──< (N) Interview
```

### Modelos Preservados (No en ERD)

```
Candidate (1) ──< (N) Education
Candidate (1) ──< (N) WorkExperience
Candidate (1) ──< (N) Resume
```

## Comandos para Aplicar la Migración

```bash
# Desde el directorio backend
cd backend

# Aplicar la migración
npx prisma migrate dev

# Generar el cliente de Prisma
npx prisma generate
```

## Notas Adicionales

- El script SQL (`erd_schema.sql`) puede ejecutarse directamente en PostgreSQL si se desea crear las tablas sin usar Prisma Migrate.
- La migración de Prisma está en modo `--create-only`, por lo que debe aplicarse manualmente con `prisma migrate dev`.
- Los modelos existentes (Education, WorkExperience, Resume) se mantienen intactos para preservar la funcionalidad existente.
- El modelo `Candidate` se extendió con la relación `applications` sin modificar sus campos existentes.

