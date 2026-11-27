# TripBudget Design System

Pacote Flutter local, independente de API, Provider e MVVM. Não é um aplicativo executável por si só. O futuro `design_system_sample` e o app devem importar esta mesma biblioteca.

## Instalação
Na raiz deste pacote execute `flutter pub get`, `dart format lib test`, `flutter analyze` e `flutter test`. No pubspec do aplicativo irmão:

```yaml
dependencies:
  tripbudget_design_system:
    path: ../design_system
```

```dart
import 'package:tripbudget_design_system/design_system.dart';
// MaterialApp(theme: AppTheme.light(), home: ...)
```

## Componentes
| Figma | Dart | Variantes / estado |
|---|---|---|
| Button | AppButton | primary, secondary, danger; ícone, disabled, loading |
| Text Field | AppTextField | default, focus nativo, error, disabled; ícones |
| TripCard | TripCard | conteúdo parametrizado, botão opcional |
| Category Chip | CategoryChip | selecionado, não selecionado, disabled |
| ExpenseCard | ExpenseCard | normal, selected, success, warning, error, disabled |
| Dropdown | AppDropdown<T> | fechado, aberto nativo, seleção, error, disabled |
| Checkbox | AppCheckbox | marcado, desmarcado, error, disabled |
| Radio Button | AppRadioButton<T> | selecionado, não selecionado, error, disabled |
| Switch | AppSwitch | ligado, desligado, disabled |
| Progress Bar | AppProgressBar | normal, warning >=80%, error >=100% |
| Alert | AppAlert | success, warning, error, info |
| Modal | AppModal | confirmation, success, danger, info |
| Bottom Navigation | AppBottomNavigation | três destinos |
| App Bar | TripBudgetAppBar | título, retorno, ações |
| Empty State | EmptyState | genérico, trips, expenses |
| Budget Summary | BudgetSummary | resumo financeiro |

Auxiliares: PasswordField, MoneyText, Gap, AppSurface, SectionHeader, StateView, AppScaffold. Todos exportados por design_system.dart.

## Uso
```dart
AppButton(label: 'Nova viagem', onPressed: () {}, icon: Icons.add)
AppButton.secondary(label: 'Cancelar', onPressed: () {})
AppTextField(label: 'Destino', hint: 'Informe o destino')
TripCard(title: 'Férias do Rio', destination: 'Rio de Janeiro, RJ', budget: 5000, spent: 2250, percent: 45, onPressed: () {})
BudgetSummary(budget: 5000, spent: 2250, balance: 2750, percent: 45)
```
`AppModal.show(context, title: 'Excluir despesa', message: 'Esta ação não poderá ser desfeita.', variant: ModalVariant.danger, confirmLabel: 'Excluir')` retorna `Future<bool?>`. Só executar exclusão se resultado == true.

## Contrato para Scenes
Receber valores do ViewModel e callbacks; não consultar API nos widgets. Percentual é recebido do servidor/ViewModel, não calculado a partir dos valores monetários pelo componente. Barra limitada visualmente a 100%, texto mantém valor real. Valores de moeda em reais, não centavos. Não duplicar componentes desvinculados do Figma: parametrizar ou compor. TextEditingController e FocusNode fornecidos pela Scene são de responsabilidade dela. Dropdown exige opções com valores únicos. Callbacks nulos desabilitam controles. Use largura limitada para botões expandidos.

## Referências e decisões
Estrutura inspirada no lib.zip do professor (tokens, theme, components; ThemeExtension e factory; construtores nomeados e enum/switch). Paleta baseada na captura de Foundations e contexto anterior. Dimensões, escala tipográfica e raios são aproximações centralizadas, pois não há exportação completa de variáveis Figma. Fonte padrão Flutter (não foi fornecido arquivo/licença Bore). Ícones Material nativos aproximam Lucide sem dependência extra. Controles nativos podem divergir visualmente do Figma. Tema claro apenas. Danger e auxiliares foram adicionados para confirmação, login, estados e composição. Nenhum backend ou Sample completo nesta entrega.

## Verificação
O ambiente de geração não dispõe do SDK Flutter/Dart. Testes foram escritos, mas não executados; análise e formatação devem ser executadas localmente antes de integrar. Validar também variantes, tamanhos e fidelidade visual no futuro Sample. RadioListTile usa a API de grupo legada, ainda disponível no Flutter alvo; pode emitir aviso de depreciação. SDK alvo do projeto: Flutter 3.47 / Dart 3.13.
