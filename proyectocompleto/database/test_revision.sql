-- ===============================================
-- INSERT TEST DATA FOR REVISION_DIARIA
-- ===============================================

USE CentroAdultoMayores1;
GO

PRINT ' Insertando datos de prueba para revision_diaria...';

-- Verificar que tenemos adultos mayores
SELECT 'ADULTOS MAYORES DISPONIBLES:' as info;
SELECT codigo, nombre, apellido FROM adulto_mayor WHERE codigo IN ('AM001', 'AM002', 'AM003');

-- Verificar que tenemos trabajadores
SELECT 'TRABAJADORES DISPONIBLES:' as info;
SELECT id, nombre, apellido FROM trabajador WHERE activo = 1;

-- Insertar datos de prueba solo si no existen
IF NOT EXISTS (SELECT * FROM revision_diaria WHERE adulto_mayor_codigo = 'AM001' AND fecha_revision = CAST(GETDATE() AS DATE))
BEGIN
    INSERT INTO revision_diaria (
        adulto_mayor_codigo,
        prueba_glucosa,
        presion_sistolica,
        presion_diastolica,
        temperatura,
        saturacion_oxigeno,
        ritmo_cardiaco,
        estado_general,
        notas,
        fecha_revision,
        hora_revision,
        fecha_creacion,
        registrado_por,
        activo
    ) VALUES (
        'AM001',
        95.5,
        120,
        80,
        36.5,
        98,
        72,
        'Estable',
        'Revisión matutina - Sin novedades',
        CAST(GETDATE() AS DATE),
        '08:00:00',
        GETDATE(),
        1,
        1
    );
END

IF NOT EXISTS (SELECT * FROM revision_diaria WHERE adulto_mayor_codigo = 'AM002' AND fecha_revision = CAST(GETDATE() AS DATE))
BEGIN
    INSERT INTO revision_diaria (
        adulto_mayor_codigo,
        prueba_glucosa,
        presion_sistolica,
        presion_diastolica,
        temperatura,
        saturacion_oxigeno,
        ritmo_cardiaco,
        estado_general,
        notas,
        fecha_revision,
        hora_revision,
        fecha_creacion,
        registrado_por,
        activo
    ) VALUES (
        'AM002',
        110.2,
        130,
        85,
        36.7,
        96,
        75,
        'Estable',
        'Revisión matutina - Glucosa ligeramente elevada',
        CAST(GETDATE() AS DATE),
        '08:30:00',
        GETDATE(),
        1,
        1
    );
END

-- Insertar revisión de ayer para AM003
IF NOT EXISTS (SELECT * FROM revision_diaria WHERE adulto_mayor_codigo = 'AM003' AND fecha_revision = CAST(DATEADD(day, -1, GETDATE()) AS DATE))
BEGIN
    INSERT INTO revision_diaria (
        adulto_mayor_codigo,
        prueba_glucosa,
        presion_sistolica,
        presion_diastolica,
        temperatura,
        saturacion_oxigeno,
        ritmo_cardiaco,
        estado_general,
        notas,
        fecha_revision,
        hora_revision,
        fecha_creacion,
        registrado_por,
        activo
    ) VALUES (
        'AM003',
        88.3,
        115,
        75,
        36.3,
        99,
        68,
        'Estable',
        'Revisión de ayer - Todo normal',
        CAST(DATEADD(day, -1, GETDATE()) AS DATE),
        '09:00:00',
        DATEADD(day, -1, GETDATE()),
        1,
        1
    );
END

-- Verificar datos insertados
SELECT 'DATOS INSERTADOS:' as info;
SELECT 
    rd.id_revision,
    rd.adulto_mayor_codigo,
    am.nombre + ' ' + am.apellido as nombre_paciente,
    rd.temperatura,
    rd.presion_sistolica,
    rd.presion_diastolica,
    rd.fecha_revision,
    rd.estado_general
FROM revision_diaria rd
INNER JOIN adulto_mayor am ON rd.adulto_mayor_codigo = am.codigo
WHERE rd.activo = 1
ORDER BY rd.fecha_revision DESC;

PRINT '✅ Datos de prueba insertados correctamente';
PRINT '🚀 Los endpoints revision-diaria ahora tendrán datos para mostrar';