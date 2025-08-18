// Script de depuración para probar conexión y queries
const { executeQuery } = require('./backend/db/connection');

async function testDatabase() {
    console.log('🧪 INICIANDO PRUEBAS DE BASE DE DATOS...');
    
    try {
        // Prueba 1: Conexión básica
        console.log('\n1️⃣ Probando conexión básica...');
        const basicQuery = 'SELECT 1 as test';
        const basicResult = await executeQuery(basicQuery);
        console.log('✅ Conexión básica OK:', basicResult.recordset);
        
        // Prueba 2: Verificar que existe la tabla contacto
        console.log('\n2️⃣ Verificando tabla contacto...');
        const tableQuery = `
            SELECT TABLE_NAME 
            FROM INFORMATION_SCHEMA.TABLES 
            WHERE TABLE_NAME = 'contacto'
        `;
        const tableResult = await executeQuery(tableQuery);
        console.log('✅ Tabla contacto existe:', tableResult.recordset.length > 0);
        
        // Prueba 3: Verificar columnas de la tabla contacto
        console.log('\n3️⃣ Verificando columnas de tabla contacto...');
        const columnsQuery = `
            SELECT COLUMN_NAME, DATA_TYPE 
            FROM INFORMATION_SCHEMA.COLUMNS 
            WHERE TABLE_NAME = 'contacto'
            ORDER BY ORDINAL_POSITION
        `;
        const columnsResult = await executeQuery(columnsQuery);
        console.log('✅ Columnas encontradas:');
        columnsResult.recordset.forEach(col => {
            console.log(`   - ${col.COLUMN_NAME} (${col.DATA_TYPE})`);
        });
        
        // Prueba 4: Contar registros totales
        console.log('\n4️⃣ Contando registros en contacto...');
        const countQuery = 'SELECT COUNT(*) as total FROM contacto';
        const countResult = await executeQuery(countQuery);
        console.log('✅ Total registros:', countResult.recordset[0].total);
        
        // Prueba 5: Buscar registros específicos para AM003
        console.log('\n5️⃣ Buscando registros para AM003...');
        const am003Query = `
            SELECT * FROM contacto 
            WHERE adulto_mayor_codigo = 'AM003'
        `;
        const am003Result = await executeQuery(am003Query);
        console.log('✅ Registros para AM003:', am003Result.recordset.length);
        
        if (am003Result.recordset.length > 0) {
            console.log('✅ Primer registro AM003:');
            console.log(am003Result.recordset[0]);
        }
        
        // Prueba 6: Simular la query del controlador
        console.log('\n6️⃣ Simulando query del controlador...');
        const controllerQuery = `
            SELECT 
                c.id_contacto,
                c.adulto_mayor_codigo as id_adulto_mayor,
                c.cedula as nombre_completo,
                c.parentesco,
                c.dato as telefono1,
                '' as telefono2,
                c.direccion as correo,
                0 as es_emergencia
            FROM contacto c 
            WHERE c.adulto_mayor_codigo = @id_adulto
            ORDER BY c.parentesco ASC, c.cedula ASC
        `;
        
        const controllerResult = await executeQuery(controllerQuery, { id_adulto: 'AM003' });
        console.log('✅ Query del controlador ejecutada exitosamente');
        console.log('✅ Resultados:', controllerResult.recordset.length);
        
        if (controllerResult.recordset.length > 0) {
            console.log('✅ Primer resultado:');
            console.log(controllerResult.recordset[0]);
        }
        
        console.log('\n🎉 TODAS LAS PRUEBAS COMPLETADAS EXITOSAMENTE');
        
    } catch (error) {
        console.error('\n❌ ERROR EN PRUEBAS:', error);
        console.error('❌ Error message:', error.message);
        console.error('❌ Error stack:', error.stack);
    }
    
    process.exit(0);
}

testDatabase();