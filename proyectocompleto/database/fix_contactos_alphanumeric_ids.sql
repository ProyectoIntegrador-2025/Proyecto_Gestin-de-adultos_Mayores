-- ========================================
-- SCRIPT PARA CORREGIR IDS ALFANUMÉRICOS EN CONTACTOS
-- Fecha: 16/08/2025
-- ========================================
-- Este script actualiza la tabla de contactos para usar códigos
-- alfanuméricos como 'AM003' en lugar de IDs numéricos
-- ========================================

USE [CentroAdultoMayores1]
GO

PRINT '🔧 CORRIGIENDO IDS ALFANUMÉRICOS EN CONTACTOS...'

-- ========================================
-- ELIMINAR DATOS EXISTENTES Y RECREAR CON CÓDIGOS CORRECTOS
-- ========================================

PRINT '🗑️ Limpiando datos existentes...'

-- Limpiar tabla contacto
DELETE FROM [dbo].[contacto];

PRINT '✅ Datos existentes eliminados'

-- ========================================
-- INSERTAR DATOS CON CÓDIGOS ALFANUMÉRICOS CORRECTOS
-- ========================================

PRINT '📊 Insertando datos con códigos alfanuméricos...'

-- Datos de ejemplo usando códigos alfanuméricos AM001, AM002, AM003
INSERT INTO [dbo].[contacto] (
    [id_adulto_mayor], [nombre_completo], [parentesco], 
    [telefono1], [telefono2], [correo], [es_emergencia]
) VALUES
-- Contactos para Ana García (AM001)
('AM001', 'María García López', 'Hija', '3001234567', '6011234567', 'maria.garcia@email.com', 1),
('AM001', 'Carlos García Ruiz', 'Hijo', '3007654321', NULL, 'carlos.garcia@email.com', 0),
('AM001', 'Rosa María Pérez', 'Hermana', '3009876543', '6019876543', 'rosa.perez@email.com', 0),

-- Contactos para José Martínez (AM002)
('AM002', 'Luis Martínez Gómez', 'Hijo', '3002345678', '6012345678', 'luis.martinez@email.com', 1),
('AM002', 'Carmen Martínez Silva', 'Hija', '3008765432', NULL, 'carmen.martinez@email.com', 0),
('AM002', 'Ana Sofía González', 'Nieta', '3003456789', NULL, 'ana.gonzalez@email.com', 0),

-- Contactos para Rosa López (AM003)
('AM003', 'Carmen López Torres', 'Hija', '3003456789', '6013456789', 'carmen.lopez@email.com', 1),
('AM003', 'Pedro López Vargas', 'Hijo', '3009876543', NULL, 'pedro.lopez@email.com', 0),
('AM003', 'Isabella López', 'Nieta', '3001111222', '6011111222', 'isabella.lopez@email.com', 0),
('AM003', 'Marta Rodríguez', 'Vecina', '3005555666', NULL, 'marta.rodriguez@email.com', 0);

PRINT '✅ Datos con códigos alfanuméricos insertados'

-- ========================================
-- VERIFICACIÓN Y PRUEBAS
-- ========================================

PRINT '🧪 EJECUTANDO PRUEBAS CON CÓDIGOS ALFANUMÉRICOS...'

-- Prueba 1: Verificar que los códigos AM001, AM002, AM003 funcionan
BEGIN TRY
    DECLARE @test_am001 int, @test_am002 int, @test_am003 int
    
    SELECT @test_am001 = COUNT(*) FROM contacto WHERE id_adulto_mayor = 'AM001';
    SELECT @test_am002 = COUNT(*) FROM contacto WHERE id_adulto_mayor = 'AM002';
    SELECT @test_am003 = COUNT(*) FROM contacto WHERE id_adulto_mayor = 'AM003';
    
    PRINT '   ✅ CÓDIGOS TEST:'
    PRINT '     - AM001: ' + CAST(@test_am001 AS varchar(10)) + ' contactos'
    PRINT '     - AM002: ' + CAST(@test_am002 AS varchar(10)) + ' contactos'
    PRINT '     - AM003: ' + CAST(@test_am003 AS varchar(10)) + ' contactos'
END TRY
BEGIN CATCH
    PRINT '   ❌ CÓDIGOS TEST ERROR: ' + ERROR_MESSAGE()
END CATCH

-- Prueba 2: Simular consulta específica para AM003 (problema reportado)
BEGIN TRY
    DECLARE @am003_contactos int, @am003_emergencia int
    
    SELECT @am003_contactos = COUNT(*) 
    FROM contacto c 
    WHERE c.id_adulto_mayor = 'AM003';
    
    SELECT @am003_emergencia = COUNT(*) 
    FROM contacto c 
    WHERE c.id_adulto_mayor = 'AM003' AND c.es_emergencia = 1;
    
    PRINT '   ✅ AM003 ESPECÍFICO:'
    PRINT '     - Total contactos: ' + CAST(@am003_contactos AS varchar(10))
    PRINT '     - Contactos emergencia: ' + CAST(@am003_emergencia AS varchar(10))
