-- ===============================================
-- INSERTAR DATOS DE PRUEBA - SISTEMA MÉDICO INTEGRAL
-- ===============================================
-- Este script inserta datos de prueba para demostrar 
-- la integración completa Backend + Frontend + Base de Datos
-- ===============================================

USE CentroAdultoMayores1;
GO

PRINT '🧪 Iniciando inserción de datos de prueba médicos...';

-- ===============================================
-- VERIFICAR QUE LAS TABLAS EXISTEN
-- ===============================================

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'datos_generales')
BEGIN
    PRINT '❌ ERROR: Tabla datos_generales no existe. Ejecutar primero MIGRACION_SEGURA_TABLAS_MEDICAS.sql';
    RETURN;
END

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'revision_diaria')
BEGIN
    PRINT '❌ ERROR: Tabla revision_diaria no existe. Ejecutar primero MIGRACION_SEGURA_TABLAS_MEDICAS.sql';
    RETURN;
END

PRINT '✅ Verificación completada - Tablas médicas disponibles';

-- ===============================================
-- INSERTAR DATOS GENERALES MÉDICOS
-- ===============================================

PRINT '🩸 Insertando datos generales médicos...';

-- Limpiar datos de prueba anteriores (solo si existen)
DELETE FROM datos_generales WHERE tipo_de_sangre IN ('A+', 'O-', 'B+', 'AB+');

-- Insertar datos generales para adultos mayores existentes
INSERT INTO datos_generales (adulto_mayor_codigo, tipo_de_sangre, alergias, fecha_registro)
SELECT TOP 5
    codigo,
    CASE 
        WHEN codigo LIKE '%1%' THEN 'A+'
        WHEN codigo LIKE '%2%' THEN 'O-'
        WHEN codigo LIKE '%3%' THEN 'B+'
        WHEN codigo LIKE '%4%' THEN 'AB+'
        ELSE 'O+'
    END,
    CASE 
        WHEN codigo LIKE '%1%' THEN 'Penicilina, Aspirina'
        WHEN codigo LIKE '%2%' THEN 'Ninguna conocida'
        WHEN codigo LIKE '%3%' THEN 'Mariscos, Nueces'
        WHEN codigo LIKE '%4%' THEN 'Sulfonamidas'
        ELSE 'Ibuprofeno'
    END,
    GETDATE()
FROM adulto_mayor
WHERE codigo NOT IN (SELECT adulto_mayor_codigo FROM datos_generales WHERE activo = 1);

DECLARE @datos_insertados INT = @@ROWCOUNT;
PRINT '✅ Insertados ' + CAST(@datos_insertados AS VARCHAR(10)) + ' registros de datos generales';

-- ===============================================
-- INSERTAR REGISTROS DE PESO Y ALTURA
-- ===============================================

PRINT '📏 Insertando registros de peso y altura...';

-- Limpiar datos de prueba anteriores
DELETE FROM peso_altura WHERE notas LIKE '%PRUEBA%';

-- Insertar peso y altura para adultos mayores
INSERT INTO peso_altura (adulto_mayor_codigo, peso, altura, notas, registrado_por, fecha_registro)
SELECT TOP 5
    am.codigo,
    ROUND(50 + (ABS(CHECKSUM(NEWID())) % 40), 1) + 0.5, -- Peso entre 50.5 y 90.5 kg
    ROUND(1.50 + (ABS(CHECKSUM(NEWID())) % 40) * 0.01, 2), -- Altura entre 1.50 y 1.90 m
    'REGISTRO DE PRUEBA - Sistema médico integral',
    1, -- Asumiendo que existe trabajador con ID 1
    GETDATE()
FROM adulto_mayor am
WHERE EXISTS (SELECT 1 FROM trabajador WHERE id = 1); -- Solo si existe trabajador

DECLARE @peso_insertados INT = @@ROWCOUNT;
PRINT '✅ Insertados ' + CAST(@peso_insertados AS VARCHAR(10)) + ' registros de peso y altura';

-- ===============================================
-- INSERTAR REVISIONES DIARIAS
-- ===============================================

PRINT '🩺 Insertando revisiones diarias...';

-- Limpiar revisiones de prueba anteriores
DELETE FROM revision_diaria WHERE notas LIKE '%PRUEBA%';

-- Insertar revisiones diarias para diferentes fechas
DECLARE @fecha_revision DATE = CAST(GETDATE() AS DATE);
DECLARE @contador INT = 0;

