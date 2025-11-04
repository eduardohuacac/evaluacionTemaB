class Tarea {
  final int id;
  String titulo;
  bool completada;
  int userId;

  Tarea({
    required this.id,
    required this.titulo,
    required this.completada,
    required this.userId,
  });

  factory Tarea.fromJson(Map<String, dynamic> json) {
    return Tarea(
      id: json['id'],
      titulo: json['todo'],
      completada: json['completed'],
      userId: json['userId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'todo': titulo,
      'completed': completada,
      'userId': userId,
    };
  }
}
