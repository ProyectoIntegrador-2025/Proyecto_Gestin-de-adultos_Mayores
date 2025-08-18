const { executeQuery } = require('../db/connection');

const contactosSimpleController = {
    // Versión simplificada para debug
    getContactosByAdultoSimple: async (req, res) => {
        try {
            console.log('🔍 VERSIÓN SIMPLE - Iniciando...');
            
            const { id_adulto } = req.params;
            console.log('✅ ID recibido:', id_adulto);
            
            // Respuesta hardcodeada primero para probar
            const responseHardcoded = {
                data: [
                    {
                        id_contacto: 1,
                        id_adulto_mayor: "AM003",
                        nombre_completo: "Test Contact",
                        parentesco: "Hijo",
                        telefono1: "123456789",
                        telefono2: "",
                        correo: "test@test.com",
                        es_emergencia: 0
                    }
                ],
                total: 1
            };
            
            console.log('✅ Enviando respuesta hardcoded:', responseHardcoded);
            res.status(200).json(responseHardcoded);
            
        } catch (error) {
            console.error('❌ Error en versión simple:', error);
            res.status(500).json({ 
                error: 'Error en versión simple',
                message: error.message 
            });
        }
    },
    
    // Versión que prueba solo la BD
    testDatabase: async (req, res) => {
        try {
            console.log('🔍 PROBANDO CONEXIÓN BD...');
            
            // Query muy simple
            const result = await executeQuery('SELECT 1 as test');
            console.log('✅ Query básica exitosa:', result);
            
            res.json({
                success: true,
                message: 'Base de datos funciona',
                result: result.recordset
            });
            
        } catch (error) {
            console.error('❌ Error de BD:', error);
            res.status(500).json({
                error: 'Error de base de datos',
                message: error.message,
                stack: error.stack
            });
        }
    }
};

module.exports = contactosSimpleController;