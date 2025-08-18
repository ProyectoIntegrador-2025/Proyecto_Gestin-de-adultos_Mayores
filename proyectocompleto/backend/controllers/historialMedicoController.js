const { executeQuery } = require('../db/connection');

const historialMedicoController = {
    // Obtener todo el historial médico
    getAll: async (req, res) => {
        try {
            const query = 'SELECT * FROM historial_medico ORDER BY fecha DESC';
            const result = await executeQuery(query);
            res.json({ success: true, data: result.recordset });
        } catch (error) {
            console.error('Error obteniendo historial médico:', error);
            res.status(500).json({ success: false, message: 'Error obteniendo historial médico' });
        }
    },
    
    // Obtener historial por cédula (para consulta del paciente)
    getByCedula: async (req, res) => {
        try {
            const { cedula } = req.params;
            
            if (!cedula) {
                return res.status(400).json({ 
                    success: false, 
                    message: 'Número de cédula es requerido' 
                });
            }

            // Buscar el adulto mayor por cédula
            const adultoQuery = `
                SELECT 
                    codigo,
                    cedula_dni,
                    nombre + ' ' + apellido as nombre_completo,
                    nombre,
                    apellido,
                    fecha_de_nacimiento,
                    sexo,
                    nacionalidad
                FROM adulto_mayor 
                WHERE cedula_dni = @cedula
            `;
            const adultoResult = await executeQuery(adultoQuery, { cedula });

            if (adultoResult.recordset.length === 0) {
                return res.status(404).json({ 
                    success: false, 
                    message: 'No se encontró información para la cédula proporcionada' 
                });
            }

            const adultoMayor = adultoResult.recordset[0];

            // Obtener el historial médico del adulto mayor
            const historialQuery = `
                SELECT 
                    h.id_historial,
                    h.descripcion,
                    h.tipo,
                    h.fecha,
                    h.adulto_mayor_codigo
                FROM historial_medico h
                WHERE h.adulto_mayor_codigo = @codigo_adulto
                ORDER BY h.fecha DESC
            `;
            const historialResult = await executeQuery(historialQuery, { 
                codigo_adulto: adultoMayor.codigo 
            });

            // También obtener medicamentos como parte del historial
            const medicamentosQuery = `
                SELECT 
                    m.nombre_del_medicamento,
                    m.dosis,
                    m.frecuencia,
                    m.fecha_de_inicio,
                    m.fecha_fin,
                    m.medico_prescriptor,
                    m.notas
                FROM medicamento m
                WHERE m.adulto_mayor_codigo = @codigo_adulto
                ORDER BY m.fecha_de_inicio DESC
            `;
            const medicamentosResult = await executeQuery(medicamentosQuery, { 
                codigo_adulto: adultoMayor.codigo 
            });

            // Combinar historial médico y medicamentos en un solo array
            const historialCompleto = [
                ...historialResult.recordset,
                ...medicamentosResult.recordset.map(med => ({
                    descripcion: `Medicamento: ${med.nombre_del_medicamento} - Dosis: ${med.dosis} - Frecuencia: ${med.frecuencia}${med.medico_prescriptor ? ` - Prescrito por: ${med.medico_prescriptor}` : ''}`,
                    tipo: 'Medicamento',
                    fecha: med.fecha_de_inicio
                }))
            ].sort((a, b) => new Date(b.fecha) - new Date(a.fecha));

            res.json({ 
                success: true, 
                data: {
                    adultoMayor: adultoMayor,
                    historial: historialCompleto
                },
                message: 'Historial médico obtenido exitosamente'
            });
        } catch (error) {
            console.error('Error obteniendo historial por cédula:', error);
            res.status(500).json({ 
                success: false, 
                message: 'Error obteniendo historial médico' 
            });
        }
    },
    // Obtener historial por adulto mayor
    getByAdulto: async (req, res) => {
        try {
            const { codigo_adulto } = req.params;
            const query = 'SELECT * FROM historial_medico WHERE adulto_mayor_codigo = @codigo_adulto ORDER BY fecha DESC';
            const result = await executeQuery(query, { codigo_adulto });
            res.json({ success: true, data: result.recordset });
        } catch (error) {
            console.error('Error obteniendo historial por adulto:', error);
            res.status(500).json({ success: false, message: 'Error obteniendo historial del adulto mayor' });
        }
    },
    // Crear registro
    create: async (req, res) => {
        try {
            const { descripcion, tipo, fecha, adulto_mayor_codigo } = req.body;
            // Validaciones avanzadas para historial médico
            if (!descripcion || typeof descripcion !== 'string' || descripcion.length < 5 || descripcion.length > 255) {
                return res.status(400).json({ success: false, message: 'La descripción debe tener entre 5 y 255 caracteres' });
            }
            if (!fecha || !/^\d{4}-\d{2}-\d{2}$/.test(fecha)) {
                return res.status(400).json({ success: false, message: 'La fecha debe tener formato YYYY-MM-DD' });
            }
            // Validar que no exista un registro duplicado para el mismo adulto, descripción y fecha
            const checkHistorialQuery = `SELECT id_historial FROM historial_medico WHERE adulto_mayor_codigo = @adulto_mayor_codigo AND descripcion = @descripcion AND fecha = @fecha`;
            const checkHistorialResult = await executeQuery(checkHistorialQuery, { adulto_mayor_codigo, descripcion, fecha });
            if (checkHistorialResult.recordset.length > 0) {
                return res.status(409).json({ success: false, message: 'Ya existe un registro médico con la misma descripción y fecha para este adulto mayor' });
            }
            const insertQuery = `INSERT INTO historial_medico (descripcion, tipo, fecha, adulto_mayor_codigo) OUTPUT INSERTED.id_historial VALUES (@descripcion, @tipo, @fecha, @adulto_mayor_codigo)`;
            const result = await executeQuery(insertQuery, { descripcion, tipo, fecha, adulto_mayor_codigo });
            res.status(201).json({ success: true, data: { id: result.recordset[0].id_historial } });
        } catch (error) {
            console.error('Error creando historial:', error);
            res.status(500).json({ success: false, message: 'Error creando historial médico' });
        }
    },
    // Actualizar registro
    update: async (req, res) => {
        try {
            const { id } = req.params;
            const { descripcion, tipo, fecha } = req.body;
            const updateQuery = `UPDATE historial_medico SET descripcion = @descripcion, tipo = @tipo, fecha = @fecha WHERE id_historial = @id`;
            await executeQuery(updateQuery, { id, descripcion, tipo, fecha });
            res.json({ success: true, message: 'Historial actualizado' });
        } catch (error) {
            console.error('Error actualizando historial:', error);
            res.status(500).json({ success: false, message: 'Error actualizando historial médico' });
        }
    },
    // Eliminar registro
    delete: async (req, res) => {
        try {
            const { id } = req.params;
            const deleteQuery = 'DELETE FROM historial_medico WHERE id_historial = @id';
            await executeQuery(deleteQuery, { id });
            res.json({ success: true, message: 'Historial eliminado' });
        } catch (error) {
            console.error('Error eliminando historial:', error);
            res.status(500).json({ success: false, message: 'Error eliminando historial médico' });
        }
    }
};

module.exports = historialMedicoController;
