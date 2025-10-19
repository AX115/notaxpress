class Nota {
  final String id;
  String titulo;
  String contenido;
  String categoriaId;
  DateTime fechaCreacion;
  DateTime fechaActualizacion;
  bool esFavorita;
  List<FormatoTexto> formatos;

  Nota({
    required this.id,
    required this.titulo,
    required this.contenido,
    this.categoriaId = '',
    required this.fechaCreacion,
    required this.fechaActualizacion,
    this.esFavorita = false,
    this.formatos = const [],
  });

  // Convertir a Map para la base de datos
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'contenido': contenido,
      'categoriaId': categoriaId,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'fechaActualizacion': fechaActualizacion.toIso8601String(),
      'esFavorita': esFavorita ? 1 : 0,
    };
  }

  // Crear desde Map
  factory Nota.fromMap(Map<String, dynamic> map) {
    return Nota(
      id: map['id'],
      titulo: map['titulo'],
      contenido: map['contenido'],
      categoriaId: map['categoriaId'],
      fechaCreacion: DateTime.parse(map['fechaCreacion']),
      fechaActualizacion: DateTime.parse(map['fechaActualizacion']),
      esFavorita: map['esFavorita'] == 1,
    );
  }
}

class FormatoTexto {
  final int inicio;
  final int fin;
  final TipoFormato tipo;
  final dynamic valor;

  FormatoTexto({
    required this.inicio,
    required this.fin,
    required this.tipo,
    this.valor,
  });
}

enum TipoFormato {
  negrita,
  cursiva,
  subrayado,
  tamano,
  color,
}