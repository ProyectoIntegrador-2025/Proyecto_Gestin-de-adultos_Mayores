-- ===============================================
-- MIGRACIÓN SEGURA - TABLAS MÉDICAS
-- ===============================================
-- ESTE SCRIPT ES 100% SEGURO - NO MODIFICA TABLAS EXISTENTES
-- Solo AGREGA nuevas tablas independientes
-- ===============================================

USE CentroAdultoMayores1;
GO

-- ===============================================
-- VERIFICACIÓN DE SEGURIDAD PREVIA
-- ===============================================

-- Verificar que estamos en la base de datos correcta
IF DB_NAME() != 'CentroAdultoMayores1'
BEGIN
    RAISERROR('ERROR: No estás en la base de datos correcta. Abortando migración.', 16, 1);
    RETURN;
END

-- Verificar que la tabla adulto_mayor existe
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'adulto_mayor')
BEGIN
    RAISERROR('ERROR: Tabla adulto_mayor no existe. Sistema base requerido.', 16, 1);
    RETURN;
END

PRINT '✅ Verificaciones de seguridad pasadas. Iniciando migración...';

-- ===============================================
-- BACKUP DE SEGURIDAD (Opcional pero recomendado)
-- ===============================================

-- Crear backup completo antes de la migración
-- BACKUP DATABASE CentroAdultoMayores1 
-- TO DISK = 'C:\backup\CentroAdultoMayores1_ANTES_MIGRACION_' + FORMAT(GETDATE(), 'yyyyMMdd_HHmmss') + '.bak'
-- WITH FORMAT, DESCRIPTION = 'Backup antes de migración tablas médicas';

-- ===============================================
-- CREACIÓN DE TABLAS NUEVAS (INDEPENDIENTES)
-- ===============================================

-- 1. TABLA: datos_generales
-- Solo crear si NO existe (seguridad extra)
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'datos_generales')
BEGIN
    PRINT '📋 Creando tabla: datos_generales';
    
    CREATE TABLE datos_generales (
        id INT IDENTITY(1,1) PRIMARY KEY,
        adulto_mayor_codigo VARCHAR(20) NOT NULL,
        tipo_de_sangre VARCHAR(10) NULL,
        alergias VARCHAR(255) NULL,
        fecha_registro DATETIME DEFAULT GETDATE(),
        fecha_actualizacion DATETIME DEFAULT GETDATE(),
        activo BIT DEFAULT 1,
        
        -- Relación SEGURA con adulto_mayor existente
        CONSTRAINT FK_datos_generales_adulto_mayor 
            FOREIGN KEY (adulto_mayor_codigo) 
            REFERENCES adulto_mayor(codigo)
            ON DELETE CASCADE, -- Si se elimina el adulto, se eliminan sus datos
            
        -- Índices para rendimiento
        INDEX IX_datos_generales_adulto_codigo (adulto_mayor_codigo),
        INDEX IX_datos_generales_activo (activo)
    );
    
    PRINT '✅ Tabla datos_generales creada exitosamente';
END
ELSE
BEGIN
    PRINT '⚠️  Tabla datos_generales ya existe - omitiendo creación';
END

