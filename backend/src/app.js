require('dotenv').config();
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');
const etudiantRoutes = require('./routes/etudiantRoutes');

connectDB();

const app = express();
app.use(cors());
app.use(express.json());

app.use('/api/etudiants', etudiantRoutes);

app.get('/', (req, res) => {
  res.send('API Orchestration des Étudiants - OK');
});

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => console.log(`Serveur démarré sur le port ${PORT}`));
