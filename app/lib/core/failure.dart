/// Categoria técnica de falha. A mensagem exibida ao usuário fica em [AppFailure.message].
enum FailureKind {
  network,
  timeout,
  invalidCredentials,
  unauthorized,
  validation,
  notFound,
  badRequest,
  server,
  unexpectedResponse,
}

/// Falha tratada pela aplicação, com mensagem em pt-BR.
final class AppFailure {
  const AppFailure(this.kind, {this.fields = const {}});

  final FailureKind kind;

  /// Erros por campo, presentes apenas em [FailureKind.validation].
  final Map<String, String> fields;

  String get message => switch (kind) {
    FailureKind.network => 'Não foi possível conectar ao servidor. Verifique se a API está em execução.',
    FailureKind.timeout => 'A requisição demorou demais. Tente novamente.',
    FailureKind.invalidCredentials => 'E-mail ou senha incorretos.',
    FailureKind.unauthorized => 'Sua sessão expirou. Entre novamente.',
    FailureKind.validation => 'Verifique os campos destacados.',
    FailureKind.notFound => 'Registro não encontrado.',
    FailureKind.badRequest => 'Não foi possível processar a requisição.',
    FailureKind.server => 'Erro interno no servidor. Tente novamente.',
    FailureKind.unexpectedResponse => 'Resposta inesperada do servidor.',
  };

  @override
  String toString() => 'AppFailure(${kind.name})';
}
