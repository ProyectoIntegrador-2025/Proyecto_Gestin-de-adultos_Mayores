const express = require('express');
const router = express.Router();
const historialMedicoController = require('../controllers/historialMedicoController');
const { 
    authenticateToken, 
    requireAdminOrNurse, 
    requireAdmin 
} = require('../middlewares/auth');

// Importar middlewares de auditoría
const { 
    auditDataChange 
} = require('../middlewares/audit');

// Todas las rutas de historial médico requieren autenticación
// Las de consulta requieren rol de admin o enfermería
// Las de modificación requieren rol de admin o enfermería
// Las de eliminación requieren rol de admin
router.get('/', authenticateToken, requireAdminOrNurse, historialMedicoController.getAll);
router.get('/adulto/:codigo_adulto', authenticateToken, requireAdminOrNurse, historialMedicoController.getByAdulto);
router.get('/cedula/:cedula', authenticateToken, requireAdminOrNurse, historialMedicoController.getByCedula);
router.post('/', authenticateToken, requireAdminOrNurse, auditDataChange('historial_medico', {
    extractRecordId: (req, res, responseData) => responseData?.data?.id || req.body.id,
    level: 'HIGH'
}), historialMedicoController.create);
router.put('/:id', authenticateToken, requireAdminOrNurse, auditDataChange('historial_medico', {
    extractRecordId: (req, res, responseData) => req.params.id,
    level: 'HIGH'
}), historialMedicoController.update);
router.delete('/:id', authenticateToken, requireAdmin, auditDataChange('historial_medico', {
    extractRecordId: (req, res, responseData) => req.params.id,
    level: 'CRITICAL'
}), historialMedicoController.delete);

module.exports = router;
