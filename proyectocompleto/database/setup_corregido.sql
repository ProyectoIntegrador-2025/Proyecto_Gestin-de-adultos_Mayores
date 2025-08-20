-- ===============================================
-- SETUP CORREGIDO - SISTEMA MÉDICO INTEGRAL
-- ===============================================
-- Script corregido que ejecuta paso a paso
-- ===============================================

USE CentroAdultoMayores1;
GO

PRINT '🚀 Iniciando setup del sistema médico (CORREGIDO)...';

-- ===============================================
-- PASO 1: ELIMINAR TABLAS SI EXISTEN (ROLLBACK SEGURO)
-- ===============================================

PRINT '🧹 Limpiando tablas existentes...';

-- Eliminar en orden correcto por dependencias
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'revision_diaria')
    DROP TABLE revision_diaria;

IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'peso_altura')
    DROP TABLE peso_altura;

IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'adicionales')
    DROP TABLE adicionales;

IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'datos_generales')
    DROP TABLE datos_generales;

IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.VIEWS WHERE TABLE_NAME = 'vista_resumen_medico')
    DROP VIEW vista_resumen_medico;

PRINT '✅ Limpieza completada';

-- ===============================================
-- PASO 2: CREAR TABLAS NUEVAS
-- ===============================================

PRINT '🗄️ Creando tablas médicas...';

-- 1. TABLA: datos_generales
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
        ON DELETE CASCADE
);

CREATE INDEX IX_datos_generales_adulto_codigo ON datos_generales(adulto_mayor_codigo);
CREATE INDEX IX_datos_generales_activo ON datos_generales(activo);

PRINT '✅ Tabla datos_generales creada';

-- 2. TABLA: peso_altura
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
        ON DELETE SET NULL
);

CREATE INDEX IX_peso_altura_adulto_codigo ON peso_altura(adulto_mayor_codigo);
CREATE INDEX IX_peso_altura_fecha ON peso_altura(fecha_registro DESC);
CREATE INDEX IX_peso_altura_activo ON peso_altura(activo);

PRINT '✅ Tabla peso_altura creada';

-- 3. TABLA: revision_diaria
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
        UNIQUE (adulto_mayor_codigo, fecha_revision)
);

CREATE INDEX IX_revision_diaria_adulto_codigo ON revision_diaria(adulto_mayor_codigo);
CREATE INDEX IX_revision_diaria_fecha ON revision_diaria(fecha_revision DESC);
CREATE INDEX IX_revision_diaria_registrado_por ON revision_diaria(registrado_por);
CREATE INDEX IX_revision_diaria_activo ON revision_diaria(activo);
CREATE INDEX IX_revision_diaria_estado ON revision_diaria(estado_general);

PRINT '✅ Tabla revision_diaria creada';

-- 4. TABLA: adicionales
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
        ON DELETE CASCADE
);

CREATE INDEX IX_adicionales_adulto_codigo ON adicionales(adulto_mayor_codigo);
CREATE INDEX IX_adicionales_activo ON adicionales(activo);

PRINT '✅ Tabla adicionales creada';

-- ===============================================
-- PASO 3: CREAR VISTA
-- ===============================================

CREATE VIEW vista_resumen_medico AS
SELECT 
    am.codigo,
    am.nombre + ' ' + am.apellido as nombre_completo,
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
LEFT JOIN adicionales ad ON am.codigo = ad.adulto_mayor_codigo AND ad.activo = 1;

PRINT '✅ Vista vista_resumen_medico creada';

-- ===============================================
-- PASO 4: VERIFICAR QUE TODO ESTÉ CREADO
-- ===============================================

PRINT '🔍 Verificando tablas creadas...';

SELECT 
    TABLE_NAME as 'Tabla_Creada'
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_NAME IN ('datos_generales', 'peso_altura', 'revision_diaria', 'adicionales')
ORDER BY TABLE_NAME;

-- ===============================================
-- PASO 5: INSERTAR DATOS DE PRUEBA
-- ===============================================

PRINT '🧪 Insertando datos de prueba...';

-- Verificar que hay adultos mayores y trabajadores
DECLARE @count_adultos INT = (SELECT COUNT(*) FROM adulto_mayor);
DECLARE @count_trabajadores INT = (SELECT COUNT(*) FROM trabajador);

IF @count_adultos = 0
BEGIN
    PRINT '❌ ERROR: No hay adultos mayores en la base de datos';
    RETURN;
END

IF @count_trabajadores = 0
BEGIN
    PRINT '❌ ERROR: No hay trabajadores en la base de datos';
    RETURN;
END

PRINT '✅ Verificación pasada. Adultos: ' + CAST(@count_adultos AS VARCHAR(10)) + ', Trabajadores: ' + CAST(@count_trabajadores AS VARCHAR(10));

