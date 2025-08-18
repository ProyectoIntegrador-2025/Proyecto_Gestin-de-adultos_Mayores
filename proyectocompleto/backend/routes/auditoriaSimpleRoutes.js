console.log('🔧 LOADING auditoriaSimpleRoutes.js');
const express = require('express');
const router = express.Router();

// Rutas ultra-simplificadas para auditoría sin middleware complejo
// Solo para que el frontend pueda cargar sin errores
// TEMPORALMENTE SIN AUTENTICACIÓN para testing

// Datos básicos para mantener compatibilidad con el frontend
const emptyAuditoriaData = {
    auditorias: [],
    pagination: {
        current_page: 1,
        total_pages: 0,
        total_records: 0,
        records_per_page: 10
    }
};

const emptyStatsData = {
    resumen_general: {
        total_eventos: 0,
        usuarios_activos: 0,
        tablas_afectadas: 0,
        eventos_criticos: 0,
        eventos_importantes: 0,
        eventos_ultimas_24h: 0
    },
    eventos_por_accion: [],
    eventos_por_tabla: [],
    usuarios_mas_activos: [],
    eventos_por_nivel: []
};

// Obtener todos los logs de auditoría
router.get('/', (req, res) => {
    console.log('📋 [AUDITORIA-SIMPLE] getAll - Retornando datos vacíos');
    res.json({
        success: true,
        message: 'Módulo de auditoría en mantenimiento - Datos temporalmente no disponibles',
        data: emptyAuditoriaData
    });
});

// Obtener estadísticas de auditoría
router.get('/stats', (req, res) => {
    console.log('📊 [AUDITORIA-SIMPLE] getStats - Retornando estadísticas vacías');
    res.json({
        success: true,
        message: 'Estadísticas de auditoría temporalmente no disponibles',
        data: emptyStatsData
    });
});

// Obtener eventos críticos
router.get('/critical', (req, res) => {
    console.log('🔥 [AUDITORIA-SIMPLE] getCriticalEvents - Retornando lista vacía');
    res.json({
        success: true,
        message: 'Eventos críticos temporalmente no disponibles',
        data: []
    });
});

// Obtener log específico por ID
router.get('/:id', (req, res) => {
    const { id } = req.params;
    console.log(`🔍 [AUDITORIA-SIMPLE] getById(${id}) - Evento no disponible`);
    res.status(404).json({
        success: false,
        message: 'Evento de auditoría no disponible - Módulo en mantenimiento'
    });
});

module.exports = router;