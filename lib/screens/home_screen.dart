import 'package:flutter/material.dart';
import '../models/tarea.dart';
import '../services/database_helper.dart';
import 'task_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper dbHelper = DatabaseHelper();
  late Future<List<Tarea>> futureTareas;

  @override
  void initState() {
    super.initState();
    futureTareas = dbHelper.obtenerTareas();
  }

  void _refrescarLista() {
    setState(() {
      futureTareas = dbHelper.obtenerTareas();
    });
  }

  void _actualizarEstado(Tarea tarea) async {
    try {
      await dbHelper.actualizarTarea(
        tarea.id,
        completada: !tarea.completada,
        context: context,
      );
      _refrescarLista();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Error al actualizar tarea')),
      );
    }
  }

  void _eliminarTarea(Tarea tarea) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Deseas eliminar la tarea "${tarea.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await dbHelper.eliminarTarea(tarea.id, tarea.titulo, context);
        _refrescarLista();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ Error al eliminar tarea')),
        );
      }
    }
  }

  void _abrirFormulario([Tarea? tarea]) async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TaskFormScreen(tarea: tarea)),
    );

    if (resultado != null && resultado is Map<String, dynamic>) {
      final titulo = resultado['titulo'] ?? 'Sin título';
      final accion = resultado['accion'] ?? '';

      if (accion == 'crear') {
        await dbHelper.crearTarea(titulo, context);
      } else if (accion == 'editar') {
        await dbHelper.actualizarTarea(
          tarea!.id,
          titulo: titulo,
          context: context,
        );
      }

      _refrescarLista();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrador de Tareas'),
        centerTitle: true,
        backgroundColor: Colors.teal,
      ),
      body: FutureBuilder<List<Tarea>>(
        future: futureTareas,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay tareas disponibles'));
          }

          final tareas = snapshot.data!;
          return ListView.builder(
            itemCount: tareas.length,
            itemBuilder: (context, index) {
              final tarea = tareas[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  title: Text(
                    tarea.titulo,
                    style: TextStyle(
                      decoration: tarea.completada
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  subtitle: Text(tarea.completada ? 'Completada' : 'Pendiente'),
                  leading: Checkbox(
                    value: tarea.completada,
                    onChanged: (_) => _actualizarEstado(tarea),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _abrirFormulario(tarea),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _eliminarTarea(tarea),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add),
      ),
    );
  }
}
