# Comandos cURL para Probar el Nuevo Schema

## Configuración Base

```bash
# URL base de la API
BASE_URL="http://localhost:3010"

# Headers comunes
HEADERS="-H 'Content-Type: application/json'"
```

---

## 1. Endpoints Existentes

### 1.1 Health Check
```bash
curl -X GET http://localhost:3010/
```

### 1.2 Crear Candidato (con Educación y Experiencia)
```bash
curl -X POST http://localhost:3010/candidates \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Juan",
    "lastName": "Pérez",
    "email": "juan.perez@example.com",
    "phone": "+34 600 123 456",
    "address": "Calle Mayor 123, Madrid",
    "educations": [
      {
        "institution": "Universidad Complutense de Madrid",
        "title": "Ingeniería en Informática",
        "startDate": "2018-09-01T00:00:00.000Z",
        "endDate": "2022-06-30T00:00:00.000Z"
      }
    ],
    "workExperiences": [
      {
        "company": "Tech Solutions S.L.",
        "position": "Desarrollador Full Stack",
        "description": "Desarrollo de aplicaciones web con React y Node.js",
        "startDate": "2022-07-01T00:00:00.000Z",
        "endDate": null
      }
    ],
    "cv": {
      "filePath": "/uploads/cv/juan-perez-cv.pdf",
      "fileType": "application/pdf"
    }
  }'
```

### 1.3 Subir Archivo (CV)
```bash
curl -X POST http://localhost:3010/upload \
  -F "file=@/path/to/your/cv.pdf"
```

---

## 2. Pruebas Directas con Prisma (Requiere Script de Prueba)

### Nota: Estos comandos requieren crear endpoints o usar Prisma Studio

Para probar las nuevas entidades, puedes usar **Prisma Studio**:

```bash
cd backend
npx prisma studio
```

O crear un script de prueba. Aquí tienes ejemplos de datos para cada entidad:

---

## 3. Ejemplos de Datos para las Nuevas Entidades

### 3.1 Company (Empresa)
```json
{
  "name": "TechCorp Solutions"
}
```

### 3.2 Employee (Empleado)
```json
{
  "companyId": 1,
  "name": "María García",
  "email": "maria.garcia@techcorp.com",
  "role": "Senior Recruiter",
  "isActive": true
}
```

### 3.3 InterviewFlow (Flujo de Entrevista)
```json
{
  "description": "Proceso estándar de selección: Screening, Técnica, Cultural Fit"
}
```

### 3.4 InterviewType (Tipo de Entrevista)
```json
{
  "name": "Técnica",
  "description": "Evaluación de habilidades técnicas y conocimientos"
}
```

### 3.5 Position (Posición)
```json
{
  "companyId": 1,
  "interviewFlowId": 1,
  "title": "Senior Full Stack Developer",
  "description": "Buscamos desarrollador con experiencia en React y Node.js",
  "status": "published",
  "isVisible": true,
  "location": "Madrid, España",
  "jobDescription": "Desarrollar y mantener aplicaciones web modernas",
  "requirements": "5+ años de experiencia, React, Node.js, TypeScript",
  "responsibilities": "Desarrollo frontend y backend, code reviews, mentoring",
  "salaryMin": 50000,
  "salaryMax": 70000,
  "employmentType": "full-time",
  "benefits": "Seguro médico, trabajo remoto, flexibilidad horaria",
  "companyDescription": "TechCorp es una empresa líder en tecnología",
  "applicationDeadline": "2024-12-31T23:59:59.000Z",
  "contactInfo": "jobs@techcorp.com"
}
```

### 3.6 InterviewStep (Paso de Entrevista)
```json
{
  "interviewFlowId": 1,
  "interviewTypeId": 1,
  "name": "Entrevista Técnica - Primera Ronda",
  "orderIndex": 1
}
```

### 3.7 Application (Aplicación)
```json
{
  "positionId": 1,
  "candidateId": 1,
  "applicationDate": "2024-12-01",
  "status": "reviewing",
  "notes": "Candidato con excelente perfil técnico"
}
```

