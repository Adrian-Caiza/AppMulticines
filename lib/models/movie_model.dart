import 'package:pocketbase/pocketbase.dart';

class Movie {
  final String id;
  final String title;
  final String synopsis;
  final List<String> images; // Lista para el carril de imágenes
  final String classification;
  // ... añade el resto de campos

  Movie.fromRecord(RecordModel record)
      : id = record.id,
        title = record.data['title'],
        synopsis = record.data['synopsis'],
        classification = record.data['classification'],
        images = List<String>.from(record.data['poster'] ?? []),
        // Para obtener la URL de la imagen:
        // http://127.0.0.1:8090/api/files/COLLECTION_ID/RECORD_ID/FILENAME
        super();
        
  // Helper para obtener URL de la primera imagen (portada)
  String getImageUrl(String baseUrl, String collectionId, String fileName) {
     return '$baseUrl/api/files/$collectionId/$id/$fileName';
  }
}