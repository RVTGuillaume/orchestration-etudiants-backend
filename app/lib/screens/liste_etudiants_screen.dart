import "package:flutter/material.dart";
import "../models/etudiant.dart";
import "../services/api_service.dart";
import "formulaire_etudiant_screen.dart";

class ListeEtudiantsScreen extends StatefulWidget {
  const ListeEtudiantsScreen({super.key});

  @override
  State<ListeEtudiantsScreen> createState() => _ListeEtudiantsScreenState();
}

class _ListeEtudiantsScreenState extends State<ListeEtudiantsScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();
  late Future<List<Etudiant>> _etudiantsFuture;
  List<Etudiant> _tousLesEtudiants = [];
  List<Etudiant> _etudiantsFiltres = [];

  @override
  void initState() {
    super.initState();
    _chargerEtudiants();
    _searchController.addListener(_filtrer);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _chargerEtudiants() {
    setState(() {
      _etudiantsFuture = _apiService.getEtudiants().then((liste) {
        _tousLesEtudiants = liste;
        _filtrer();
        return liste;
      });
    });
  }

  void _filtrer() {
    final requete = _searchController.text.trim().toLowerCase();
    setState(() {
      if (requete.isEmpty) {
        _etudiantsFiltres = List.from(_tousLesEtudiants);
      } else {
        _etudiantsFiltres = _tousLesEtudiants.where((e) {
          final nomComplet = "${e.prenom} ${e.nom}".toLowerCase();
          return nomComplet.contains(requete);
        }).toList();
      }
    });
  }

  Future<void> _supprimerEtudiant(String id, String nomComplet) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmer la suppression"),
        content: Text("Supprimer $nomComplet ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Annuler"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );

    if (confirme != true) return;

    try {
      await _apiService.deleteEtudiant(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Étudiant supprimé"), behavior: SnackBarBehavior.floating),
      );
      _chargerEtudiants();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e"), behavior: SnackBarBehavior.floating),
      );
    }
  }

  String _formaterDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
    } catch (_) {
      return isoDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FA),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      "Étudiants",
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton.filledTonal(
                    icon: const Icon(Icons.refresh),
                    onPressed: _chargerEtudiants,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Rechercher un étudiant...",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => _searchController.clear(),
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<Etudiant>>(
                future: _etudiantsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          "Erreur : ${snapshot.error}",
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    );
                  }

                  if (_etudiantsFiltres.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.people_outline, size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            _searchController.text.isEmpty
                                ? "Aucun étudiant enregistré"
                                : "Aucun résultat pour cette recherche",
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: _etudiantsFiltres.length,
                    itemBuilder: (context, index) {
                      final etudiant = _etudiantsFiltres[index];
                      final nomComplet = "${etudiant.prenom} ${etudiant.nom}";

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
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
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          leading: CircleAvatar(
                            radius: 26,
                            backgroundColor: const Color(0xFFE4E7FB),
                            backgroundImage: etudiant.photoUrl != null
                                ? NetworkImage(etudiant.photoUrl!)
                                : null,
                            child: etudiant.photoUrl == null
                                ? Text(
                                    etudiant.prenom.isNotEmpty ? etudiant.prenom[0].toUpperCase() : "?",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF4F46E5),
                                      fontSize: 18,
                                    ),
                                  )
                                : null,
                          ),
                          title: Text(
                            nomComplet,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              "Né(e) le ${_formaterDate(etudiant.dateNaissance)}",
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, color: Color(0xFF4F46E5)),
                                onPressed: () async {
                                  final resultat = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => FormulaireEtudiantScreen(etudiant: etudiant),
                                    ),
                                  );
                                  if (resultat == true) _chargerEtudiants();
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                onPressed: () => _supprimerEtudiant(etudiant.id!, nomComplet),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF4F46E5),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text("Ajouter"),
        onPressed: () async {
          final resultat = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FormulaireEtudiantScreen()),
          );
          if (resultat == true) _chargerEtudiants();
        },
      ),
    );
  }
}
