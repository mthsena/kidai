---
name: development
description: Boas práticas genéricas de desenvolvimento Flutter/Dart (arquitetura, estilo de código, UI, estado e design system). Complementa a business quando ela não responde; nunca contém nada específico do projeto e nunca se sobrepõe à business.
---

## 1. Arquitetura e Ambiente

- Sempre utilize Flutter via FVM: `fvm flutter`.
- Sempre siga boas práticas de Clean Code e Clean Architecture.
- Sempre aplique modularização no projeto.
- Evite código duplicado.

**Estrutura de Pastas e Responsabilidades:**

| Pasta | Responsabilidade |
|---|---|
| `services` | Implementações técnicas (API, storage, banco de dados, hardware) |
| `repositories` | Persistência e manipulação de modelos/entidades |
| `cubits` | Gerenciamento de estado da aplicação |
| `screens` | Telas da aplicação |
| `widgets` | Componentes visuais da tela |
| `injections` | Instâncias e injeção de dependências |
| `models` | Modelos/entidades de dados anêmicos |

**Estrutura base:**
`commons` são módulos compartilhados com funcionalidades técnicas do núcleo da aplicação.
`features` são módulos isolados com funcionalidades específicas do negócio da aplicação.
- O `x` abaixo nos arquivos dart deve ser substituído pelo contexto ou ação a que se refere, ex: auth_login_screen.dart.

```
lib/
  features/
    feature_name/
      cubits/
        feature_name_x_cubit.dart
      screens/
        feature_name_x_screen.dart
      repositories/
        feature_name_x_repository.dart
      services/
        feature_name_x_service.dart
      widgets/
        feature_name_x_widget.dart
      models/
        feature_name_x_model.dart
      injections/
        feature_name_x_injection.dart
  commons/
    ...igual a features
```

---

## 2. Dart, Estilo de Código e Controle de Fluxo

- Nunca utilize `null` ou lógica baseada em `null`. Todo o código deve seguir null safety, sem exceções.
- Evite completamente tipos nullable.
- Sempre utilize tipagem forte. Evite `dynamic` e `var`, exceto em mappers `Map<>|List<>` e variantes.
- Prefira dados imutáveis (`final` ou `const`) sempre que possível. Maximize o uso de `const` para performance.
- Nunca comente o código. Nomes de variáveis e funções devem ser autoexplicativos.
- Crie testes de unidade automatizados simples, reutilizáveis e consistentesc com a mesma estrutura de pastas e responsabilidades do projeto.
- Sempre utilize parâmetros nomeados como `required`.
- Ao criar uma nova classe, declare as propriedades acima do construtor.
- Sempre utilize trailing comma em construtores e parâmetros.
- Nunca use `=>` para manter a padronização dos blocos. Prefira blocos com `{}` para manter consistência e legibilidade.
- Evite excesso de linhas em branco entre blocos de código.
- Nunca utilize `if/else` aninhados. Prefira early return com `if`.
- Nunca deixe `if` sem chaves `{}`.
- Nunca utilize textos/strings de fallback hardcoded.
- Sempre utilize `fromMap|toMap|empty` para parsear dados de models.
- Registre logs e eventos, evite logs genéricos e irrelevantes, para que sejam usados em ferramentas de monitoramento, observabilidade e análise de problemas.

---

## 3. UI, Componentização e Widgets

- Cada widget/componente deve estar em seu próprio arquivo.
- Componentes visuais devem ser preferencialmente `StatelessWidget` (dumb widgets), focados apenas na apresentação.
- O método `build` deve apenas montar a UI. Nenhuma lógica de negócio deve existir no `build`. Processamentos devem ocorrer fora da UI.
- Evite criar variáveis dentro do método `build`.
- Evite lógicas condicionais complexas dentro do `build`.
- Ao usar `if` dentro de listas de widgets, utilize o padrão: `if (condition) ...[]`.
- Em `StatelessWidget`, sempre utilize tipos primitivos e callbacks tipados, evitando dependências externas desnecessárias.
- Nunca instancie ou busque dependências diretamente dentro de componentes (ex: `injection.get`). Dados e ações devem vir sempre via construtor.
- `StatelessWidget` não deve gerenciar estado nem possuir listeners ou builders.
- Nunca crie funções que retornam widgets dentro de widgets. Sempre crie um `StatelessWidget` em arquivo separado.
- Utilize tear-off quando necessário, para evitar boilerplate.
- Evite componentizar widgets muito pequenos ou que são usados só em um lugar.
- Componentes complexos ou seções de tela devem ser extraídos para a pasta `widgets` do módulo correspondente.
- `StatefulWidget` deve ser usado apenas em screens, com exceção de casos específicos com widgets reutilizáveis de estado simples.
- Respeite o ciclo de vida de `StatefulWidget`, especialmente ao utilizar dependências que precisam ser descartadas.

---

## 4. Gerenciamento de Estado e Reatividade

- Screens são responsáveis pelo gerenciamento de estado. Toda lógica de estado deve ser controlada nas screens.
- Sempre usar estados explícitos.
- Utilize sempre cubit para gerenciar estado de dados vindos de repositórios.
- Utilize um cubit por use case. Cada função do repositório deve ter um cubit dedicado.
- Nunca utilize o repository diretamente na screen. Sempre utilize o cubit.
- Use `NotifierCubit` como wrapper de cubits para gerenciar estados.
- Use `NotifierBuilder` para reatividade de UI baseada em estado.
- Use `NotifierListener` para eventos únicos como navegação e exibição de mensagens.
- Use `NotifierState` para gerenciar o status e valores dos estados.
- Use `NotifierFailure` para lançar exceções e `try/catch` apenas nos repositories e services para tratamento de erros.

---

## 5. Design System e Padrões de Layout

- Todos os valores de UI (cores, fontes, espaçamentos e demais) devem vir de `lib/commons/theme`.
- Nunca utilize valores mágicos.
- Tudo que parecer parte do design system deve estar ou ser criado em `lib/commons/theme`.
- Widgets reutilizáveis globais, reconhecidos como parte do design system, devem ficar em `lib/commons/theme/widgets`.
- Seja disruptivo e inovador ao criar as telas, com um toque conservador e corporativo.
- Mantenha consistência em toda a UI.
- Utilize mobile-first e mantenha a responsividade.
- Foque na experiência do usuário, evite design cheio de animações com poluição visual.
- Pequenas animações suaves e sutis são bem vindas.
- Padrões visuais obrigatórios:
  - Inputs com labels e ícones prefixados.
  - Botões modernos, em formulários só com labels, e botões de ação só com ícones.
  - Utilizar `skeletonizer` para loading de conteúdo, listas ou textos, e spinner apenas para botões.