-- INSERTAR DATOS GENERALES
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

-- INSERTAR PESO Y ALTURA
INSERT INTO peso_altura (adulto_mayor_codigo, peso, altura, notas, registrado_por, fecha_registro)
SELECT TOP 5
    am.codigo,
    65.5 + (ROW_NUMBER() OVER (ORDER BY am.codigo) * 3.2),
    1.60 + (ROW_NUMBER() OVER (ORDER BY am.codigo) * 0.05),
    'REGISTRO DE PRUEBA - Sistema médico integral',
    t.id,
    GETDATE()
FROM adulto_mayor am
CROSS JOIN (SELECT TOP 1 id FROM trabajador ORDER BY id) t;

PRINT '✅ Peso y altura insertados: ' + CAST(@@ROWCOUNT AS VARCHAR(10));

-- INSERTAR REVISIONES DIARIAS
DECLARE @fecha_hoy DATE = CAST(GETDATE() AS DATE);
DECLARE @trabajador_id INT = (SELECT TOP 1 id FROM trabajador ORDER BY id);

-- Insertar revisiones para hoy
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
    90 + (ROW_NUMBER() OVER (ORDER BY codigo) * 5),
    120 + (ROW_NUMBER() OVER (ORDER BY codigo) * 10),
    80 + (ROW_NUMBER() OVER (ORDER BY codigo) * 5),
    70 + (ROW_NUMBER() OVER (ORDER BY codigo) * 8),
    36.5 + (ROW_NUMBER() OVER (ORDER BY codigo) * 0.3),
    97 + (ROW_NUMBER() OVER (ORDER BY codigo) % 4),
    CASE ROW_NUMBER() OVER (ORDER BY codigo) % 4
        WHEN 1 THEN 'Excelente'
        WHEN 2 THEN 'Bueno'
        WHEN 3 THEN 'Regular'
        ELSE 'Requiere atención'
    END,
    'REVISIÓN DE PRUEBA - Signos vitales monitoreados correctamente.',
    @fecha_hoy,
    @trabajador_id
FROM adulto_mayor;

PRINT '✅ Revisiones diarias insertadas: ' + CAST(@@ROWCOUNT AS VARCHAR(10));

-- INSERTAR HISTORIAL MÉDICO (si existe la tabla)
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'historial_medico')
BEGIN
    INSERT INTO historial_medico (descripcion, tipo, fecha, adulto_mayor_codigo)
    SELECT TOP 5
        CASE ROW_NUMBER() OVER (ORDER BY codigo) % 3
            WHEN 1 THEN 'CONSULTA DE PRUEBA - Revisión médica general. Paciente estable.'
            WHEN 2 THEN 'DIAGNÓSTICO DE PRUEBA - Control de hipertensión. Medicación ajustada.'
            ELSE 'TRATAMIENTO DE PRUEBA - Fisioterapia para movilidad.'
        END,
        CASE ROW_NUMBER() OVER (ORDER BY codigo) % 3
            WHEN 1 THEN 'Consulta'
            WHEN 2 THEN 'Diagnóstico'
            ELSE 'Tratamiento'
        END,
        DATEADD(day, -(ROW_NUMBER() OVER (ORDER BY codigo)), GETDATE()),
        codigo
    FROM adulto_mayor;
    
    PRINT '✅ Historial médico insertado: ' + CAST(@@ROWCOUNT AS VARCHAR(10));
END
ELSE
BEGIN
    PRINT '⚠️ Tabla historial_medico no existe - omitiendo inserción';
END

-- INSERTAR INFORMACIÓN ADICIONAL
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

PRINT '📊 Conteo final de registros:';

SELECT 
    'datos_generales' as Tabla,
    COUNT(*) as Total_Registros
FROM datos_generales

UNION ALL

SELECT 
    'peso_altura' as Tabla,
    COUNT(*) as Total_Registros
FROM peso_altura

UNION ALL

SELECT 
    'revision_diaria' as Tabla,
    COUNT(*) as Total_Registros
FROM revision_diaria

UNION ALL

SELECT 
    'adicionales' as Tabla,
    COUNT(*) as Total_Registros
FROM adicionales;

-- ===============================================
-- MENSAJE FINAL
-- ===============================================

PRINT '';
PRINT '🎉 ================================================';
PRINT '✅ SISTEMA MÉDICO CONFIGURADO EXITOSAMENTE';
PRINT '🎉 ================================================';
PRINT '';
PRINT '🚀 SIGUIENTE PASO:';
PRINT '   1. Refresh tu navegador (F5)';
PRINT '   2. Ve a "Gestión Médica Integral"';
PRINT '   3. ¡Verás datos reales!';
PRINT '';

GO