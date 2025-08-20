-- ===============================================
-- FIX PERMISSIONS V2 - REVISION DIARIA ENDPOINTS
-- ===============================================

USE CentroAdultoMayores1;
GO

PRINT '🔧 Actualizando permisos del sistema (v2)...';

-- Ver estructura actual de user_roles
SELECT 'TABLA user_roles:' as info;
SELECT * FROM user_roles ORDER BY role_id;

-- Actualizar permisos para roles existentes por ID numérico
-- Role ID 1 = Admin
UPDATE user_roles 
SET permissions = '["admin.full_access"]'
WHERE role_id = 1;

-- Role ID 2 = Enfermería  
UPDATE user_roles 
SET permissions = '["adultos_mayores.read", "adultos_mayores.create", "adultos_mayores.update"]'
WHERE role_id = 2;

-- Role ID 3 = Auxiliar
UPDATE user_roles 
SET permissions = '["adultos_mayores.read"]'
WHERE role_id = 3;

-- Role ID 4 = Médico
UPDATE user_roles 
SET permissions = '["admin.full_access", "adultos_mayores.read", "adultos_mayores.create", "adultos_mayores.update"]'
WHERE role_id = 4;

-- Role ID 5 = Fisioterapeuta
UPDATE user_roles 
SET permissions = '["adultos_mayores.read"]'
WHERE role_id = 5;

-- Role ID 6 = Consulta
UPDATE user_roles 
SET permissions = '["adultos_mayores.read"]'
WHERE role_id = 6;

-- Ver trabajadores y sus roles
SELECT 'TRABAJADORES ACTIVOS:' as info;
SELECT t.usuario, t.rol, t.roles_id, ur.role_name, ur.permissions 
FROM trabajador t 
LEFT JOIN user_roles ur ON t.roles_id = ur.role_id 
WHERE t.activo = 1;

PRINT '✅ Permisos actualizados correctamente para revision-diaria endpoints';