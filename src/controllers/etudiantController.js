const streamifier = require('streamifier');
const cloudinary = require('../config/cloudinary');
const Etudiant = require('../models/Etudiant');

const uploadToCloudinary = (buffer) => {
  return new Promise((resolve, reject) => {
    const stream = cloudinary.uploader.unsigned_upload_stream(
      'Etudiants',
      {},
      (error, result) => {
        if (error) {
          console.error('Erreur Cloudinary détaillée :', error);
          return reject(error);
        }
        resolve(result);
      }
    );
    streamifier.createReadStream(buffer).pipe(stream);
  });
};

exports.createEtudiant = async (req, res) => {
  try {
    const { nom, prenom, dateNaissance } = req.body;
    let photoUrl = null;
    let photoPublicId = null;

    if (req.file) {
      const result = await uploadToCloudinary(req.file.buffer);
      photoUrl = result.secure_url;
      photoPublicId = result.public_id;
    }

    const etudiant = await Etudiant.create({
      nom,
      prenom,
      dateNaissance,
      photoUrl,
      photoPublicId,
    });

    res.status(201).json(etudiant);
  } catch (err) {
    console.error('Erreur createEtudiant :', err);
    res.status(500).json({ message: err.message });
  }
};

exports.getAllEtudiants = async (req, res) => {
  try {
    const { q } = req.query;
    let filter = {};
    if (q) {
      filter = {
        $or: [
          { nom: { $regex: q, $options: 'i' } },
          { prenom: { $regex: q, $options: 'i' } },
        ],
      };
    }
    const etudiants = await Etudiant.find(filter).sort({ createdAt: -1 });
    res.json(etudiants);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.getEtudiantById = async (req, res) => {
  try {
    const etudiant = await Etudiant.findById(req.params.id);
    if (!etudiant) return res.status(404).json({ message: 'Étudiant introuvable' });
    res.json(etudiant);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.updateEtudiant = async (req, res) => {
  try {
    const etudiant = await Etudiant.findById(req.params.id);
    if (!etudiant) return res.status(404).json({ message: 'Étudiant introuvable' });

    const { nom, prenom, dateNaissance } = req.body;
    if (nom) etudiant.nom = nom;
    if (prenom) etudiant.prenom = prenom;
    if (dateNaissance) etudiant.dateNaissance = dateNaissance;

    if (req.file) {
      if (etudiant.photoPublicId) {
        await cloudinary.uploader.destroy(etudiant.photoPublicId);
      }
      const result = await uploadToCloudinary(req.file.buffer);
      etudiant.photoUrl = result.secure_url;
      etudiant.photoPublicId = result.public_id;
    }

    await etudiant.save();
    res.json(etudiant);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.deleteEtudiant = async (req, res) => {
  try {
    const etudiant = await Etudiant.findById(req.params.id);
    if (!etudiant) return res.status(404).json({ message: 'Étudiant introuvable' });

    if (etudiant.photoPublicId) {
      await cloudinary.uploader.destroy(etudiant.photoPublicId);
    }
    await etudiant.deleteOne();
    res.json({ message: 'Étudiant supprimé' });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

