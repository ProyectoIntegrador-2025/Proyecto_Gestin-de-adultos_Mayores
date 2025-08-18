const { executeQuery, initializeDatabase, closeConnection } = require('./backend/db/connection');

async function fixPermisos() {
    try {
        console.log('🔧 Iniciando corrección de permisos...');
        
        // Inicializar conexión
        await initializeDatabase();
        
        // Verificar usuario actual
        console.log('📋 Verificando usuario actual...');
        const currentUser = await executeQuery(
            "SELECT usuario, nombre, apellido, rol, activo FROM trabajador WHERE usuario = @username",
            { username: 'krisly.mayorga' }
        );
        
        if (currentUser.recordset.length > 0) {
            console.log('👤 Usuario encontrado:', currentUser.recordset[0]);
            
            // Actualizar rol a enfermeria
            console.log('⚡ Cambiando rol a "enfermeria"...');
            await executeQuery(
                "UPDATE trabajador SET rol = @rol WHERE usuario = @username",
                { 
                    rol: 'enfermeria',
                    username: 'krisly.mayorga' 
                }
            );
            
            // Verificar cambio
            const updatedUser = await executeQuery(
                "SELECT usuario, nombre, apellido, rol, activo FROM trabajador WHERE usuario = @username",
                { username: 'krisly.mayorga' }
            );
            
            console.log('✅ Usuario actualizado:', updatedUser.recordset[0]);
            console.log('🎉 ¡Permisos corregidos exitosamente!');
            console.log('📝 Instrucciones:');
            console.log('   1. Cierra sesión en la aplicación web');
            console.log('   2. Inicia sesión nuevamente con las mismas credenciales');
            console.log('   3. Ahora tendrás acceso a medicamentos y otras funciones');
            
        } else {
            console.log('❌ Usuario "krisly.mayorga" no encontrado en la base de datos');
            
            // Mostrar todos los usuarios disponibles
            const allUsers = await executeQuery("SELECT usuario, nombre, apellido, rol FROM trabajador WHERE activo = 1");
            console.log('👥 Usuarios disponibles:');
            allUsers.recordset.forEach(user => {
                console.log(`   - ${user.usuario} (${user.nombre} ${user.apellido}) - Rol: ${user.rol}`);
            });
        }
        
    } catch (error) {
        console.error('❌ Error al corregir permisos:', error.message);
    } finally {
        await closeConnection();
        process.exit(0);
    }
}

// Ejecutar el script
fixPermisos();