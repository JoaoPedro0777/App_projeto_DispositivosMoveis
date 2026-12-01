class Dlc {
  final int? id;
  final String nome;
  final double preco;
  final String? nomeJogo;

  Dlc({
    this.id,
    required this.nome,
    required this.preco,
    this.nomeJogo,
  });

  factory Dlc.fromJson(Map<String, dynamic> json) {
    return Dlc(
      id: (json['id'] as num?)?.toInt(),
      nome: json['nome'] as String? ?? '',
      preco: (json['preco'] as num?)?.toDouble() ?? 0.0,
      nomeJogo: json['nomeJogo'] as String?,
    );
  }

  Map<String, dynamic> toRequestJson({required int jogoId}) {
    return {
      'nome': nome,
      'preco': preco,
      'jogoId': jogoId,
    };
  }
}