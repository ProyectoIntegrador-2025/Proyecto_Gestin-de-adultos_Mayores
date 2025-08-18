-- Script para crear la tabla de imágenes
-- Ejecutar en SQL Server Management Studio o similar

USE CentroAdultoMayores1;
GO

-- Crear tabla para almacenar imágenes
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='imagenes' AND xtype='U')
BEGIN
    CREATE TABLE imagenes (
        id INT IDENTITY(1,1) PRIMARY KEY,
        nombre NVARCHAR(100) NOT NULL,
        descripcion NVARCHAR(255) NULL,
        imagen NTEXT NOT NULL, -- Almacena la imagen en Base64
        mime NVARCHAR(50) NOT NULL, -- Tipo MIME (image/jpeg, image/png, etc.)
        fecha_creacion DATETIME2 DEFAULT GETDATE(),
        fecha_actualizacion DATETIME2 DEFAULT GETDATE()
    );
    
    PRINT 'Tabla "imagenes" creada exitosamente';
END
ELSE
BEGIN
    PRINT 'La tabla "imagenes" ya existe';
END

-- Crear índices para optimizar consultas
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='IX_imagenes_nombre')
BEGIN
    CREATE INDEX IX_imagenes_nombre ON imagenes (nombre);
    PRINT 'Índice IX_imagenes_nombre creado';
END

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='IX_imagenes_fecha_creacion')
BEGIN
    CREATE INDEX IX_imagenes_fecha_creacion ON imagenes (fecha_creacion DESC);
    PRINT 'Índice IX_imagenes_fecha_creacion creado';
END

-- Agregar trigger para actualizar fecha_actualizacion
IF NOT EXISTS (SELECT * FROM sys.triggers WHERE name='tr_imagenes_update')
BEGIN
    EXEC('
    CREATE TRIGGER tr_imagenes_update
    ON imagenes
    AFTER UPDATE
    AS
    BEGIN
        UPDATE imagenes 
        SET fecha_actualizacion = GETDATE()
        WHERE id IN (SELECT DISTINCT id FROM inserted)
    END
    ');
    PRINT 'Trigger tr_imagenes_update creado';
END

PRINT 'Script completado. La tabla imagenes está lista para usar.';
GO
