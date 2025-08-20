-- ===============================================
-- SETUP COMPLETO - SISTEMA MÉDICO INTEGRAL
-- ===============================================
-- Este script único hace todo:
-- 1. Crea las tablas médicas
-- 2. Inserta datos de prueba
-- 3. Configura el sistema completo
-- ===============================================

USE CentroAdultoMayores1;
GO

PRINT '🚀 Iniciando setup completo del sistema médico...';

-- ===============================================
-- PARTE 1: CREAR TABLAS MÉDICAS
-- ===============================================

PRINT '🗄️ Creando tablas médicas...';

-- 1. TABLA: datos_generales
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'datos_generales')
BEGIN
    CREATE TABLE datos_generales (
        id INT IDENTITY(1,1) PRIMARY KEY,
        adulto_mayor_codigo VARCHAR(20) NOT NULL,
        tipo_de_sangre VARCHAR(10) NULL,
        alergias VARCHAR(255) NULL,
        fecha_registro DATETIME DEFAULT GETDATE(),
        fecha_actualizacion DATETIME DEFAULT GETDATE(),
        activo BIT DEFAULT 1,
        
        CONSTRAINT FK_datos_generales_adulto_mayor 
            FOREIGN KEY (adulto_mayor_codigo) 
            REFERENCES adulto_mayor(codigo)
            ON DELETE CASCADE,
            
        INDEX IX_datos_generales_adulto_codigo (adulto_mayor_codigo),
        INDEX IX_datos_generales_activo (activo)
    );
    PRINT '✅ Tabla datos_generales creada';
END

-- 2. TABLA: peso_altura
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'peso_altura')
BEGIN
    CREATE TABLE peso_altura (
        id INT IDENTITY(1,1) PRIMARY KEY,
        adulto_mayor_codigo VARCHAR(20) NOT NULL,
        peso DECIMAL(5,2) NULL CHECK (peso >= 0 AND peso <= 300),
        altura DECIMAL(5,2) NULL CHECK (altura >= 0.5 AND altura <= 2.5),
        imc AS (CASE WHEN altura > 0 THEN peso / (altura * altura) ELSE NULL END),
        fecha_registro DATETIME DEFAULT GETDATE(),
        fecha_actualizacion DATETIME DEFAULT GETDATE(),
        registrado_por INT NULL,
        notas VARCHAR(255) NULL,
        activo BIT DEFAULT 1,
        
        CONSTRAINT FK_peso_altura_adulto_mayor 
            FOREIGN KEY (adulto_mayor_codigo) 
            REFERENCES adulto_mayor(codigo)
            ON DELETE CASCADE,
            
        CONSTRAINT FK_peso_altura_trabajador 
            FOREIGN KEY (registrado_por) 
            REFERENCES trabajador(id)
            ON DELETE SET NULL,
            
        INDEX IX_peso_altura_adulto_codigo (adulto_mayor_codigo),
        INDEX IX_peso_altura_fecha (fecha_registro DESC),
        INDEX IX_peso_altura_activo (activo)
    );
    PRINT '✅ Tabla peso_altura creada';
END

-- 3. TABLA: revision_diaria
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'revision_diaria')
BEGIN
    CREATE TABLE revision_diaria (
        id_revision INT IDENTITY(1,1) PRIMARY KEY,
        adulto_mayor_codigo VARCHAR(20) NOT NULL,
        
        prueba_glucosa DECIMAL(5,2) NULL CHECK (prueba_glucosa >= 0 AND prueba_glucosa <= 600),
        presion_sistolica INT NULL CHECK (presion_sistolica >= 60 AND presion_sistolica <= 300),
        presion_diastolica INT NULL CHECK (presion_diastolica >= 30 AND presion_diastolica <= 200),
        presion AS (CAST(presion_sistolica AS VARCHAR(3)) + '/' + CAST(presion_diastolica AS VARCHAR(3))),
        ritmo_cardiaco INT NULL CHECK (ritmo_cardiaco >= 30 AND ritmo_cardiaco <= 200),
        temperatura DECIMAL(4,1) NULL CHECK (temperatura >= 32.0 AND temperatura <= 45.0),
        saturacion_oxigeno INT NULL CHECK (saturacion_oxigeno >= 70 AND saturacion_oxigeno <= 100),
        
        estado_general VARCHAR(50) NULL,
        notas VARCHAR(500) NULL,
        
        fecha_revision DATE DEFAULT CAST(GETDATE() AS DATE),
        hora_revision TIME DEFAULT CAST(GETDATE() AS TIME),
        registrado_por INT NOT NULL,
        fecha_creacion DATETIME DEFAULT GETDATE(),
        activo BIT DEFAULT 1,
        
        CONSTRAINT FK_revision_diaria_adulto_mayor 
            FOREIGN KEY (adulto_mayor_codigo) 
            REFERENCES adulto_mayor(codigo)
            ON DELETE CASCADE,
            
        CONSTRAINT FK_revision_diaria_trabajador 
            FOREIGN KEY (registrado_por) 
            REFERENCES trabajador(id)
            ON DELETE NO ACTION,
            
        CONSTRAINT UK_revision_diaria_adulto_fecha 
            UNIQUE (adulto_mayor_codigo, fecha_revision),
            
        INDEX IX_revision_diaria_adulto_codigo (adulto_mayor_codigo),
        INDEX IX_revision_diaria_fecha (fecha_revision DESC),
        INDEX IX_revision_diaria_registrado_por (registrado_por),
        INDEX IX_revision_diaria_activo (activo),
        INDEX IX_revision_diaria_estado (estado_general)
    );
    PRINT '✅ Tabla revision_diaria creada';
