class Favorito {
  final int? idFavorito;
  final DateTime? dataAdicionado;
  final String? nomeUsuario;
  final int? jogoId;
  final String? nomeJogo;

  Favorito({
    this.idFavorito,
    this.dataAdicionado,
    this.nomeUsuario,
    this.jogoId,
    this.nomeJogo,
  });

  factory Favorito.fromJson(Map<String, dynamic> json) {
    final rawDate = json['dataAdicionado'] as String?;
    return Favorito(
      idFavorito: (json['idFavorito'] as num?)?.toInt(),
      dataAdicionado: rawDate != null ? DateTime.tryParse(rawDate) : null,
      nomeUsuario: json['nomeUsuario'] as String?,
      jogoId: (json['jogoId'] as num?)?.toInt(),
      nomeJogo: json['nomeJogo'] as String?,
    );
  }

  Map<String, dynamic> toRequestJson({
    required int usuarioId,
    required int jogoId,
  }) {
    return {
      'usuarioId': usuarioId,
      'jogoId': jogoId,
    };
  }
}