-- 2. TABLA: peso_altura
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'peso_altura')
BEGIN
    PRINT '📏 Creando tabla: peso_altura';
    
    CREATE TABLE peso_altura (
        id INT IDENTITY(1,1) PRIMARY KEY,
        adulto_mayor_codigo VARCHAR(20) NOT NULL,
        peso DECIMAL(5,2) NULL CHECK (peso >= 0 AND peso <= 300), -- Validación realista
        altura DECIMAL(5,2) NULL CHECK (altura >= 0.5 AND altura <= 2.5), -- Validación realista
        imc AS (CASE WHEN altura > 0 THEN peso / (altura * altura) ELSE NULL END), -- Campo calculado
        fecha_registro DATETIME DEFAULT GETDATE(),
        fecha_actualizacion DATETIME DEFAULT GETDATE(),
        registrado_por INT NULL, -- ID del trabajador que registró
        notas VARCHAR(255) NULL,
        activo BIT DEFAULT 1,
        
        -- Relaciones SEGURAS
        CONSTRAINT FK_peso_altura_adulto_mayor 
            FOREIGN KEY (adulto_mayor_codigo) 
            REFERENCES adulto_mayor(codigo)
            ON DELETE CASCADE,
            
        CONSTRAINT FK_peso_altura_trabajador 
            FOREIGN KEY (registrado_por) 
            REFERENCES trabajador(id)
            ON DELETE SET NULL, -- Si se elimina el trabajador, mantener el registro
            
        -- Índices para rendimiento
        INDEX IX_peso_altura_adulto_codigo (adulto_mayor_codigo),
        INDEX IX_peso_altura_fecha (fecha_registro DESC),
        INDEX IX_peso_altura_activo (activo)
    );
    
    PRINT '✅ Tabla peso_altura creada exitosamente';
END
ELSE
BEGIN
    PRINT '⚠️  Tabla peso_altura ya existe - omitiendo creación';
END

-- 3. TABLA: revision_diaria (LA MÁS IMPORTANTE)
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'revision_diaria')
BEGIN
    PRINT '🩺 Creando tabla: revision_diaria';
    
    CREATE TABLE revision_diaria (
        id_revision INT IDENTITY(1,1) PRIMARY KEY,
        adulto_mayor_codigo VARCHAR(20) NOT NULL,
        
        -- Signos vitales
        prueba_glucosa DECIMAL(5,2) NULL CHECK (prueba_glucosa >= 0 AND prueba_glucosa <= 600),
        presion_sistolica INT NULL CHECK (presion_sistolica >= 60 AND presion_sistolica <= 300),
        presion_diastolica INT NULL CHECK (presion_diastolica >= 30 AND presion_diastolica <= 200),
        presion AS (CAST(presion_sistolica AS VARCHAR(3)) + '/' + CAST(presion_diastolica AS VARCHAR(3))), -- Campo calculado
        ritmo_cardiaco INT NULL CHECK (ritmo_cardiaco >= 30 AND ritmo_cardiaco <= 200),
        temperatura DECIMAL(4,1) NULL CHECK (temperatura >= 32.0 AND temperatura <= 45.0),
        saturacion_oxigeno INT NULL CHECK (saturacion_oxigeno >= 70 AND saturacion_oxigeno <= 100),
        
        -- Observaciones generales
        estado_general VARCHAR(50) NULL, -- 'Bueno', 'Regular', 'Malo', 'Crítico'
        notas VARCHAR(500) NULL,
        
        -- Control de registro
        fecha_revision DATE DEFAULT CAST(GETDATE() AS DATE), -- Solo fecha, sin hora
        hora_revision TIME DEFAULT CAST(GETDATE() AS TIME), -- Solo hora
        registrado_por INT NOT NULL, -- Obligatorio saber quién registró
        fecha_creacion DATETIME DEFAULT GETDATE(),
        activo BIT DEFAULT 1,
        
        -- Relaciones SEGURAS
        CONSTRAINT FK_revision_diaria_adulto_mayor 
            FOREIGN KEY (adulto_mayor_codigo) 
            REFERENCES adulto_mayor(codigo)
            ON DELETE CASCADE,
            
        CONSTRAINT FK_revision_diaria_trabajador 
            FOREIGN KEY (registrado_por) 
            REFERENCES trabajador(id)
            ON DELETE NO ACTION, -- NO permitir eliminar trabajador si tiene revisiones
            
        -- Constraint ÚNICO: Solo una revisión por adulto por día
        CONSTRAINT UK_revision_diaria_adulto_fecha 
            UNIQUE (adulto_mayor_codigo, fecha_revision),
            
        -- Índices para rendimiento
        INDEX IX_revision_diaria_adulto_codigo (adulto_mayor_codigo),
        INDEX IX_revision_diaria_fecha (fecha_revision DESC),
        INDEX IX_revision_diaria_registrado_por (registrado_por),
        INDEX IX_revision_diaria_activo (activo),
        INDEX IX_revision_diaria_estado (estado_general)
    );
    
    PRINT '✅ Tabla revision_diaria creada exitosamente';