END

-- 4. TABLA: adicionales
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'adicionales')
BEGIN
    CREATE TABLE adicionales (
        id INT IDENTITY(1,1) PRIMARY KEY,
        adulto_mayor_codigo VARCHAR(20) NOT NULL,
        movilidad VARCHAR(100) NULL,
        dispositivos_asistencia VARCHAR(255) NULL,
        cirugias_previas VARCHAR(500) NULL,
        padecimientos VARCHAR(500) NULL,
        nivel_dependencia VARCHAR(50) NULL,
        fecha_registro DATETIME DEFAULT GETDATE(),
        fecha_actualizacion DATETIME DEFAULT GETDATE(),
        activo BIT DEFAULT 1,
        
        CONSTRAINT FK_adicionales_adulto_mayor 
            FOREIGN KEY (adulto_mayor_codigo) 
            REFERENCES adulto_mayor(codigo)
            ON DELETE CASCADE,
            
        INDEX IX_adicionales_adulto_codigo (adulto_mayor_codigo),
        INDEX IX_adicionales_activo (activo)
    );
    PRINT '✅ Tabla adicionales creada';
END

-- 5. VISTA: resumen médico
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.VIEWS WHERE TABLE_NAME = 'vista_resumen_medico')
BEGIN
    EXEC('
    CREATE VIEW vista_resumen_medico AS
    SELECT 
        am.codigo,
        am.nombre + '' '' + am.apellido as nombre_completo,
        am.cedula_dni,
        
        dg.tipo_de_sangre,
        dg.alergias,
        
        pa.peso as ultimo_peso,
        pa.altura,
        pa.imc,
        pa.fecha_registro as fecha_ultimo_peso,
        
        rd.fecha_revision as ultima_revision,
        rd.presion as ultima_presion,
        rd.ritmo_cardiaco as ultimo_ritmo_cardiaco,
        rd.estado_general as ultimo_estado,
        
        ad.movilidad,
        ad.nivel_dependencia,
        ad.dispositivos_asistencia
        
    FROM adulto_mayor am
    LEFT JOIN datos_generales dg ON am.codigo = dg.adulto_mayor_codigo AND dg.activo = 1
    LEFT JOIN (
        SELECT adulto_mayor_codigo, peso, altura, imc, fecha_registro,
               ROW_NUMBER() OVER (PARTITION BY adulto_mayor_codigo ORDER BY fecha_registro DESC) as rn
        FROM peso_altura WHERE activo = 1
    ) pa ON am.codigo = pa.adulto_mayor_codigo AND pa.rn = 1
    LEFT JOIN (
        SELECT adulto_mayor_codigo, fecha_revision, presion, ritmo_cardiaco, estado_general,
               ROW_NUMBER() OVER (PARTITION BY adulto_mayor_codigo ORDER BY fecha_revision DESC) as rn
        FROM revision_diaria WHERE activo = 1
    ) rd ON am.codigo = rd.adulto_mayor_codigo AND rd.rn = 1
    LEFT JOIN adicionales ad ON am.codigo = ad.adulto_mayor_codigo AND ad.activo = 1
    ');
    PRINT '✅ Vista vista_resumen_medico creada';
END

-- ===============================================
-- PARTE 2: INSERTAR DATOS DE PRUEBA
-- ===============================================

PRINT '🧪 Insertando datos de prueba...';

-- Limpiar datos de prueba anteriores
DELETE FROM revision_diaria WHERE notas LIKE '%PRUEBA%';
DELETE FROM peso_altura WHERE notas LIKE '%PRUEBA%';
DELETE FROM datos_generales WHERE alergias LIKE '%PRUEBA%' OR tipo_de_sangre IN ('A+', 'O-', 'B+', 'AB+');
DELETE FROM adicionales WHERE movilidad LIKE '%PRUEBA%';

-- DATOS GENERALES
INSERT INTO datos_generales (adulto_mayor_codigo, tipo_de_sangre, alergias, fecha_registro)
SELECT TOP 5
    codigo,
    CASE 
        WHEN ROW_NUMBER() OVER (ORDER BY codigo) % 5 = 1 THEN 'A+'
        WHEN ROW_NUMBER() OVER (ORDER BY codigo) % 5 = 2 THEN 'O-'
        WHEN ROW_NUMBER() OVER (ORDER BY codigo) % 5 = 3 THEN 'B+'
        WHEN ROW_NUMBER() OVER (ORDER BY codigo) % 5 = 4 THEN 'AB+'
        ELSE 'O+'
    END,
    CASE 
        WHEN ROW_NUMBER() OVER (ORDER BY codigo) % 5 = 1 THEN 'Penicilina, Aspirina'
        WHEN ROW_NUMBER() OVER (ORDER BY codigo) % 5 = 2 THEN 'Ninguna conocida'
        WHEN ROW_NUMBER() OVER (ORDER BY codigo) % 5 = 3 THEN 'Mariscos, Nueces'
        WHEN ROW_NUMBER() OVER (ORDER BY codigo) % 5 = 4 THEN 'Sulfonamidas'
        ELSE 'Ibuprofeno'
    END,
    GETDATE()
FROM adulto_mayor;

PRINT '✅ Datos generales insertados: ' + CAST(@@ROWCOUNT AS VARCHAR(10));

-- PESO Y ALTURA
INSERT INTO peso_altura (adulto_mayor_codigo, peso, altura, notas, registrado_por, fecha_registro)
SELECT TOP 5
    codigo,
    65.5 + (ROW_NUMBER() OVER (ORDER BY codigo) * 3.2), -- Peso variado
    1.60 + (ROW_NUMBER() OVER (ORDER BY codigo) * 0.05), -- Altura variada
    'REGISTRO DE PRUEBA - Sistema médico integral',
    1,
    GETDATE()
FROM adulto_mayor
WHERE EXISTS (SELECT 1 FROM trabajador WHERE id = 1);

PRINT '✅ Peso y altura insertados: ' + CAST(@@ROWCOUNT AS VARCHAR(10));

-- REVISIONES DIARIAS
DECLARE @fecha_hoy DATE = CAST(GETDATE() AS DATE);
DECLARE @contador INT = 0;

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
        codigo,
        90 + (ROW_NUMBER() OVER (ORDER BY codigo) * 5), -- Glucosa
        120 + (ROW_NUMBER() OVER (ORDER BY codigo) * 10), -- Sistólica
        80 + (ROW_NUMBER() OVER (ORDER BY codigo) * 5), -- Diastólica
        70 + (ROW_NUMBER() OVER (ORDER BY codigo) * 8), -- Ritmo cardíaco
        36.5 + (ROW_NUMBER() OVER (ORDER BY codigo) * 0.3), -- Temperatura
        97 + (ROW_NUMBER() OVER (ORDER BY codigo) % 4), -- Saturación
        CASE ROW_NUMBER() OVER (ORDER BY codigo) % 4
            WHEN 1 THEN 'Excelente'
            WHEN 2 THEN 'Bueno'
            WHEN 3 THEN 'Regular'
            ELSE 'Requiere atención'
        END,
        'REVISIÓN DE PRUEBA - Signos vitales monitoreados correctamente.',
        DATEADD(day, -@contador, @fecha_hoy),
        1
    FROM adulto_mayor
    WHERE EXISTS (SELECT 1 FROM trabajador WHERE id = 1)
    AND codigo NOT IN (
        SELECT adulto_mayor_codigo 
        FROM revision_diaria 
        WHERE fecha_revision = DATEADD(day, -@contador, @fecha_hoy)
        AND activo = 1
    );
    
    SET @contador = @contador + 1;
END

PRINT '✅ Revisiones diarias insertadas para últimos 3 días';

-- HISTORIAL MÉDICO (si existe la tabla)
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'historial_medico')
BEGIN
    DELETE FROM historial_medico WHERE descripcion LIKE '%PRUEBA%';
    
    INSERT INTO historial_medico (descripcion, tipo, fecha, adulto_mayor_codigo)
    SELECT TOP 10
        CASE ROW_NUMBER() OVER (ORDER BY codigo) % 6
            WHEN 1 THEN 'CONSULTA DE PRUEBA - Revisión médica general. Paciente estable.'
            WHEN 2 THEN 'DIAGNÓSTICO DE PRUEBA - Control de hipertensión. Medicación ajustada.'
            WHEN 3 THEN 'TRATAMIENTO DE PRUEBA - Fisioterapia para movilidad.'
            WHEN 4 THEN 'EMERGENCIA DE PRUEBA - Atención por caída. Sin complicaciones.'
            WHEN 5 THEN 'REVISIÓN DE PRUEBA - Control de diabetes. Niveles normales.'
            ELSE 'CONSULTA DE PRUEBA - Evaluación nutricional completa.'
        END,
        CASE ROW_NUMBER() OVER (ORDER BY codigo) % 5
            WHEN 1 THEN 'Consulta'
            WHEN 2 THEN 'Diagnóstico'
            WHEN 3 THEN 'Tratamiento'
            WHEN 4 THEN 'Emergencia'
            ELSE 'Revisión'
        END,
        DATEADD(day, -(ROW_NUMBER() OVER (ORDER BY codigo) * 2), GETDATE()),
        codigo
    FROM adulto_mayor;
    
    PRINT '✅ Historial médico insertado: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
