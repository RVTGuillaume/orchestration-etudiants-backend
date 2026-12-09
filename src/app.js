require('dotenv').config();
const express = require('express');
const cors = require('cors');
const mongoose = require('mongoose');
const connectDB = require('./config/db');
const etudiantRoutes = require('./routes/etudiantRoutes');
const { registerHealthRoutes } = require('./healthRoutes');

connectDB();

const app = express();
app.use(cors());
registerHealthRoutes(app, () => mongoose.connection);
app.use(express.json());

app.use('/api/etudiants', etudiantRoutes);

app.get('/', (req, res) => {
  res.send('API Orchestration des Étudiants - OK');
});

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => console.log(`Serveur démarré sur le port ${PORT}`));