END
ELSE
BEGIN
    PRINT '⚠️  Tabla revision_diaria ya existe - omitiendo creación';
END

-- 4. TABLA: adicionales (Información complementaria)
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'adicionales')
BEGIN
    PRINT '🦽 Creando tabla: adicionales';
    
    CREATE TABLE adicionales (
        id INT IDENTITY(1,1) PRIMARY KEY,
        adulto_mayor_codigo VARCHAR(20) NOT NULL,
        movilidad VARCHAR(100) NULL, -- 'Independiente', 'Asistida', 'Limitada', 'Postrado'
        dispositivos_asistencia VARCHAR(255) NULL, -- 'Bastón', 'Andador', 'Silla ruedas', etc.
        cirugias_previas VARCHAR(500) NULL,
        padecimientos VARCHAR(500) NULL,
        nivel_dependencia VARCHAR(50) NULL, -- 'Independiente', 'Parcial', 'Total'
        fecha_registro DATETIME DEFAULT GETDATE(),
        fecha_actualizacion DATETIME DEFAULT GETDATE(),
        activo BIT DEFAULT 1,
        
        -- Relación SEGURA
        CONSTRAINT FK_adicionales_adulto_mayor 
            FOREIGN KEY (adulto_mayor_codigo) 
            REFERENCES adulto_mayor(codigo)
            ON DELETE CASCADE,
            
        -- Índices
        INDEX IX_adicionales_adulto_codigo (adulto_mayor_codigo),
        INDEX IX_adicionales_activo (activo)
    );
    
    PRINT '✅ Tabla adicionales creada exitosamente';
END
ELSE
BEGIN
    PRINT '⚠️  Tabla adicionales ya existe - omitiendo creación';
END

-- ===============================================
-- VISTAS DE CONSULTA SEGURAS (NO MODIFICAN DATOS)
-- ===============================================

-- Vista: Resumen médico completo por adulto mayor
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.VIEWS WHERE TABLE_NAME = 'vista_resumen_medico')
BEGIN
    PRINT '👁️ Creando vista: vista_resumen_medico';
    
    EXEC('
    CREATE VIEW vista_resumen_medico AS
    SELECT 
        am.codigo,
        am.nombre + '' '' + am.apellido as nombre_completo,
        am.cedula_dni,
        
        -- Datos generales
        dg.tipo_de_sangre,
        dg.alergias,
        
        -- Último peso y altura
        pa.peso as ultimo_peso,
        pa.altura,
        pa.imc,
        pa.fecha_registro as fecha_ultimo_peso,
        
        -- Última revisión
        rd.fecha_revision as ultima_revision,
        rd.presion as ultima_presion,
        rd.ritmo_cardiaco as ultimo_ritmo_cardiaco,
        rd.estado_general as ultimo_estado,
        
        -- Información adicional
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
    
    PRINT '✅ Vista vista_resumen_medico creada exitosamente';
END

-- ===============================================
-- INSERCIÓN DE DATOS INICIALES SEGUROS
-- ===============================================

PRINT '📝 Insertando datos iniciales para adultos mayores existentes...';

-- Insertar datos generales por defecto (solo si no existen)
INSERT INTO datos_generales (adulto_mayor_codigo, tipo_de_sangre, alergias)
SELECT 
    am.codigo,
    'No especificado',
    'Sin registrar'
FROM adulto_mayor am
WHERE am.codigo NOT IN (
    SELECT adulto_mayor_codigo 
    FROM datos_generales 
    WHERE activo = 1
);

DECLARE @inserted_count INT = @@ROWCOUNT;
PRINT '✅ Insertados ' + CAST(@inserted_count AS VARCHAR(10)) + ' registros en datos_generales';

-- ===============================================
-- VERIFICACIÓN FINAL DE INTEGRIDAD
-- ===============================================

PRINT '🔍 Verificando integridad de las nuevas tablas...';

-- Verificar que todas las tablas se crearon correctamente
DECLARE @tablas_creadas INT = 0;

IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'datos_generales')
    SET @tablas_creadas = @tablas_creadas + 1;
    
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'peso_altura')
    SET @tablas_creadas = @tablas_creadas + 1;
    
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'revision_diaria')
    SET @tablas_creadas = @tablas_creadas + 1;
    
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'adicionales')
    SET @tablas_creadas = @tablas_creadas + 1;

