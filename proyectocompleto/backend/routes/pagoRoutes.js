const express = require('express');
const router = express.Router();
const pagoController = require('../controllers/pagoController');
const { requireAuth, requireRole } = require('../middleware/authMiddleware');

// Obtener todos los pagos
router.get('/', requireAuth, pagoController.getAll);
// Obtener pagos por adulto mayor
router.get('/adulto/:codigo_adulto', requireAuth, pagoController.getByAdulto);
// Crear nuevo pago
router.post('/', requireAuth, requireRole(['admin', 'enfermeria']), pagoController.create);
// Actualizar pago
router.put('/:id', requireAuth, requireRole(['admin', 'enfermeria']), pagoController.update);
// Eliminar pago
router.delete('/:id', requireAuth, requireRole(['admin']), pagoController.delete);
// Marcar pago como pagado
router.put('/:id/marcar-pagado', requireAuth, requireRole(['admin', 'enfermeria']), pagoController.marcarPagado);

module.exports = router;
