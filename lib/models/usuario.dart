class Usuario {
  final int? id;
  final String nome;
  final String email;

  Usuario({
    this.id,
    required this.nome,
    required this.email,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: (json['id'] as num?)?.toInt(),
      nome: json['nome'] as String? ?? '',
      email: json['email'] as String? ?? '',
    );
  }

  Map<String, dynamic> toRequestJson({required String senha}) {
    return {
      'nome': nome,
      'email': email,
      'senha': senha,
    };
  }
}