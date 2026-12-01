class Publisher {
  final int? id;
  final String nome;
  final String paisSede;

  Publisher({
    this.id,
    required this.nome,
    required this.paisSede,
  });

  factory Publisher.fromJson(Map<String, dynamic> json) {
    return Publisher(
      id: (json['id'] as num?)?.toInt(),
      nome: json['nome'] as String? ?? '',
      paisSede: json['paisSede'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'paisSede': paisSede,
    };
  }
}