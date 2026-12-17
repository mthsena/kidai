# Regras Gerais do Projeto

- Regras obrigatórias a serem respeitadas e utilizadas no projeto.

---

## 1. Rules

- As skills seguem uma hierarquia de prioridade. Em caso de conflito, a de nível mais alto sempre prevalece.
- Toda regra ou definição específica do projeto deve ser registrada na business.
- O que a development ou os helpers orientarem e contrariar a business deve ser ignorado em favor da business.
- Antes de executar qualquer solicitação, verificar sua compatibilidade com as regras e skills existentes.
- Identificar novas definições, alterações, dependências ou conflitos que possam impactar as regras de negócio, desenvolvimento, design ou outras partes do projeto.
- Caso a solicitação envolva definições ausentes, incompletas ou conflitantes com a documentação existente, interromper a implementação e informar ao solicitante as lacunas, os impactos e os documentos que precisam ser atualizados.
- Solicitar autorização explícita antes de realizar qualquer alteração relacionada às definições identificadas.
- Após a autorização, atualizar primeiro as regras e Skills afetadas, garantindo consistência, reaproveitamento e ausência de redundâncias, e somente depois executar a implementação.
- Solicitações integralmente cobertas pelas definições existentes podem ser executadas normalmente.
- Nunca introduzir ou modificar regras, padrões ou comportamentos do projeto sem garantir sua sincronização com a documentação correspondente.
- Nunca gere imagens, vídeos ou rode/build o projeto para mostrar resultados ou que funcionou, a validação é feita manualmente.
- Commits são feitos diretamente na branch `main`, sem criar branches.
- Mensagens de commit nunca incluem a linha `Co-Authored-By` nem outra atribuição de co-autoria.
- Commitar e fazer push somente quando o responsável pedir.

## 2. Skills

1. `.claude/skills/business/` — dona da verdade, vem em primeiro lugar acima de tudo. O `SKILL.md` dita produto, regras de negócio, arte, arquitetura, roadmap e qualquer definição específica do projeto. A pasta também tem `references/`, com referências permanentes (imagens e dicas), e `artifacts/`, com arquivos temporários que mudam sempre (relatórios de validação, histórico de entregas, catálogo de assets). Deve ser atualizada sempre que o projeto precisar, seguindo as regras da seção 1. Consultar sempre primeiro.
2. `.claude/skills/development/SKILL.md` — complemento da business com dicas e boas práticas genéricas de desenvolvimento. Usar quando a business não tiver resposta. É intocável: somente o responsável pode alterá-la. Nunca editar, mesmo para sincronizar regras; registrar adaptações do projeto na business.
3. `.claude/skills/helpers/**/SKILL.md` — skills de ferramentas e habilidades extras, genéricas ou específicas do projeto. Usar como apoio técnico, sempre abaixo da business e da development.
