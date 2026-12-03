import '../services/api_service_base.dart';

String mapRepositoryError(Object error, String fallbackMessage) {
  if (error is ApiException) {
    switch (error.statusCode) {
      case 400:
        return error.message.isNotEmpty
            ? error.message
            : 'Dados inválidos. Verifique os campos informados.';
      case 404:
        return error.message.isNotEmpty
            ? error.message
            : 'Registro não encontrado.';
      case 500:
        return 'Erro interno no servidor da API. Tente novamente mais tarde.';
      default:
        return error.message.isNotEmpty ? error.message : fallbackMessage;
    }
  }
  return fallbackMessage;
}