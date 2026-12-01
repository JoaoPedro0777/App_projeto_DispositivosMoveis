class Estudio {
  final int? id;
  final String nome;
  final String paisOrigem;

  Estudio({
    this.id,
    required this.nome,
    required this.paisOrigem,
  });

  factory Estudio.fromJson(Map<String, dynamic> json) {
    return Estudio(
      id: (json['id'] as num?)?.toInt(),
      nome: json['nome'] as String? ?? '',
      paisOrigem: json['paisOrigem'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'paisOrigem': paisOrigem,
    };
  }
}