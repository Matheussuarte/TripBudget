# TripBudget — Design System Sample

Catálogo Flutter independente, com dados fictícios e estado local. Importa os 23 componentes e tokens do pacote irmão `design_system`; não copia a implementação da biblioteca.

## Instalação (Windows / Android Studio)
Extraia a pasta ao lado de `design_system`, na raiz do TripBudget. Este ZIP contém o código-fonte e pubspec, não os runners de plataforma gerados pelo SDK. No terminal, dentro de `design_system_sample`, execute:

```powershell
flutter create --platforms=android,web --project-name design_system_sample .
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run
```

O `flutter create` sem `--overwrite` preserva os arquivos existentes e gera os runners locais. Se criar `test/widget_test.dart` padrão, remova esse teste de contador (não pertence ao Sample). Confira que o pubspec ainda contém `tripbudget_design_system: path: ../design_system`. Selecione um emulador Android ou Chrome antes de executar.

## Catálogo
- Foundations: todos os tokens de cores, estilos tipográficos, espaçamentos e raios.
- Botões e campos: variantes, foco real, erros, disabled, loading, senha.
- Seleção: dropdown, chips, checkbox, radio e switch com estado local.
- Cards e orçamento: TripCard, seis variantes de ExpenseCard, limites 79/80/99/100/125%, slider e resumos.
- Feedback: alertas, modais com retorno, estados vazios, carregamento e erro.
- Navegação e auxiliares: AppBar, Scaffold, BottomNavigation, Surface, Gap, MoneyText, SectionHeader.

As interações são demonstrações, sem persistência ou API. O SDK Flutter não estava disponível no ambiente de geração; compilação, testes e validação visual devem ser feitos localmente. Nenhuma alteração foi feita na biblioteca original. Eventuais avisos de API legada da biblioteca devem ser tratados nela, não duplicando componentes no Sample.
