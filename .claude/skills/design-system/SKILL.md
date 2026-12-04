---
name: design-system
description: Reutiliza e revisa tokens, tema, componentes reutilizáveis, variantes e telas Flutter do TripBudget seguindo o Figma e os padrões do Design System do professor. Use ao criar ou modificar UI.
---
# Design System TripBudget

## Referência e limites
O ZIP `lib.zip` do professor contém `tokens/`, `theme/` e `components/`, não o aplicativo MVVM completo. Reproduzir seus padrões estruturais, não suas cores, textos ou componentes financeiros específicos. O MCP Figma não está configurado. Consultar screenshots exportados e o código existente; pedir frames/valores ausentes, sem inventar tokens.

## Organização
Já existe pacote independente `design_system/`, com `lib/tokens/`, `lib/theme/`, `lib/components/` e exportador `lib/design_system.dart`. Preservar a estrutura e APIs existentes. App e Sample usam `tripbudget_design_system: {path: ../design_system}` e import `package:tripbudget_design_system/design_system.dart`. Inspecionar assinaturas reais antes de usar. Tokens: `app_colors.dart`, `app_spacing.dart`, `app_radius.dart`, `app_typography.dart`; `app_durations.dart` apenas se necessário. Usar classes `abstract final` com constantes estáticas, como na referência. Mapear valores e nomes reais do Figma. Não impor os valores numéricos do professor.

Tema: `AppTheme` com método estático `light()` e construção centralizada de `ThemeData`, Material 3, ColorScheme, TextTheme e temas de botões, inputs, cards, navegação e diálogos. Não implementar tema escuro sem aprovação. Usar `AppSemanticColors extends ThemeExtension<AppSemanticColors>` para cores sem slot adequado no ColorScheme; implementar `factory fromPalette`, `copyWith`, `lerp` e extensão de BuildContext, como no professor. Adaptar semântica a sucesso, alerta, erro e texto secundário conforme Figma.

## Criação e reutilização (Factory)
- Referência `components/app_button.dart`: `AppButton`, `AppButton.secondary`, `AppButton.text` são construtores nomeados const; enum `AppButtonVariant` e switch selecionam FilledButton, OutlinedButton ou TextButton. Compartilham conteúdo privado `_Content`. Adaptar às variantes efetivamente desenhadas no TripBudget; não acrescentar variante text só por existir na referência.
- Referência `components/state_view.dart`: construtores nomeados `StateView.loading`, `.empty`, `.error` configuram enum privado e compartilham layout; ação de retry recebida por callback. Usar indicadores nativos estilizados.
- Referência `theme/app_semantic_colors.dart`: `factory AppSemanticColors.fromPalette` cria objeto a partir da paleta. `AppTheme.light()` é método estático de criação. Não chamar construtores nomeados const de construtores factory nem afirmar que são Factory Method GoF. Se a disciplina exigir Factory Method formal, validar antes de adicionar abstrações.
- Criar APIs de componentes com parâmetros tipados, construtores const quando possível, enums para variantes e seleção interna por switch. Não duplicar widgets para cada variante. Usar `factory` quando a criação realmente exigir lógica de construção/seleção; não forçar em todos os widgets.
- Referência `Gap`: construtores nomeados vinculados a AppSpacing; `MoneyText`: enums de tom/tamanho; `PasswordField`: StatefulWidget para estado visual local. Usar essas ideias quando pertinentes.

## Componentes e telas
Reutilizar Text Field, Button, TripCard, Category Chip, ExpenseCard, Dropdown, Checkbox, Radio Button, Switch, Progress Bar, Alert, Modal, Bottom Navigation, App Bar e Empty State conforme Figma. Reutilizar resumo financeiro onde necessário. Login concluído no Figma usa os mesmos inputs/botões e campo de senha com visibilidade local. Reutilizar formulários para edição, modal para confirmar exclusão e disponibilizar logout. Exibir alertas financeiros conforme contrato (80% e 100%), sem bloquear despesas; limitar somente a barra visual. Usar dados derivados do servidor, não recalcular totais nos widgets. Não adicionar telas ou componentes fora do escopo sem autorização.

Widgets devem receber dados, estado e callbacks; não acessar API, repositories ou executar regras de negócio. Views conectam Provider/ViewModel aos componentes. Botão desabilitado por callback nulo ou carregamento, evitando duplo envio, conforme AppButton do professor. Usar Theme.of(context), tokens e cores semânticas; evitar valores visuais repetidos. Preferir widgets nativos, Semantics e layout responsivo; não fixar dimensões de tela do Figma no aplicativo inteiro.

## Fluxo de trabalho
1. Inspecionar código existente, catálogo validado e screenshots; listar componentes necessários.
2. Não recriar biblioteca ou Sample. Se houver lacuna, propor alteração mínima e compatível na biblioteca e demonstrá-la no Sample; pedir aprovação para mudança visual.
3. Reutilizar componentes nas Views, respeitando MVVM e estados do ViewModel.
4. Rodar dart format, flutter analyze e testes de widgets pertinentes. Verificar estados, callbacks, overflow e fidelidade ao Figma. Reportar divergências e decisões pendentes; não alegar testes executados sem execução.
