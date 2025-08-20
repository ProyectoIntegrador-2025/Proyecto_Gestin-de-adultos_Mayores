-- ===============================================
-- INSERT TEST DATA FOR REVISION_DIARIA V2
-- ===============================================

USE CentroAdultoMayores1;
GO

PRINT '📝 Insertando datos de prueba para revision_diaria (v2)...';

-- Insertar datos de prueba con IDs correctos de trabajador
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
) VALUES 
-- Revisión para AM001 - registrada por Cristian Aguilar
(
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
    1007, -- Cristian Aguilar
    1
),
-- Revisión para AM002 - registrada por Megan Castro  
(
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
    1008, -- Megan Castro
    1
),
-- Revisión de ayer para AM003 - registrada por Krisly Mayorga
(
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
    1009, -- Krisly Mayorga
    1
);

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
    rd.estado_general,
    t.nombre + ' ' + t.apellido as registrado_por
FROM revision_diaria rd
INNER JOIN adulto_mayor am ON rd.adulto_mayor_codigo = am.codigo
INNER JOIN trabajador t ON rd.registrado_por = t.id
WHERE rd.activo = 1
ORDER BY rd.fecha_revision DESC;

PRINT '✅ Datos de prueba insertados correctamente';
PRINT '🚀 Los endpoints revision-diaria ahora tendrán datos para mostrar';