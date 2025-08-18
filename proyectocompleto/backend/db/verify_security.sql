-- Verificación de configuración de seguridad
-- Centro de Adultos Mayores - Base de datos: CentroAdultoMayores1

USE CentroAdultoMayores1;
GO

PRINT 'Verificando configuración de seguridad...';
PRINT 'Fecha: ' + CONVERT(VARCHAR, GETDATE(), 120);

-- 1. VERIFICAR LOGINS EN EL SERVIDOR

PRINT '';
PRINT '1. VERIFICANDO LOGINS EN EL SERVIDOR...';

USE master;
GO

SELECT 
    'SERVER LOGINS' as 'Categoría',
    name as 'Nombre', 
    type_desc as 'Tipo',
    is_disabled as 'Deshabilitado',
    create_date as 'Fecha Creación',
    modify_date as 'Fecha Modificación'
FROM sys.server_principals 
WHERE name IN ('user_admin', 'user_enfermeria', 'user_consulta')
ORDER BY name;

-- 2. VERIFICAR USUARIOS EN LA BASE DE DATOS

USE CentroAdultoMayores1;
GO

PRINT '';
PRINT '2. VERIFICANDO USUARIOS EN LA BASE DE DATOS...';

SELECT 
    'DATABASE USERS' as 'Categoría',
    name as 'Nombre', 
    type_desc as 'Tipo',
    create_date as 'Fecha Creación',
    modify_date as 'Fecha Modificación'
FROM sys.database_principals 
WHERE name IN ('user_admin', 'user_enfermeria', 'user_consulta')
ORDER BY name;

-- 3. VERIFICAR ROLES PERSONALIZADOS

PRINT '';
PRINT '3. VERIFICANDO ROLES PERSONALIZADOS...';

SELECT 
    'CUSTOM ROLES' as 'Categoría',
    name as 'Nombre del Rol',
    type_desc as 'Tipo',
    create_date as 'Fecha Creación'
FROM sys.database_principals 
WHERE name LIKE 'rol_%'
ORDER BY name;

-- 4. VERIFICAR MEMBRESÍAS DE ROLES

PRINT '';
PRINT '4. VERIFICANDO MEMBRESÍAS DE ROLES...';

SELECT 
    'ROLE MEMBERSHIPS' as 'Categoría',
    r.name as 'Rol',
    m.name as 'Miembro',
    'Activo' as 'Estado'
FROM sys.database_role_members rm
    JOIN sys.database_principals r ON rm.role_principal_id = r.principal_id
    JOIN sys.database_principals m ON rm.member_principal_id = m.principal_id
WHERE (r.name LIKE 'rol_%' OR r.name = 'db_owner')
    AND m.name IN ('user_admin', 'user_enfermeria', 'user_consulta')
ORDER BY r.name, m.name;

-- 5. VERIFICAR PERMISOS POR ROL

PRINT '';
PRINT '5. VERIFICANDO PERMISOS POR ROL...';

-- Permisos del rol_admin
SELECT 
    'PERMISOS ROL_ADMIN' as 'Categoría',
    permission_name as 'Permiso',
    state_desc as 'Estado',
    ISNULL(object_name(major_id), 'DATABASE') as 'Objeto'
FROM sys.database_permissions p
    JOIN sys.database_principals pr ON p.grantee_principal_id = pr.principal_id
WHERE pr.name = 'rol_admin'
ORDER BY permission_name;

-- Permisos del rol_enfermeria
SELECT 
    'PERMISOS ROL_ENFERMERIA' as 'Categoría',
    permission_name as 'Permiso',
    state_desc as 'Estado',
    ISNULL(object_name(major_id), 'DATABASE') as 'Objeto'
FROM sys.database_permissions p
    JOIN sys.database_principals pr ON p.grantee_principal_id = pr.principal_id
WHERE pr.name = 'rol_enfermeria'
ORDER BY permission_name;

-- Permisos del rol_consulta
SELECT 
    'PERMISOS ROL_CONSULTA' as 'Categoría',
    permission_name as 'Permiso',
    state_desc as 'Estado',
    ISNULL(object_name(major_id), 'DATABASE') as 'Objeto'
FROM sys.database_permissions p
    JOIN sys.database_principals pr ON p.grantee_principal_id = pr.principal_id
WHERE pr.name = 'rol_consulta'
ORDER BY permission_name;

-- 6. VERIFICAR TABLAS EXISTENTES

PRINT '';
PRINT '6. VERIFICANDO TABLAS EXISTENTES...';

SELECT 
    'DATABASE TABLES' as 'Categoría',
    TABLE_NAME as 'Nombre de Tabla',
    TABLE_TYPE as 'Tipo',
    'Activa' as 'Estado'
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

-- 7. PRUEBA DE CONEXIÓN (SIMULADA)

PRINT '';
PRINT '7. INFORMACIÓN DE CONEXIÓN...';

SELECT 
    'CONNECTION INFO' as 'Categoría',
    'CentroAdultoMayores1' as 'Base de Datos',
    USER_NAME() as 'Usuario Actual',
    SYSTEM_USER as 'Usuario del Sistema',
    DB_NAME() as 'BD Actual',
    @@SERVERNAME as 'Servidor'

-- 8. RESUMEN DE SEGURIDAD

PRINT '';
PRINT '8. RESUMEN DE CONFIGURACIÓN DE SEGURIDAD...';

DECLARE @AdminExists BIT = 0;
DECLARE @EnfermeriaExists BIT = 0;
DECLARE @ConsultaExists BIT = 0;
DECLARE @RolesExist INT = 0;

-- Verificar usuarios
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'user_admin')
    SET @AdminExists = 1;

IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'user_enfermeria')
    SET @EnfermeriaExists = 1;

IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'user_consulta')
    SET @ConsultaExists = 1;

-- Contar roles
SELECT @RolesExist = COUNT(*) 
FROM sys.database_principals 
WHERE name LIKE 'rol_%';

-- Mostrar resumen
SELECT 
    'RESUMEN SEGURIDAD' as 'Categoría',
    CASE WHEN @AdminExists = 1 THEN '✅ Configurado' ELSE '❌ Faltante' END as 'Usuario Admin',
    CASE WHEN @EnfermeriaExists = 1 THEN '✅ Configurado' ELSE '❌ Faltante' END as 'Usuario Enfermería',
    CASE WHEN @ConsultaExists = 1 THEN '✅ Configurado' ELSE '❌ Faltante' END as 'Usuario Consulta',
    CASE WHEN @RolesExist >= 4 THEN '✅ Completos (' + CAST(@RolesExist as VARCHAR) + ')' 
         ELSE '⚠️ Incompletos (' + CAST(@RolesExist as VARCHAR) + ')' END as 'Roles Personalizados';

PRINT '';
PRINT '============================================';
PRINT 'VERIFICACIÓN DE SEGURIDAD COMPLETADA';
PRINT 'Base de datos: CentroAdultoMayores1';
PRINT 'Fecha: ' + CONVERT(VARCHAR, GETDATE(), 120);
PRINT '============================================';
