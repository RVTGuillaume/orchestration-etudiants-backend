const mongoose = require('mongoose');

const etudiantSchema = new mongoose.Schema(
  {
    nom: { type: String, required: true, trim: true },
    prenom: { type: String, required: true, trim: true },
    dateNaissance: { type: Date, required: true },
    photoUrl: { type: String, default: null },
    photoPublicId: { type: String, default: null },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Etudiant', etudiantSchema);
