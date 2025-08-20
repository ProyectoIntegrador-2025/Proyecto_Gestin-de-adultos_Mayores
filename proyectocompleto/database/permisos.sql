-- ===============================================
-- FIX PERMISSIONS - REVISION DIARIA ENDPOINTS
-- ===============================================
-- Este script actualiza los permisos para que funcionen con el middleware

USE CentroAdultoMayores1;
GO

PRINT '🔧 Actualizando permisos del sistema...';

-- Verificar estructura actual
SELECT 'ESTRUCTURA ACTUAL user_roles:' as info;
SELECT role_id, role_name, permissions FROM user_roles;

-- Actualizar permisos con estructura JSON correcta
UPDATE user_roles 
SET permissions = '["admin.full_access", "admin.audit_logs", "admin.system_settings", "admin.user_management", "roles.read", "roles.create", "roles.update", "roles.delete", "roles.manage_permissions", "trabajadores.read", "trabajadores.create", "trabajadores.update", "trabajadores.delete", "adultos_mayores.read", "adultos_mayores.create", "adultos_mayores.update", "adultos_mayores.delete", "medicamentos.read", "medicamentos.create", "medicamentos.update", "medicamentos.delete", "pagos.read", "pagos.create", "pagos.update", "pagos.delete", "visitas.read", "visitas.create", "visitas.update", "visitas.delete"]'
WHERE role_id = 'admin';

UPDATE user_roles 
SET permissions = '["adultos_mayores.read", "adultos_mayores.create", "adultos_mayores.update", "medicamentos.read", "medicamentos.create", "medicamentos.update", "visitas.read", "visitas.create", "trabajadores.read"]'
WHERE role_id = 'enfermeria';

UPDATE user_roles 
SET permissions = '["adultos_mayores.read", "medicamentos.read", "visitas.read", "trabajadores.read"]'
WHERE role_id = 'consulta';

-- Crear roles adicionales si no existen
IF NOT EXISTS (SELECT * FROM user_roles WHERE role_id = 1)
BEGIN
    INSERT INTO user_roles (role_id, role_name, description, permissions, is_active)
    VALUES (1, 'Admin', 'Administrador del sistema', '["admin.full_access"]', 1);
END
ELSE
BEGIN
    UPDATE user_roles 
    SET permissions = '["admin.full_access"]' 
    WHERE role_id = 1;
END

IF NOT EXISTS (SELECT * FROM user_roles WHERE role_id = 2)
BEGIN
    INSERT INTO user_roles (role_id, role_name, description, permissions, is_active)
    VALUES (2, 'Consulta', 'Solo lectura', '["adultos_mayores.read"]', 1);
END
ELSE
BEGIN
    UPDATE user_roles 
    SET permissions = '["adultos_mayores.read"]' 
    WHERE role_id = 2;
END

IF NOT EXISTS (SELECT * FROM user_roles WHERE role_id = 4)
BEGIN
    INSERT INTO user_roles (role_id, role_name, description, permissions, is_active)
    VALUES (4, 'Enfermeria', 'Personal de enfermería', '["adultos_mayores.read", "adultos_mayores.create", "adultos_mayores.update"]', 1);
END
ELSE
BEGIN
    UPDATE user_roles 
    SET permissions = '["adultos_mayores.read", "adultos_mayores.create", "adultos_mayores.update"]' 
    WHERE role_id = 4;
END

-- Verificar actualización
SELECT 'ESTRUCTURA ACTUALIZADA:' as info;
SELECT role_id, role_name, permissions FROM user_roles;

-- Verificar trabajadores y sus roles
SELECT 'TRABAJADORES Y SUS ROLES:' as info;
SELECT t.usuario, t.rol, t.roles_id, ur.permissions 
FROM trabajador t 
LEFT JOIN user_roles ur ON t.roles_id = ur.role_id 
WHERE t.activo = 1;

PRINT '✅ Permisos actualizados correctamente';
PRINT '🚀 Los usuarios admin ahora tienen acceso completo a revision-diaria';