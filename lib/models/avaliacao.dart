class Avaliacao {
  final int? idAvaliacao;
  final int nota;
  final String textoCritica;
  final DateTime? dataPostagem;
  final String? nomeUsuario;
  final String? nomeJogo;

  Avaliacao({
    this.idAvaliacao,
    required this.nota,
    required this.textoCritica,
    this.dataPostagem,
    this.nomeUsuario,
    this.nomeJogo,
  });

  factory Avaliacao.fromJson(Map<String, dynamic> json) {
    final rawDate = json['dataPostagem'] as String?;
    return Avaliacao(
      idAvaliacao: (json['idAvaliacao'] as num?)?.toInt(),
      nota: (json['nota'] as num?)?.toInt() ?? 0,
      textoCritica: json['textoCritica'] as String? ?? '',
      dataPostagem: rawDate != null ? DateTime.tryParse(rawDate) : null,
      nomeUsuario: json['nomeUsuario'] as String?,
      nomeJogo: json['nomeJogo'] as String?,
    );
  }

  Map<String, dynamic> toRequestJson({
    required int usuarioId,
    required int jogoId,
  }) {
    return {
      'nota': nota,
      'textoCritica': textoCritica,
      'usuarioId': usuarioId,
      'jogoId': jogoId,
    };
  }
}