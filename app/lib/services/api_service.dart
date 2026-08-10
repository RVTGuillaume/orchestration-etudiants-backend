import "dart:convert";
import "dart:typed_data";
import "package:http/http.dart" as http;
import "../models/etudiant.dart";

class ApiService {
  // ✅ URL de production (backend déployé sur Render)
  static const String baseUrl = "https://orchestration-etudiants-backend.onrender.com/api/etudiants";

  // Pour le développement local, décommente la ligne ci-dessous et commente celle du dessus
  // static const String baseUrl = "http://localhost:5000/api/etudiants";

  Future<List<Etudiant>> getEtudiants() async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Etudiant.fromJson(json)).toList();
      } else {
        throw Exception("Erreur lors de la récupération des étudiants (${response.statusCode}) : ${response.body}");
      }
    } catch (e) {
      throw Exception("Erreur de connexion au serveur : $e");
    }
  }

  Future<Etudiant> getEtudiant(String id) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/$id"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        return Etudiant.fromJson(jsonDecode(response.body));
      } else {
        throw Exception("Étudiant introuvable (${response.statusCode})");
      }
    } catch (e) {
      throw Exception("Erreur de connexion au serveur : $e");
    }
  }

  Future<Etudiant> createEtudiant({
    required String nom,
    required String prenom,
    required String dateNaissance,
    Uint8List? photoBytes,
    String? photoFilename,
  }) async {
    try {
      final request = http.MultipartRequest("POST", Uri.parse(baseUrl));
      request.fields["nom"] = nom;
      request.fields["prenom"] = prenom;
      request.fields["dateNaissance"] = dateNaissance;

      if (photoBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            "photo",
            photoBytes,
            filename: photoFilename ?? "photo.jpg",
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Etudiant.fromJson(jsonDecode(response.body));
      } else {
        throw Exception("Erreur lors de la création (${response.statusCode}) : ${response.body}");
      }
    } catch (e) {
      throw Exception("Erreur de connexion au serveur : $e");
    }
  }

  Future<Etudiant> updateEtudiant({
    required String id,
    required String nom,
    required String prenom,
    required String dateNaissance,
    Uint8List? photoBytes,
    String? photoFilename,
  }) async {
    try {
      final request = http.MultipartRequest("PUT", Uri.parse("$baseUrl/$id"));
      request.fields["nom"] = nom;
      request.fields["prenom"] = prenom;
      request.fields["dateNaissance"] = dateNaissance;

      if (photoBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            "photo",
            photoBytes,
            filename: photoFilename ?? "photo.jpg",
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return Etudiant.fromJson(jsonDecode(response.body));
      } else {
        throw Exception("Erreur lors de la modification (${response.statusCode}) : ${response.body}");
      }
    } catch (e) {
      throw Exception("Erreur de connexion au serveur : $e");
    }
  }

  Future<void> deleteEtudiant(String id) async {
    try {
      final response = await http.delete(
        Uri.parse("$baseUrl/$id"),
        headers: {
          'Content-Type': 'application/json',
        },
      );
      
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception("Erreur lors de la suppression (${response.statusCode}) : ${response.body}");
      }
    } catch (e) {
      throw Exception("Erreur de connexion au serveur : $e");
    }
  }
}