### 3.8 Interview (Entrevista)
```json
{
  "applicationId": 1,
  "interviewStepId": 1,
  "employeeId": 1,
  "interviewDate": "2024-12-15",
  "result": "passed",
  "score": 85,
  "notes": "Excelente conocimiento técnico, buena comunicación"
}
```

---

## 4. Script de Prueba con Prisma (Node.js/TypeScript)

Crea un archivo `backend/scripts/test-schema.ts`:

```typescript
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function testSchema() {
  try {
    // 1. Crear Company
    const company = await prisma.company.create({
      data: {
        name: 'TechCorp Solutions'
      }
    });
    console.log('Company creada:', company);

    // 2. Crear Employee
    const employee = await prisma.employee.create({
      data: {
        companyId: company.id,
        name: 'María García',
        email: 'maria.garcia@techcorp.com',
        role: 'Senior Recruiter',
        isActive: true
      }
    });
    console.log('Employee creado:', employee);

    // 3. Crear InterviewFlow
    const interviewFlow = await prisma.interviewFlow.create({
      data: {
        description: 'Proceso estándar de selección'
      }
    });
    console.log('InterviewFlow creado:', interviewFlow);

    // 4. Crear InterviewType
    const interviewType = await prisma.interviewType.create({
      data: {
        name: 'Técnica',
        description: 'Evaluación de habilidades técnicas'
      }
    });
    console.log('InterviewType creado:', interviewType);

    // 5. Crear InterviewStep
    const interviewStep = await prisma.interviewStep.create({
      data: {
        interviewFlowId: interviewFlow.id,
        interviewTypeId: interviewType.id,
        name: 'Entrevista Técnica - Primera Ronda',
        orderIndex: 1
      }
    });
    console.log('InterviewStep creado:', interviewStep);

    // 6. Crear Position
    const position = await prisma.position.create({
      data: {
        companyId: company.id,
        interviewFlowId: interviewFlow.id,
        title: 'Senior Full Stack Developer',
        description: 'Buscamos desarrollador con experiencia',
        status: 'published',
        isVisible: true,
        location: 'Madrid, España',
        salaryMin: 50000,
        salaryMax: 70000,
        employmentType: 'full-time',
        applicationDeadline: new Date('2024-12-31')
      }
    });
    console.log('Position creada:', position);

    // 7. Obtener un candidato existente (o crear uno)
    const candidate = await prisma.candidate.findFirst();
    if (!candidate) {
      console.log('No hay candidatos. Crea uno primero usando el endpoint /candidates');
      return;
    }

    // 8. Crear Application
    const application = await prisma.application.create({
      data: {
        positionId: position.id,
        candidateId: candidate.id,
        applicationDate: new Date(),
        status: 'reviewing',
        notes: 'Candidato con excelente perfil'
      }
    });
    console.log('Application creada:', application);

    // 9. Crear Interview
    const interview = await prisma.interview.create({
      data: {
        applicationId: application.id,
        interviewStepId: interviewStep.id,
        employeeId: employee.id,
        interviewDate: new Date('2024-12-15'),
        result: 'passed',
        score: 85,
        notes: 'Excelente conocimiento técnico'
      }
    });
    console.log('Interview creada:', interview);

    // 10. Consultas complejas de prueba
    console.log('\n=== Consultas de Prueba ===\n');

    // Aplicaciones por candidato
    const candidateApplications = await prisma.application.findMany({
      where: { candidateId: candidate.id },
      include: { position: { include: { company: true } } }
    });
    console.log(`Aplicaciones del candidato ${candidate.id}:`, candidateApplications.length);

    // Entrevistas en un periodo
    const interviewsInPeriod = await prisma.interview.findMany({
      where: {
        interviewDate: {
          gte: new Date('2024-12-01'),
          lte: new Date('2024-12-31')
        },
        result: 'pending'
      },
      include: {
        application: { include: { candidate: true } },
        employee: true
      }
    });
    console.log(`Entrevistas pendientes en diciembre:`, interviewsInPeriod.length);

    // Posiciones publicadas
    const publishedPositions = await prisma.position.findMany({
      where: {
        status: 'published',
        isVisible: true
      },
      include: { company: true }
    });
    console.log(`Posiciones publicadas:`, publishedPositions.length);

  } catch (error) {
    console.error('Error:', error);
  } finally {
    await prisma.$disconnect();
  }
}

testSchema();
```

