const { Router } = require('express');
const healthController = require('../controllers/healthController');
const contactController = require('../controllers/contactController');

const router = Router();

router.get('/health', healthController.check);
router.post('/api/contact', contactController.submit);

module.exports = router;
