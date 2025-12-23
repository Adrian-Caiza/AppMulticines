import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/movies_provider.dart';
import 'movie_detail_screen.dart';
// Importa aquí tu pantalla de formulario de admin si ya la creaste
import '../admin/movie_form_screen.dart'; 

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Obtenemos el authProvider para verificar si es admin
    final authProvider = Provider.of<AuthProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cartelera MultiCines"),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () {
              authProvider.logout();
              // Aquí deberías redirigir al LoginScreen después de salir
            },
          ),
        ],
      ),
      // Usamos Consumer para escuchar cambios en tiempo real de las películas
      body: Consumer<MoviesProvider>(
        builder: (context, moviesProvider, child) {
          if (moviesProvider.movies.isEmpty) {
            return const Center(child: Text("No hay películas en cartelera."));
          }

          return ListView.builder(
            itemCount: moviesProvider.movies.length,
            itemBuilder: (context, index) {
              final movie = moviesProvider.movies[index];
              
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: movie.images.isNotEmpty 
                      ? Image.network(
                          // Asumiendo que tienes un helper para la URL o construyéndola aquí
                          // Ajusta 'http://10.0.2.2:8090' según tu config
                          'http://10.0.2.2:8090/api/files/movies/${movie.id}/${movie.images.first}',
                          width: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.movie),
                        )
                      : const Icon(Icons.movie),
                  title: Text(movie.title),
                  subtitle: Text("${movie.genre} - ${movie.classification}"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // Navegación al detalle de la película
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MovieDetailScreen(movie: movie),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      // Botón flotante solo para Administradores
      floatingActionButton: authProvider.isAdmin
          ? FloatingActionButton(
              onPressed: () {
                // Navegar al formulario de crear película
                // Navigator.push(context, MaterialPageRoute(builder: (_) => MovieFormScreen()));
              },
              child: const Icon(Icons.add),
            )
          : null, // Si es invitado, no se muestra nada
    );
  }
}