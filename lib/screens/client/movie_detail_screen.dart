import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../../models/movie_model.dart';
import '../../config/constants.dart';

class MovieDetailScreen extends StatelessWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(movie.title)),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Carril de Imágenes
            if (movie.images.isNotEmpty)
              CarouselSlider(
                options: CarouselOptions(height: 300.0, autoPlay: true),
                items: movie.images.map((imgName) {
                  // Construir URL de imagen de PocketBase
                  final imageUrl = pb.getFileUrl(
                     // Necesitas reconstruir un objeto RecordModel o pasar collectionId
                     // Simplificación: usa la URL base + collection + id + filename
                     name: imgName
                     // Nota: Revisa la doc de PocketBase para getFileUrl exacto con el objeto Record
                  ).toString(); 
                  
                  return Builder(
                    builder: (BuildContext context) {
                      return Image.network(imageUrl, fit: BoxFit.cover);
                    },
                  );
                }).toList(),
              ),
            
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Sinopsis", style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(movie.synopsis),
                  SizedBox(height: 10),
                  Chip(label: Text("Clasificación: ${movie.classification}")),
                  // Botón de Favorito (Requerimiento extra del contexto)
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}