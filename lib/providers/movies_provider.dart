import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import '../config/constants.dart';
import '../models/movie_model.dart';

class MoviesProvider extends ChangeNotifier {
  List<Movie> _movies = [];
  List<Movie> get movies => _movies;

  MoviesProvider() {
    fetchMovies();
    subscribeToRealtime(); // Suscripción en tiempo real
  }

  Future<void> fetchMovies() async {
    final result = await pb.collection('movies').getList(sort: '-created');
    _movies = result.items.map((item) => Movie.fromRecord(item)).toList();
    notifyListeners();
  }

  // REQUERIMIENTO: Realtime
  void subscribeToRealtime() {
    pb.collection('movies').subscribe('*', (e) {
      if (e.action == 'create' || e.action == 'update' || e.action == 'delete') {
        fetchMovies(); // Recargamos la lista si hay cambios
      }
    });
  }
  
  // Métodos CRUD para Admin (Crear, Editar, Eliminar) irían aquí...
  // UPDATE: Editar película
  Future<void> updateMovie(String id, Map<String, dynamic> body, List<http.MultipartFile> files) async {
    try {
      await pb.collection('movies').update(id, body: body, files: files);
      // No necesitamos llamar a fetchMovies() manualmente aquí, 
      // porque el subscribeToRealtime lo detectará automáticamente.
    } catch (e) {
      print("Error actualizando: $e");
      rethrow;
    }
  }

  // DELETE: Eliminar película
  Future<void> deleteMovie(String id) async {
    try {
      await pb.collection('movies').delete(id);
      // Igual que arriba, el realtime actualizará la lista en todos los dispositivos
    } catch (e) {
      print("Error eliminando: $e");
      rethrow;
    }
  }
}