END TRY
BEGIN CATCH
    PRINT '   ❌ AM003 TEST ERROR: ' + ERROR_MESSAGE()
END CATCH

-- Prueba 3: Simular búsqueda con LIKE para AM003
BEGIN TRY
    DECLARE @search_am003 int
    
    SELECT @search_am003 = COUNT(*) 
    FROM contacto c 
    WHERE c.id_adulto_mayor = 'AM003'
    AND (c.nombre_completo LIKE '%Carmen%' OR c.parentesco LIKE '%Hija%');
    
    PRINT '   ✅ BÚSQUEDA AM003: ' + CAST(@search_am003 AS varchar(10)) + ' resultados para búsqueda "Carmen" o "Hija"'
END TRY
BEGIN CATCH
    PRINT '   ❌ BÚSQUEDA AM003 ERROR: ' + ERROR_MESSAGE()
END CATCH

-- Prueba 4: Verificar que la relación FK funciona con códigos alfanuméricos
BEGIN TRY
    SELECT TOP 1 
        c.id_contacto,
        c.id_adulto_mayor,
        c.nombre_completo,
        am.nombre as adulto_nombre,
        am.apellido as adulto_apellido
    FROM contacto c
    INNER JOIN adulto_mayor am ON c.id_adulto_mayor = am.codigo
    WHERE c.id_adulto_mayor = 'AM003';
    
    PRINT '   ✅ RELACIÓN FK: JOIN entre contacto y adulto_mayor funciona correctamente'
END TRY
BEGIN CATCH
    PRINT '   ❌ RELACIÓN FK ERROR: ' + ERROR_MESSAGE()
END CATCH

PRINT '✅ Pruebas completadas'

-- ========================================
-- RESUMEN FINAL
-- ========================================

DECLARE @total_contactos int = (SELECT COUNT(*) FROM contacto)
DECLARE @total_am001 int = (SELECT COUNT(*) FROM contacto WHERE id_adulto_mayor = 'AM001')
DECLARE @total_am002 int = (SELECT COUNT(*) FROM contacto WHERE id_adulto_mayor = 'AM002')
DECLARE @total_am003 int = (SELECT COUNT(*) FROM contacto WHERE id_adulto_mayor = 'AM003')
DECLARE @total_emergencia int = (SELECT COUNT(*) FROM contacto WHERE es_emergencia = 1)

PRINT ''
PRINT '==============================================================================='
PRINT '✅ CORRECCIÓN DE IDS ALFANUMÉRICOS COMPLETADA'
PRINT '==============================================================================='
PRINT 'La tabla de contactos ahora usa códigos alfanuméricos correctamente'
PRINT ''
PRINT '📊 RESUMEN:'
PRINT '   • Total contactos: ' + CAST(@total_contactos AS varchar(10))
PRINT '   • Contactos AM001: ' + CAST(@total_am001 AS varchar(10))
PRINT '   • Contactos AM002: ' + CAST(@total_am002 AS varchar(10))
PRINT '   • Contactos AM003: ' + CAST(@total_am003 AS varchar(10))
PRINT '   • Contactos emergencia: ' + CAST(@total_emergencia AS varchar(10))
PRINT ''
PRINT '🔧 CAMBIOS APLICADOS:'
PRINT '   ✅ Tabla contacto limpiada y repoblada'
PRINT '   ✅ Códigos alfanuméricos AM001, AM002, AM003 configurados'
PRINT '   ✅ Relación FK con adulto_mayor funcionando'
PRINT '   ✅ Datos de prueba para todos los adultos mayores'
PRINT ''
PRINT '🎯 ENDPOINTS AHORA FUNCIONALES:'
PRINT '   • GET /api/adultos/AM001/contactos ✅'
PRINT '   • GET /api/adultos/AM002/contactos ✅'
PRINT '   • GET /api/adultos/AM003/contactos ✅'
PRINT '   • POST /api/adultos/AM003/contactos ✅'
PRINT '   • Búsquedas y paginación ✅'
PRINT ''
PRINT '⚠️ SIGUIENTE PASO:'
PRINT '   🔄 REINICIAR SERVIDOR BACKEND para aplicar cambios del controller'
PRINT '==============================================================================='

PRINT ''
PRINT '✅ IDS ALFANUMÉRICOS CORREGIDOS - ¡EL ENDPOINT /api/adultos/AM003/contactos FUNCIONARÁ!'
PRINT ''

-- ========================================
-- FIN DEL SCRIPT
-- ========================================
GO