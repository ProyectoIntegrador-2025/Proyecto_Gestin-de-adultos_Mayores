-- ========================================
-- SCRIPT PARA INSERTAR DATOS DE PRUEBA EN CONTACTOS
-- Fecha: 16/08/2025
-- ========================================
-- Este script inserta datos de prueba en la tabla contacto
-- usando la estructura real de la base de datos
-- ========================================

USE [CentroAdultoMayores1]
GO

PRINT '📊 INSERTANDO DATOS DE PRUEBA EN CONTACTOS...'

-- Limpiar datos existentes
DELETE FROM [dbo].[contacto];

-- Insertar datos de ejemplo para AM001, AM002, AM003
INSERT INTO [dbo].[contacto] (
    [adulto_mayor_codigo], [cedula], [parentesco], [direccion], [dato]
) VALUES
-- Contactos para Ana García (AM001)
('AM001', '8001123456', 'Hija', 'Calle 123, Bogotá', '3001234567'),
('AM001', '8001654321', 'Hijo', 'Carrera 45, Medellín', '3007654321'),
('AM001', '8001987654', 'Hermana', 'Avenida 67, Cali', '3009876543'),

-- Contactos para José Martínez (AM002)
('AM002', '8002123456', 'Hijo', 'Calle 456, Bogotá', '3002345678'),
('AM002', '8002654321', 'Hija', 'Carrera 89, Medellín', '3008765432'),
('AM002', '8002987654', 'Nieta', 'Avenida 12, Cali', '3003456789'),

-- Contactos para Rosa López (AM003)
('AM003', '8003123456', 'Hija', 'Calle 789, Bogotá', '3003456789'),
('AM003', '8003654321', 'Hijo', 'Carrera 34, Medellín', '3009876543'),
('AM003', '8003987654', 'Nieta', 'Avenida 56, Cali', '3001111222'),
('AM003', '8003555666', 'Vecina', 'Calle 90, Bogotá', '3005555666');

PRINT '✅ Datos de prueba insertados correctamente'

-- Verificar datos insertados
DECLARE @total_contactos int = (SELECT COUNT(*) FROM contacto)
DECLARE @am001_contactos int = (SELECT COUNT(*) FROM contacto WHERE adulto_mayor_codigo = 'AM001')
DECLARE @am002_contactos int = (SELECT COUNT(*) FROM contacto WHERE adulto_mayor_codigo = 'AM002')
DECLARE @am003_contactos int = (SELECT COUNT(*) FROM contacto WHERE adulto_mayor_codigo = 'AM003')

PRINT ''
PRINT '📊 RESUMEN DE DATOS INSERTADOS:'
PRINT '   • Total contactos: ' + CAST(@total_contactos AS varchar(10))
PRINT '   • Contactos AM001: ' + CAST(@am001_contactos AS varchar(10))
PRINT '   • Contactos AM002: ' + CAST(@am002_contactos AS varchar(10))
PRINT '   • Contactos AM003: ' + CAST(@am003_contactos AS varchar(10))
PRINT ''
PRINT '✅ ENDPOINT /api/adultos/AM003/contactos LISTO PARA PROBAR'
PRINT ''

-- Mostrar datos de AM003 para verificación
SELECT 
    id_contacto,
    adulto_mayor_codigo,
    cedula,
    parentesco,
    direccion,
    dato
FROM contacto 
WHERE adulto_mayor_codigo = 'AM003'
ORDER BY parentesco;

GO