END

-- INFORMACIÓN ADICIONAL
INSERT INTO adicionales (adulto_mayor_codigo, movilidad, dispositivos_asistencia, cirugias_previas, padecimientos, nivel_dependencia)
SELECT TOP 5
    codigo,
    CASE ROW_NUMBER() OVER (ORDER BY codigo) % 4
        WHEN 1 THEN 'Independiente'
        WHEN 2 THEN 'Asistida'
        WHEN 3 THEN 'Limitada'
        ELSE 'Supervisada'
    END,
    CASE ROW_NUMBER() OVER (ORDER BY codigo) % 4
        WHEN 1 THEN 'Bastón'
        WHEN 2 THEN 'Andador'
        WHEN 3 THEN 'Silla de ruedas'
        ELSE 'Ninguno'
    END,
    CASE ROW_NUMBER() OVER (ORDER BY codigo) % 3
        WHEN 1 THEN 'Cataratas (2019)'
        WHEN 2 THEN 'Reemplazo cadera (2020)'
        ELSE 'Sin cirugías'
    END,
    CASE ROW_NUMBER() OVER (ORDER BY codigo) % 4
        WHEN 1 THEN 'Hipertensión, Diabetes'
        WHEN 2 THEN 'Artritis'
        WHEN 3 THEN 'Osteoporosis'
        ELSE 'Sin padecimientos'
    END,
    CASE ROW_NUMBER() OVER (ORDER BY codigo) % 3
        WHEN 1 THEN 'Independiente'
        WHEN 2 THEN 'Parcial'
        ELSE 'Total'
    END
