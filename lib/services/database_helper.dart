import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/tarea.dart';

class DatabaseHelper {
  static const String baseUrl = 'https://dummyjson.com';

  // Leer todas las tareas
  Future<List<Tarea>> obtenerTareas() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/todos'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List tareas = data['todos'];
        return tareas.map((t) => Tarea.fromJson(t)).toList();
      } else {
        throw Exception('Error al obtener tareas');
      }
    } catch (e) {
      return [
        Tarea(id: 1, titulo: 'Tarea simulada 1', completada: false, userId: 1),
        Tarea(id: 2, titulo: 'Tarea simulada 2', completada: true, userId: 1),
      ];
    }
  }

  //Crear una tarea (simulada + alerta visual)
  Future<Tarea> crearTarea(String titulo, BuildContext context) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/todos/add'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'todo': titulo, 'completed': false, 'userId': 1}),
      );

      if (response.statusCode == 200) {
        final tarea = Tarea.fromJson(jsonDecode(response.body));

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ Tarea agregada: ${tarea.titulo}'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }
        return tarea;
      } else {
        throw Exception('Error en la respuesta del servidor');
      }
    } catch (e) {
      // Simulación en caso de error o sin conexión
      final tarea = Tarea(
        id: DateTime.now().millisecondsSinceEpoch,
        titulo: titulo,
        completada: false,
        userId: 1,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🟡 Tarea simulada agregada: ${tarea.titulo}'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
      return tarea;
    }
  }

  //Actualizar tarea (simulada + alerta)
  Future<Tarea> actualizarTarea(
    int id, {
    String? titulo,
    bool? completada,
    required BuildContext context,
  }) async {
    try {
      final body = {};
      if (titulo != null) body['todo'] = titulo;
      if (completada != null) body['completed'] = completada;

      final response = await http.put(
        Uri.parse('$baseUrl/todos/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final tarea = Tarea.fromJson(jsonDecode(response.body));

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '✏️ Tarea actualizada: ${tarea.titulo} '
                '(${tarea.completada ? "Completada" : "Pendiente"})',
              ),
              backgroundColor: Colors.blue,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }
        return tarea;
      } else {
        throw Exception('Error en actualización');
      }
    } catch (e) {
      // Simulación en caso de error
      final tarea = Tarea(
        id: id,
        titulo: titulo ?? 'Sin título',
        completada: completada ?? false,
        userId: 1,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🟡 Tarea actualizada localmente (sin servidor)'),
            backgroundColor: Colors.orange,
          ),
        );
      }

      return tarea;
    }
  }

  // Eliminar tarea (simulada + alerta)
  Future<void> eliminarTarea(
    int id,
    String titulo,
    BuildContext context,
  ) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/todos/$id'));

      if (response.statusCode == 200) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('🗑️ Tarea eliminada: $titulo'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        throw Exception('Error al eliminar');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🟡 Tarea simulada eliminada: $titulo'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }
}