Ejecuta el script:
```bash
cd backend
npx ts-node scripts/test-schema.ts
```

---

## 5. Consultas SQL Directas para Probar

### 5.1 Ver todas las tablas
```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;
```

### 5.2 Ver índices creados
```sql
SELECT indexname, tablename 
FROM pg_indexes 
WHERE schemaname = 'public' 
ORDER BY tablename, indexname;
```

### 5.3 Contar aplicaciones por candidato
```sql
SELECT 
  c.id,
  c."firstName" || ' ' || c."lastName" as name,
  COUNT(a.id) as total_applications
FROM "Candidate" c
LEFT JOIN application a ON c.id = a.candidate_id
GROUP BY c.id, c."firstName", c."lastName"
ORDER BY total_applications DESC;
```

### 5.4 Candidatos en proceso de entrevistas
```sql
SELECT DISTINCT
  c.id,
  c."firstName" || ' ' || c."lastName" as candidate_name,
  p.title as position_title,
  i.interview_date,
  i.result
FROM "Candidate" c
INNER JOIN application a ON c.id = a.candidate_id
INNER JOIN interview i ON a.id = i.application_id
INNER JOIN position p ON a.position_id = p.id
WHERE i.interview_date BETWEEN '2024-12-01' AND '2024-12-31'
  AND (i.result = 'pending' OR i.result IS NULL)
ORDER BY i.interview_date;
```

### 5.5 Estadísticas por posición
```sql
SELECT 
  p.id,
  p.title,
  COUNT(DISTINCT a.id) as total_applications,
  COUNT(DISTINCT CASE WHEN a.status = 'hired' THEN a.id END) as hired_count,
  AVG(i.score) as avg_interview_score
FROM position p
LEFT JOIN application a ON p.id = a.position_id
LEFT JOIN interview i ON a.id = i.application_id
WHERE p.status = 'published'
GROUP BY p.id, p.title
ORDER BY total_applications DESC;
```

---

## 6. Prisma Studio (Interfaz Visual)

La forma más fácil de probar el schema es usando Prisma Studio:

```bash
cd backend
npx prisma studio
```

Esto abrirá una interfaz web en `http://localhost:5555` donde puedes:
- Ver todas las tablas
- Crear, editar y eliminar registros
- Probar relaciones entre entidades
- Ver datos en tiempo real

---

## 7. Verificación de Índices

Para verificar que los índices de performance están funcionando:

```sql
-- Ver uso de índices en una consulta
EXPLAIN ANALYZE
SELECT c.*, COUNT(a.id) as application_count
FROM "Candidate" c
LEFT JOIN application a ON c.id = a.candidate_id
WHERE a.status = 'reviewing'
GROUP BY c.id;
```

---

## Notas Importantes

1. **Orden de creación**: Asegúrate de crear las entidades en el orden correcto:
   - Company → Employee
   - InterviewFlow → InterviewType → InterviewStep
   - Company → Position
   - Candidate → Application
   - Application + InterviewStep + Employee → Interview

2. **IDs**: Los IDs se generan automáticamente. Guarda los IDs de las entidades creadas para usarlos en relaciones.

3. **Fechas**: Usa formato ISO 8601 para fechas: `YYYY-MM-DD` o `YYYY-MM-DDTHH:mm:ss.sssZ`

4. **Status válidos**:
   - Position: 'draft', 'published', 'closed', 'archived'
   - Application: 'pending', 'reviewing', 'shortlisted', 'rejected', 'withdrawn', 'hired'
   - Interview result: 'pending', 'passed', 'failed', 'cancelled', 'rescheduled'