-- Insertar revisiones para los últimos 3 días
WHILE @contador < 3
BEGIN
    INSERT INTO revision_diaria (
        adulto_mayor_codigo, 
        prueba_glucosa, 
        presion_sistolica, 
        presion_diastolica, 
        ritmo_cardiaco, 
        temperatura,
        saturacion_oxigeno,
        estado_general, 
        notas, 
        fecha_revision, 
        registrado_por
    )
    SELECT TOP 3
        am.codigo,
        ROUND(80 + (ABS(CHECKSUM(NEWID())) % 60), 1), -- Glucosa entre 80-140 mg/dL
        120 + (ABS(CHECKSUM(NEWID())) % 40), -- Sistólica entre 120-160
        70 + (ABS(CHECKSUM(NEWID())) % 20),  -- Diastólica entre 70-90
        60 + (ABS(CHECKSUM(NEWID())) % 40),  -- Ritmo cardíaco entre 60-100
        36.0 + (ABS(CHECKSUM(NEWID())) % 30) * 0.1, -- Temperatura entre 36.0-39.0
        95 + (ABS(CHECKSUM(NEWID())) % 6),   -- Saturación entre 95-100%
        CASE (ABS(CHECKSUM(NEWID())) % 4)
            WHEN 0 THEN 'Excelente'
            WHEN 1 THEN 'Bueno'
            WHEN 2 THEN 'Regular'
            ELSE 'Requiere atención'
        END,
        'REVISIÓN DE PRUEBA - Signos vitales normales. Paciente estable.',
        DATEADD(day, -@contador, @fecha_revision),
        1
    FROM adulto_mayor am
    WHERE EXISTS (SELECT 1 FROM trabajador WHERE id = 1)
    AND am.codigo NOT IN (
        SELECT adulto_mayor_codigo 
        FROM revision_diaria 
        WHERE fecha_revision = DATEADD(day, -@contador, @fecha_revision)
        AND activo = 1
    );
    
    SET @contador = @contador + 1;
END

DECLARE @revisiones_insertadas INT = @@ROWCOUNT;
PRINT '✅ Insertadas revisiones diarias para últimos 3 días';

-- ===============================================
-- INSERTAR REGISTROS DE HISTORIAL MÉDICO
-- ===============================================

PRINT '📄 Insertando registros de historial médico...';

-- Verificar que existe la tabla historial_medico
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'historial_medico')
BEGIN
    -- Limpiar registros de prueba anteriores
    DELETE FROM historial_medico WHERE descripcion LIKE '%PRUEBA%';

    -- Insertar registros de historial variados
    INSERT INTO historial_medico (descripcion, tipo, fecha, adulto_mayor_codigo)
    SELECT TOP 10
        CASE (ABS(CHECKSUM(NEWID())) % 6)
            WHEN 0 THEN 'CONSULTA DE PRUEBA - Revisión médica general. Paciente presenta buen estado de salud.'
            WHEN 1 THEN 'DIAGNÓSTICO DE PRUEBA - Control de hipertensión arterial. Medicación ajustada.'
            WHEN 2 THEN 'TRATAMIENTO DE PRUEBA - Fisioterapia para mejora de movilidad en extremidades.'
            WHEN 3 THEN 'EMERGENCIA DE PRUEBA - Atención por caída menor. Sin fracturas detectadas.'
            WHEN 4 THEN 'REVISIÓN DE PRUEBA - Control de diabetes tipo 2. Niveles estables.'
            ELSE 'CONSULTA DE PRUEBA - Evaluación nutricional. Recomendaciones dietéticas.'
        END,
        CASE (ABS(CHECKSUM(NEWID())) % 5)
            WHEN 0 THEN 'Consulta'
            WHEN 1 THEN 'Diagnóstico'
            WHEN 2 THEN 'Tratamiento'
            WHEN 3 THEN 'Emergencia'
            ELSE 'Revisión'
        END,
        DATEADD(day, -(ABS(CHECKSUM(NEWID())) % 30), GETDATE()), -- Últimos 30 días
        codigo
    FROM adulto_mayor;

    DECLARE @historial_insertado INT = @@ROWCOUNT;
    PRINT '✅ Insertados ' + CAST(@historial_insertado AS VARCHAR(10)) + ' registros de historial médico';
END
ELSE
BEGIN
    PRINT '⚠️ Tabla historial_medico no encontrada - Omitiendo inserción de historial';
END

-- ===============================================
-- INSERTAR INFORMACIÓN ADICIONAL
-- ===============================================

PRINT '🦽 Insertando información adicional...';

-- Limpiar datos adicionales de prueba anteriores
DELETE FROM adicionales WHERE movilidad LIKE '%PRUEBA%';

