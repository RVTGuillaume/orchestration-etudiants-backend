import "dart:typed_data";
import "package:flutter/material.dart";
import "package:image_picker/image_picker.dart";
import "package:intl/intl.dart";
import "../models/etudiant.dart";
import "../services/api_service.dart";

class FormulaireEtudiantScreen extends StatefulWidget {
  final Etudiant? etudiant;

  const FormulaireEtudiantScreen({super.key, this.etudiant});

  @override
  State<FormulaireEtudiantScreen> createState() => _FormulaireEtudiantScreenState();
}

class _FormulaireEtudiantScreenState extends State<FormulaireEtudiantScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  late TextEditingController _nomController;
  late TextEditingController _prenomController;
  DateTime? _dateNaissance;

  Uint8List? _photoBytes;
  String? _photoFilename;

  bool _enCours = false;

  bool get _modeModification => widget.etudiant != null;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.etudiant?.nom ?? "");
    _prenomController = TextEditingController(text: widget.etudiant?.prenom ?? "");
    if (widget.etudiant?.dateNaissance != null) {
      _dateNaissance = DateTime.tryParse(widget.etudiant!.dateNaissance);
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    super.dispose();
  }

  Future<void> _choisirPhoto() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _photoBytes = bytes;
        _photoFilename = image.name;
      });
    }
  }

  Future<void> _choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateNaissance ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() => _dateNaissance = date);
    }
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dateNaissance == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez choisir une date de naissance")),
      );
      return;
    }

    setState(() => _enCours = true);

    final dateFormatee = DateFormat("yyyy-MM-dd").format(_dateNaissance!);

    try {
      if (_modeModification) {
        await _apiService.updateEtudiant(
          id: widget.etudiant!.id!,
          nom: _nomController.text.trim(),
          prenom: _prenomController.text.trim(),
          dateNaissance: dateFormatee,
          photoBytes: _photoBytes,
          photoFilename: _photoFilename,
        );
      } else {
        await _apiService.createEtudiant(
          nom: _nomController.text.trim(),
          prenom: _prenomController.text.trim(),
          dateNaissance: dateFormatee,
          photoBytes: _photoBytes,
          photoFilename: _photoFilename,
        );
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e")),
      );
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF4F46E5)),
      filled: true,
      fillColor: const Color(0xFFF4F5FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F5FA),
        elevation: 0,
        foregroundColor: Colors.black87,
        title: Text(
          _modeModification ? "Modifier étudiant" : "Nouvel étudiant",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundColor: const Color(0xFFE4E7FB),
                      backgroundImage: _photoBytes != null
                          ? MemoryImage(_photoBytes!)
                          : (widget.etudiant?.photoUrl != null
                              ? NetworkImage(widget.etudiant!.photoUrl!)
                              : null) as ImageProvider?,
                      child: _photoBytes == null && widget.etudiant?.photoUrl == null
                          ? const Icon(Icons.person, size: 45, color: Color(0xFF4F46E5))
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _choisirPhoto,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Color(0xFF4F46E5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _prenomController,
                      decoration: _decoration("Prénom", Icons.person_outline),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty) ? "Le prénom est requis" : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _nomController,
                      decoration: _decoration("Nom", Icons.badge_outlined),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty) ? "Le nom est requis" : null,
                    ),
                    const SizedBox(height: 14),
                    InkWell(
                      onTap: _choisirDate,
                      borderRadius: BorderRadius.circular(12),
                      child: InputDecorator(
                        decoration: _decoration("Date de naissance", Icons.cake_outlined),
                        child: Text(
                          _dateNaissance != null
                              ? DateFormat("dd/MM/yyyy").format(_dateNaissance!)
                              : "Sélectionner une date",
                          style: TextStyle(
                            color: _dateNaissance != null ? Colors.black87 : Colors.grey.shade500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _enCours ? null : _enregistrer,
                  child: _enCours
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                        )
                      : Text(
                          _modeModification ? "Enregistrer les modifications" : "Créer",
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
