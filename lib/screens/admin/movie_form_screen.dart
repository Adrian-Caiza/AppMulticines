import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Para seleccionar fotos
import 'package:http/http.dart' as http; // Para convertir fotos a formato de subida
import 'package:intl/intl.dart'; // Para formato de fecha
import '../../config/constants.dart'; // Tu instancia de 'pb'

class MovieFormScreen extends StatefulWidget {
  const MovieFormScreen({super.key});

  @override
  State<MovieFormScreen> createState() => _MovieFormScreenState();
}

class _MovieFormScreenState extends State<MovieFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Controladores de texto
  final _titleController = TextEditingController();
  final _synopsisController = TextEditingController();
  final _genreController = TextEditingController();
  final _durationController = TextEditingController();
  final _schedulesController = TextEditingController(); // Ej: "14:00, 16:30, 19:00"

  // Variables de estado
  String? _selectedClassification; // A, B, C
  DateTime? _selectedDate;
  final List<XFile> _selectedImages = []; // Lista para almacenar imágenes seleccionadas
  final ImagePicker _picker = ImagePicker();

  // Opciones de clasificación según requerimiento
  final List<String> _classifications = ['A', 'B', 'C'];

  // --- MÉTODOS DE LÓGICA ---

  // 1. Seleccionar Fecha
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // 2. Seleccionar Imágenes (Galería)
  Future<void> _pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images);
      });
    }
  }

  // 3. Guardar en PocketBase
  Future<void> _saveMovie() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor selecciona una fecha de estreno')),
      );
      return;
    }
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes seleccionar al menos una imagen (Póster)')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // A. Preparar los datos de texto (Body)
      final body = <String, dynamic>{
        "title": _titleController.text,
        "synopsis": _synopsisController.text,
        "genre": _genreController.text,
        "duration": _durationController.text,
        "classification": _selectedClassification,
        "release_date": _selectedDate!.toIso8601String(),
        "schedules": _schedulesController.text,
      };

      // B. Preparar las imágenes (Files)
      List<http.MultipartFile> files = [];
      for (var img in _selectedImages) {
        final multipartFile = await http.MultipartFile.fromPath(
          'poster', // El nombre del campo en tu colección de PocketBase
          img.path,
        );
        files.add(multipartFile);
      }

      // C. Enviar a PocketBase
      await pb.collection('movies').create(
        body: body,
        files: files,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Película creada con éxito!')),
        );
        Navigator.pop(context); // Regresar al Home
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nueva Película")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // --- Sección de Datos Básicos ---
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: "Título"),
                      validator: (v) => v!.isEmpty ? "Campo obligatorio" : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _synopsisController,
                      decoration: const InputDecoration(labelText: "Sinopsis"),
                      maxLines: 3,
                      validator: (v) => v!.isEmpty ? "Campo obligatorio" : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _genreController,
                            decoration: const InputDecoration(labelText: "Género"),
                            validator: (v) => v!.isEmpty ? "Requerido" : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _durationController,
                            decoration: const InputDecoration(labelText: "Duración (min)"),
                            keyboardType: TextInputType.number,
                            validator: (v) => v!.isEmpty ? "Requerido" : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    
                    // --- Dropdown Clasificación ---
                    DropdownButtonFormField<String>(
                      value: _selectedClassification,
                      decoration: const InputDecoration(labelText: "Clasificación"),
                      items: _classifications.map((c) {
                        return DropdownMenuItem(value: c, child: Text("Clase $c"));
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedClassification = val),
                      validator: (v) => v == null ? "Selecciona una opción" : null,
                    ),
                    const SizedBox(height: 10),

                    // --- Fecha de Estreno ---
                    ListTile(
                      title: Text(_selectedDate == null
                          ? "Seleccionar Fecha de Estreno"
                          : "Estreno: ${DateFormat('dd/MM/yyyy').format(_selectedDate!)}"),
                      trailing: const Icon(Icons.calendar_today),
                      contentPadding: EdgeInsets.zero,
                      onTap: _pickDate,
                    ),
                    const Divider(),

                    // --- Horarios ---
                    TextFormField(
                      controller: _schedulesController,
                      decoration: const InputDecoration(
                        labelText: "Horarios (ej: 14:00, 18:30)",
                        hintText: "Separa los horarios por comas",
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- Sección de Imágenes ---
                    const Text("Imágenes / Pósters", 
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: _pickImages,
                      icon: const Icon(Icons.image),
                      label: const Text("Seleccionar Imágenes"),
                    ),
                    const SizedBox(height: 10),
                    
                    // Vista previa de imágenes seleccionadas
                    if (_selectedImages.isNotEmpty)
                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _selectedImages.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: Stack(
                                children: [
                                  Image.file(
                                    File(_selectedImages[index].path),
                                    width: 80,
                                    height: 100,
                                    fit: BoxFit.cover,
                                  ),
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedImages.removeAt(index);
                                        });
                                      },
                                      child: const CircleAvatar(
                                        radius: 10,
                                        backgroundColor: Colors.red,
                                        child: Icon(Icons.close, size: 12, color: Colors.white),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    
                    const SizedBox(height: 30),
                    
                    // --- Botón Guardar ---
                    ElevatedButton(
                      onPressed: _saveMovie,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        backgroundColor: Colors.indigo, // Color temático
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("GUARDAR PELÍCULA", style: TextStyle(fontSize: 18)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}