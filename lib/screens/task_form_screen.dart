import 'package:flutter/material.dart';
import '../models/tarea.dart';
import '../services/database_helper.dart';

class TaskFormScreen extends StatefulWidget {
  final Tarea? tarea;

  const TaskFormScreen({super.key, this.tarea});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final DatabaseHelper dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    if (widget.tarea != null) {
      _tituloController.text = widget.tarea!.titulo;
    }
  }

  void _guardarTarea() async {
    if (_formKey.currentState!.validate()) {
      if (widget.tarea == null) {
        await dbHelper.crearTarea(_tituloController.text, context);
      } else {
        await dbHelper.actualizarTarea(
          widget.tarea!.id,
          titulo: _tituloController.text,
          context: context,
        );
      }

      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = widget.tarea != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? 'Editar Tarea' : 'Nueva Tarea'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título de la tarea',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El título es obligatorio';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _guardarTarea,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  esEdicion ? 'Actualizar' : 'Guardar',
                  style: const TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
