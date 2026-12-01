class Plataforma {
  final int? id;
  final String nome;
  final String fabricante;

  Plataforma({
    this.id,
    required this.nome,
    required this.fabricante,
  });

  factory Plataforma.fromJson(Map<String, dynamic> json) {
    return Plataforma(
      id: (json['id'] as num?)?.toInt(),
      nome: json['nome'] as String? ?? '',
      fabricante: json['fabricante'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'fabricante': fabricante,
    };
  }
}