const express = require('express');
const multer = require('multer');
const router = express.Router();
const etudiantController = require('../controllers/etudiantController');

const upload = multer({ storage: multer.memoryStorage() });

router.post('/', upload.single('photo'), etudiantController.createEtudiant);
router.get('/', etudiantController.getAllEtudiants);
router.get('/:id', etudiantController.getEtudiantById);
router.put('/:id', upload.single('photo'), etudiantController.updateEtudiant);
router.delete('/:id', etudiantController.deleteEtudiant);

module.exports = router;
