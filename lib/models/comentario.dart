class Comentario {
  final int? idComentario;
  final String texto;
  final DateTime? dataHora;
  final String? nomeUsuario;
  final String? nomeJogo;

  Comentario({
    this.idComentario,
    required this.texto,
    this.dataHora,
    this.nomeUsuario,
    this.nomeJogo,
  });

  factory Comentario.fromJson(Map<String, dynamic> json) {
    final rawDateTime = json['dataHora'] as String?;
    return Comentario(
      idComentario: (json['idComentario'] as num?)?.toInt(),
      texto: json['texto'] as String? ?? '',
      dataHora: rawDateTime != null ? DateTime.tryParse(rawDateTime) : null,
      nomeUsuario: json['nomeUsuario'] as String?,
      nomeJogo: json['nomeJogo'] as String?,
    );
  }

  Map<String, dynamic> toRequestJson({
    required int usuarioId,
    required int jogoId,
  }) {
    return {
      'texto': texto,
      'usuarioId': usuarioId,
      'jogoId': jogoId,
    };
  }
}