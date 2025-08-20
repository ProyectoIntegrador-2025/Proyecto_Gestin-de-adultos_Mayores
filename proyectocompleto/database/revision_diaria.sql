-- ===============================================
-- FIX REVISION_DIARIA TABLE STRUCTURE
-- ===============================================

USE CentroAdultoMayores1;
GO

PRINT '🔧 Actualizando estructura de la tabla revision_diaria...';

-- Mostrar estructura actual
SELECT 'ESTRUCTURA ACTUAL:' as info;
SELECT COLUMN_NAME, DATA_TYPE, IS_NULLABLE 
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'revision_diaria' 
ORDER BY ORDINAL_POSITION;

-- Agregar columnas faltantes que el controlador necesita
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'revision_diaria' AND COLUMN_NAME = 'adulto_mayor_codigo')
    ALTER TABLE revision_diaria ADD adulto_mayor_codigo VARCHAR(20);

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'revision_diaria' AND COLUMN_NAME = 'presion_sistolica')
    ALTER TABLE revision_diaria ADD presion_sistolica INT;

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'revision_diaria' AND COLUMN_NAME = 'presion_diastolica')
    ALTER TABLE revision_diaria ADD presion_diastolica INT;

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'revision_diaria' AND COLUMN_NAME = 'temperatura')
    ALTER TABLE revision_diaria ADD temperatura DECIMAL(4,1);

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'revision_diaria' AND COLUMN_NAME = 'saturacion_oxigeno')
    ALTER TABLE revision_diaria ADD saturacion_oxigeno INT;

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'revision_diaria' AND COLUMN_NAME = 'estado_general')
    ALTER TABLE revision_diaria ADD estado_general VARCHAR(50);

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'revision_diaria' AND COLUMN_NAME = 'fecha_revision')
    ALTER TABLE revision_diaria ADD fecha_revision DATE DEFAULT GETDATE();

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'revision_diaria' AND COLUMN_NAME = 'hora_revision')
    ALTER TABLE revision_diaria ADD hora_revision TIME DEFAULT CONVERT(TIME, GETDATE());

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'revision_diaria' AND COLUMN_NAME = 'fecha_creacion')
    ALTER TABLE revision_diaria ADD fecha_creacion DATETIME DEFAULT GETDATE();

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'revision_diaria' AND COLUMN_NAME = 'registrado_por')
    ALTER TABLE revision_diaria ADD registrado_por INT;

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'revision_diaria' AND COLUMN_NAME = 'activo')
    ALTER TABLE revision_diaria ADD activo BIT DEFAULT 1;

-- Agregar constraints y foreign keys
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS 
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY' 
    AND TABLE_NAME = 'revision_diaria' 
    AND CONSTRAINT_NAME = 'FK_revision_diaria_adulto_mayor')
BEGIN
    ALTER TABLE revision_diaria
    ADD CONSTRAINT FK_revision_diaria_adulto_mayor
    FOREIGN KEY (adulto_mayor_codigo) REFERENCES adulto_mayor(codigo);
END

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS 
    WHERE CONSTRAINT_TYPE = 'FOREIGN KEY' 
    AND TABLE_NAME = 'revision_diaria' 
    AND CONSTRAINT_NAME = 'FK_revision_diaria_trabajador')
BEGIN
    ALTER TABLE revision_diaria
    ADD CONSTRAINT FK_revision_diaria_trabajador
    FOREIGN KEY (registrado_por) REFERENCES trabajador(id);
END

-- Crear índices para mejorar performance
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_revision_diaria_adulto_fecha')
    CREATE INDEX IX_revision_diaria_adulto_fecha ON revision_diaria (adulto_mayor_codigo, fecha_revision);

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_revision_diaria_fecha')
    CREATE INDEX IX_revision_diaria_fecha ON revision_diaria (fecha_revision);

-- Mostrar estructura actualizada
SELECT 'ESTRUCTURA ACTUALIZADA:' as info;
SELECT COLUMN_NAME, DATA_TYPE, IS_NULLABLE 
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'revision_diaria' 
ORDER BY ORDINAL_POSITION;

PRINT '✅ Tabla revision_diaria actualizada correctamente';
PRINT '🚀 Los endpoints revision-diaria ahora funcionarán correctamente';