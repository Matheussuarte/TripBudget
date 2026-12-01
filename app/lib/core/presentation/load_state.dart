/// Estado de uma consulta exibida na tela. Vazio é decidido pelo ViewModel,
/// que conhece a lista; loading e erro são estados próprios.
enum LoadState { loading, ready, failure }