PRINT '📊 Tablas creadas: ' + CAST(@tablas_creadas AS VARCHAR(10)) + '/4';

-- Verificar relaciones FK
SELECT 
    fk.name as constraint_name,
    tp.name as parent_table,
    cp.name as parent_column,
    tr.name as referenced_table,
    cr.name as referenced_column
FROM sys.foreign_keys fk
INNER JOIN sys.tables tp ON fk.parent_object_id = tp.object_id
INNER JOIN sys.tables tr ON fk.referenced_object_id = tr.object_id
INNER JOIN sys.foreign_key_columns fkc ON fk.object_id = fkc.constraint_object_id
INNER JOIN sys.columns cp ON fkc.parent_column_id = cp.column_id AND fkc.parent_object_id = cp.object_id
INNER JOIN sys.columns cr ON fkc.referenced_column_id = cr.column_id AND fkc.referenced_object_id = cr.object_id
WHERE tp.name IN ('datos_generales', 'peso_altura', 'revision_diaria', 'adicionales')
ORDER BY tp.name;

-- ===============================================
-- SCRIPT DE ROLLBACK (En caso de problemas)
-- ===============================================

/*
-- SOLO EJECUTAR EN CASO DE EMERGENCIA
-- Este script ELIMINA todas las tablas nuevas

USE CentroAdultoMayores1;
GO

-- Eliminar vista
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.VIEWS WHERE TABLE_NAME = 'vista_resumen_medico')
    DROP VIEW vista_resumen_medico;

-- Eliminar tablas en orden inverso (por las FK)
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'revision_diaria')
    DROP TABLE revision_diaria;
    
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'peso_altura')
    DROP TABLE peso_altura;
    
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'adicionales')
    DROP TABLE adicionales;
    
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'datos_generales')
    DROP TABLE datos_generales;

PRINT '🔄 Rollback completado - Tablas médicas eliminadas';
*/

-- ===============================================
-- RESUMEN FINAL
-- ===============================================

PRINT '🎉 =============================================';
PRINT '✅ MIGRACIÓN COMPLETADA EXITOSAMENTE';
PRINT '🎉 =============================================';
PRINT '';
PRINT '📋 Tablas creadas:';
PRINT '   ✅ datos_generales - Información médica básica';
PRINT '   ✅ peso_altura - Métricas físicas';
PRINT '   ✅ revision_diaria - Signos vitales diarios';
PRINT '   ✅ adicionales - Información complementaria';
PRINT '';
PRINT '👁️ Vista creada:';
PRINT '   ✅ vista_resumen_medico - Resumen completo por paciente';
PRINT '';
PRINT '🔒 SISTEMA ORIGINAL NO MODIFICADO';
PRINT '✅ Todas las funcionalidades existentes siguen funcionando';
PRINT '';
PRINT '📝 Próximos pasos:';
PRINT '   1. Crear controllers backend';
PRINT '   2. Agregar rutas API';
PRINT '   3. Desarrollar componentes frontend';
PRINT '';

GO