class Conquista {
  final int? id;
  final String titulo;
  final String raridade;
  final String? nomeJogo;

  Conquista({
    this.id,
    required this.titulo,
    required this.raridade,
    this.nomeJogo,
  });

  factory Conquista.fromJson(Map<String, dynamic> json) {
    return Conquista(
      id: (json['id'] as num?)?.toInt(),
      titulo: json['titulo'] as String? ?? '',
      raridade: json['raridade'] as String? ?? '',
      nomeJogo: json['nomeJogo'] as String?,
    );
  }

  Map<String, dynamic> toRequestJson() {
    return {
      'titulo': titulo,
      'raridade': raridade,
    };
  }
}