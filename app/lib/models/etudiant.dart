class Etudiant {
  final String? id;
  final String nom;
  final String prenom;
  final String dateNaissance;
  final String? photoUrl;

  Etudiant({
    this.id,
    required this.nom,
    required this.prenom,
    required this.dateNaissance,
    this.photoUrl,
  });

  factory Etudiant.fromJson(Map<String, dynamic> json) {
    return Etudiant(
      id: json['_id'] as String?,
      nom: json['nom'] as String,
      prenom: json['prenom'] as String,
      dateNaissance: json['dateNaissance'] as String,
      photoUrl: json['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'prenom': prenom,
      'dateNaissance': dateNaissance,
      'photoUrl': photoUrl,
    };
  }
}