FROM adulto_mayor;

PRINT '✅ Información adicional insertada: ' + CAST(@@ROWCOUNT AS VARCHAR(10));

-- ===============================================
-- VERIFICACIÓN FINAL
-- ===============================================

PRINT '📊 Verificación final:';

SELECT 
    'datos_generales' as Tabla,
    COUNT(*) as Total_Registros
FROM datos_generales WHERE activo = 1

UNION ALL

SELECT 
    'peso_altura' as Tabla,
    COUNT(*) as Total_Registros
FROM peso_altura WHERE activo = 1

UNION ALL

SELECT 
    'revision_diaria' as Tabla,
    COUNT(*) as Total_Registros
FROM revision_diaria WHERE activo = 1

UNION ALL

SELECT 
    'adicionales' as Tabla,
    COUNT(*) as Total_Registros
FROM adicionales WHERE activo = 1;

-- ===============================================
-- RESULTADO FINAL
-- ===============================================

PRINT '';
PRINT '🎉 ================================================';
PRINT '✅ SISTEMA MÉDICO CONFIGURADO COMPLETAMENTE';
PRINT '🎉 ================================================';
PRINT '';
PRINT '🚀 QUE HACER AHORA:';
PRINT '   1. Refresh tu navegador (F5)';
PRINT '   2. Ve a "Gestión Médica Integral"';
PRINT '   3. ¡Verás datos reales en el dashboard!';
PRINT '';
PRINT '📋 Datos disponibles:';
PRINT '   ✅ Dashboard con estadísticas';
PRINT '   ✅ Historial médico completo';
PRINT '   ✅ Revisiones diarias';
PRINT '   ✅ Consulta por cédula';
PRINT '   ✅ Datos generales médicos';
PRINT '';

GO