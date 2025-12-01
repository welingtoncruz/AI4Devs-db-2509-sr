const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

async function testSchema() {
  try {
    console.log('🚀 Iniciando pruebas del schema...\n');

    // 1. Crear Company
    console.log('1. Creando Company...');
    const company = await prisma.company.create({
      data: {
        name: 'TechCorp Solutions'
      }
    });
    console.log('✅ Company creada:', company);
    console.log('');

    // 2. Crear Employee
    console.log('2. Creando Employee...');
    const employee = await prisma.employee.create({
      data: {
        companyId: company.id,
        name: 'María García',
        email: 'maria.garcia@techcorp.com',
        role: 'Senior Recruiter',
        isActive: true
      }
    });
    console.log('✅ Employee creado:', employee);
    console.log('');

    // 3. Crear InterviewFlow
    console.log('3. Creando InterviewFlow...');
    const interviewFlow = await prisma.interviewFlow.create({
      data: {
        description: 'Proceso estándar de selección: Screening, Técnica, Cultural Fit'
      }
    });
    console.log('✅ InterviewFlow creado:', interviewFlow);
    console.log('');

    // 4. Crear InterviewType
    console.log('4. Creando InterviewType...');
    const interviewType = await prisma.interviewType.create({
      data: {
        name: 'Técnica',
        description: 'Evaluación de habilidades técnicas y conocimientos'
      }
    });
    console.log('✅ InterviewType creado:', interviewType);
    console.log('');

    // 5. Crear InterviewStep
    console.log('5. Creando InterviewStep...');
    const interviewStep = await prisma.interviewStep.create({
      data: {
        interviewFlowId: interviewFlow.id,
        interviewTypeId: interviewType.id,
        name: 'Entrevista Técnica - Primera Ronda',
        orderIndex: 1
      }
    });
    console.log('✅ InterviewStep creado:', interviewStep);
    console.log('');

    // 6. Crear Position
    console.log('6. Creando Position...');
    const position = await prisma.position.create({
      data: {
        companyId: company.id,
        interviewFlowId: interviewFlow.id,
        title: 'Senior Full Stack Developer',
        description: 'Buscamos desarrollador con experiencia en React y Node.js',
        status: 'published',
        isVisible: true,
        location: 'Madrid, España',
        jobDescription: 'Desarrollar y mantener aplicaciones web modernas',
        requirements: '5+ años de experiencia, React, Node.js, TypeScript',
        responsibilities: 'Desarrollo frontend y backend, code reviews, mentoring',
        salaryMin: 50000,
        salaryMax: 70000,
        employmentType: 'full-time',
        benefits: 'Seguro médico, trabajo remoto, flexibilidad horaria',
        companyDescription: 'TechCorp es una empresa líder en tecnología',
        applicationDeadline: new Date('2024-12-31'),
        contactInfo: 'jobs@techcorp.com'
      }
    });
    console.log('✅ Position creada:', position);
    console.log('');

    // 7. Obtener un candidato existente (o crear uno)
    console.log('7. Buscando candidato existente...');
    let candidate = await prisma.candidate.findFirst();
    if (!candidate) {
      console.log('⚠️  No hay candidatos. Creando uno de prueba...');
      candidate = await prisma.candidate.create({
        data: {
          firstName: 'Juan',
          lastName: 'Pérez',
          email: 'juan.perez.test@example.com',
          phone: '+34 600 123 456',
          address: 'Calle Mayor 123, Madrid'
        }
      });
      console.log('✅ Candidato de prueba creado:', candidate);
    } else {
      console.log('✅ Candidato encontrado:', candidate);
    }
    console.log('');

    // 8. Crear Application
    console.log('8. Creando Application...');
    const application = await prisma.application.create({
      data: {
        positionId: position.id,
        candidateId: candidate.id,
        applicationDate: new Date(),
        status: 'reviewing',
        notes: 'Candidato con excelente perfil técnico'
      }
    });
    console.log('✅ Application creada:', application);
    console.log('');

    // 9. Crear Interview
    console.log('9. Creando Interview...');
    const interview = await prisma.interview.create({
      data: {
        applicationId: application.id,
        interviewStepId: interviewStep.id,
        employeeId: employee.id,
        interviewDate: new Date('2024-12-15'),
        result: 'passed',
        score: 85,
        notes: 'Excelente conocimiento técnico, buena comunicación'
      }
    });
    console.log('✅ Interview creada:', interview);
    console.log('');

    // 10. Consultas complejas de prueba
    console.log('📊 === Consultas de Prueba ===\n');

    // Aplicaciones por candidato
    console.log('10.1. Aplicaciones por candidato:');
    const candidateApplications = await prisma.application.findMany({
      where: { candidateId: candidate.id },
      include: { 
        position: { 
          include: { company: true } 
        } 
      }
    });
    console.log(`   Candidato ${candidate.firstName} ${candidate.lastName} tiene ${candidateApplications.length} aplicación(es)`);
    candidateApplications.forEach((app, idx) => {
      console.log(`   ${idx + 1}. ${app.position.title} en ${app.position.company.name} - Estado: ${app.status}`);
    });
    console.log('');

    // Entrevistas en un periodo
    console.log('10.2. Entrevistas en periodo (diciembre 2024):');
    const interviewsInPeriod = await prisma.interview.findMany({
      where: {
        interviewDate: {
          gte: new Date('2024-12-01'),
          lte: new Date('2024-12-31')
        },
        result: 'pending'
      },
      include: {
        application: { 
          include: { candidate: true } 
        },
        employee: true
      }
    });
    console.log(`   Encontradas ${interviewsInPeriod.length} entrevista(s) pendiente(s) en diciembre`);
    console.log('');

    // Posiciones publicadas
    console.log('10.3. Posiciones publicadas:');
    const publishedPositions = await prisma.position.findMany({
      where: {
        status: 'published',
        isVisible: true
      },
      include: { company: true }
    });
    console.log(`   Total: ${publishedPositions.length} posición(es) publicada(s)`);
    publishedPositions.forEach((pos, idx) => {
      console.log(`   ${idx + 1}. ${pos.title} en ${pos.company.name} - ${pos.location}`);
    });
    console.log('');

    // Estadísticas de entrevistas por empleado
    console.log('10.4. Estadísticas de entrevistas por empleado:');
    const employeeStats = await prisma.interview.groupBy({
      by: ['employeeId'],
      where: {
        interviewDate: {
          gte: new Date('2024-12-01'),
          lte: new Date('2024-12-31')
        }
      },
      _count: {
        id: true
      },
      _avg: {
        score: true
      }
    });
    
    for (const stat of employeeStats) {
      const emp = await prisma.employee.findUnique({
        where: { id: stat.employeeId }
      });
      const avgScore = stat._avg.score ? stat._avg.score.toFixed(2) : 'N/A';
      console.log(`   ${emp?.name}: ${stat._count.id} entrevista(s), promedio: ${avgScore}`);
    }
    console.log('');

    console.log('✅ Todas las pruebas completadas exitosamente!');
    console.log('\n💡 Tip: Usa "npx prisma studio" para ver los datos en una interfaz visual');

  } catch (error) {
    console.error('❌ Error durante las pruebas:', error);
    if (error instanceof Error) {
      console.error('   Mensaje:', error.message);
    }
  } finally {
    await prisma.$disconnect();
  }
}

testSchema();

