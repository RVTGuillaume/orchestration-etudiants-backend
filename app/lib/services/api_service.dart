import "dart:convert";
import "dart:typed_data";
import "package:http/http.dart" as http;
import "../models/etudiant.dart";

class ApiService {
  static const String baseUrl = "http://localhost:5000/api/etudiants";

  Future<List<Etudiant>> getEtudiants() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Etudiant.fromJson(json)).toList();
    } else {
      throw Exception("Erreur lors de la récupération des étudiants (${response.statusCode})");
    }
  }

  Future<Etudiant> getEtudiant(String id) async {
    final response = await http.get(Uri.parse("$baseUrl/$id"));
    if (response.statusCode == 200) {
      return Etudiant.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Étudiant introuvable (${response.statusCode})");
    }
  }

  Future<Etudiant> createEtudiant({
    required String nom,
    required String prenom,
    required String dateNaissance,
    Uint8List? photoBytes,
    String? photoFilename,
  }) async {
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
  }

  Future<Etudiant> updateEtudiant({
    required String id,
    required String nom,
    required String prenom,
    required String dateNaissance,
    Uint8List? photoBytes,
    String? photoFilename,
  }) async {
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
  }

  Future<void> deleteEtudiant(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/$id"));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception("Erreur lors de la suppression (${response.statusCode})");
    }
  }
}
