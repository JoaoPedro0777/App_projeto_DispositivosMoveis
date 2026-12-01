import 'estudio.dart';
import 'plataforma.dart';
import 'publisher.dart';

class Jogo {
  final int? id;
  final String nome;
  final String? descricao;
  final String genero;
  final double preco;
  final String? precoFormatado;
  final int classificacaoIndicativa;
  final Plataforma? plataforma;
  final Estudio? estudio;
  final Publisher? publisher;

  Jogo({
    this.id,
    required this.nome,
    this.descricao,
    required this.genero,
    required this.preco,
    this.precoFormatado,
    required this.classificacaoIndicativa,
    this.plataforma,
    this.estudio,
    this.publisher,
  });

  factory Jogo.fromJson(Map<String, dynamic> json) {
    return Jogo(
      id: (json['id'] as num?)?.toInt(),
      nome: json['nome'] as String? ?? '',
      descricao: json['descricao'] as String?,
      genero: json['genero'] as String? ?? '',
      preco: (json['preco'] as num?)?.toDouble() ?? 0.0,
      precoFormatado: json['precoFormatado'] as String?,
      classificacaoIndicativa:
          (json['classificacaoIndicativa'] as num?)?.toInt() ?? 0,
      plataforma: json['plataforma'] is Map<String, dynamic>
          ? Plataforma.fromJson(json['plataforma'] as Map<String, dynamic>)
          : null,
      estudio: json['estudio'] is Map<String, dynamic>
          ? Estudio.fromJson(json['estudio'] as Map<String, dynamic>)
          : null,
      publisher: json['publisher'] is Map<String, dynamic>
          ? Publisher.fromJson(json['publisher'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toRequestJson({
    required int plataformaId,
    required int estudioId,
    required int publisherId,
  }) {
    return {
      'nome': nome,
      'descricao': descricao ?? '',
      'genero': genero,
      'preco': preco,
      'classificacaoIndicativa': classificacaoIndicativa,
      'plataformaId': plataformaId,
      'estudioId': estudioId,
      'publisherId': publisherId,
    };
  }
}