-- Insertar información adicional
INSERT INTO adicionales (adulto_mayor_codigo, movilidad, dispositivos_asistencia, cirugias_previas, padecimientos, nivel_dependencia, fecha_registro)
SELECT TOP 5
    codigo,
    CASE (ABS(CHECKSUM(NEWID())) % 4)
        WHEN 0 THEN 'Independiente - PRUEBA'
        WHEN 1 THEN 'Asistida - PRUEBA'
        WHEN 2 THEN 'Limitada - PRUEBA'
        ELSE 'Requiere supervisión - PRUEBA'
    END,
    CASE (ABS(CHECKSUM(NEWID())) % 4)
        WHEN 0 THEN 'Bastón'
        WHEN 1 THEN 'Andador'
        WHEN 2 THEN 'Silla de ruedas'
        ELSE 'Ninguno'
    END,
    CASE (ABS(CHECKSUM(NEWID())) % 3)
        WHEN 0 THEN 'Cataratas (2019), Apendicectomía (1985)'
        WHEN 1 THEN 'Reemplazo de cadera (2020)'
        ELSE 'Ninguna cirugía previa'
    END,
    CASE (ABS(CHECKSUM(NEWID())) % 4)
        WHEN 0 THEN 'Hipertensión arterial, Diabetes tipo 2'
        WHEN 1 THEN 'Artritis reumatoide'
        WHEN 2 THEN 'Osteoporosis'
        ELSE 'Ningún padecimiento crónico'
    END,
    CASE (ABS(CHECKSUM(NEWID())) % 3)
        WHEN 0 THEN 'Independiente'
        WHEN 1 THEN 'Parcial'
        ELSE 'Total'
    END,
    GETDATE()
FROM adulto_mayor;

DECLARE @adicionales_insertados INT = @@ROWCOUNT;
PRINT '✅ Insertados ' + CAST(@adicionales_insertados AS VARCHAR(10)) + ' registros adicionales';

-- ===============================================
-- VERIFICACIÓN FINAL Y ESTADÍSTICAS
-- ===============================================

PRINT '📊 Generando estadísticas finales...';

-- Mostrar resumen de datos insertados
SELECT 
    'DATOS GENERALES' as Tabla,
    COUNT(*) as Total_Registros,
    COUNT(CASE WHEN fecha_registro >= CAST(GETDATE() AS DATE) THEN 1 END) as Insertados_Hoy
FROM datos_generales WHERE activo = 1

UNION ALL

SELECT 
    'PESO Y ALTURA' as Tabla,
    COUNT(*) as Total_Registros,
    COUNT(CASE WHEN fecha_registro >= CAST(GETDATE() AS DATE) THEN 1 END) as Insertados_Hoy
FROM peso_altura WHERE activo = 1

UNION ALL

SELECT 
    'REVISION DIARIA' as Tabla,
    COUNT(*) as Total_Registros,
    COUNT(CASE WHEN fecha_creacion >= CAST(GETDATE() AS DATE) THEN 1 END) as Insertados_Hoy
FROM revision_diaria WHERE activo = 1

UNION ALL

SELECT 
    'ADICIONALES' as Tabla,
    COUNT(*) as Total_Registros,
    COUNT(CASE WHEN fecha_registro >= CAST(GETDATE() AS DATE) THEN 1 END) as Insertados_Hoy
FROM adicionales WHERE activo = 1;

-- Mostrar muestra de la vista integrada
PRINT '👁️ Muestra de vista integrada:';
SELECT TOP 3 * FROM vista_resumen_medico;

-- ===============================================
-- INSTRUCCIONES PARA VER LOS DATOS
-- ===============================================

PRINT '';
PRINT '🎉 =============================================';
PRINT '✅ DATOS DE PRUEBA INSERTADOS EXITOSAMENTE';
PRINT '🎉 =============================================';
PRINT '';
PRINT '📋 Datos insertados:';
PRINT '   ✅ Datos generales médicos (tipo sangre, alergias)';
PRINT '   ✅ Registros de peso y altura con IMC';
PRINT '   ✅ Revisiones diarias con signos vitales';
PRINT '   ✅ Registros de historial médico variados';
PRINT '   ✅ Información adicional de movilidad';
PRINT '';
PRINT '🔍 Para ver los datos en la interfaz:';
PRINT '   1. Refresh tu navegador (F5)';
PRINT '   2. Ve a "Gestión Médica Integral"';
PRINT '   3. Explora las pestañas del Dashboard';
PRINT '   4. Verás datos reales funcionando!';
PRINT '';
PRINT '🎯 Funcionalidades que puedes probar:';
PRINT '   📊 Dashboard con estadísticas reales';
PRINT '   📄 Historial completo con registros';
PRINT '   🔍 Consulta por cédula funcionando';
PRINT '   🩺 Revisiones diarias con datos';
PRINT '';

GO