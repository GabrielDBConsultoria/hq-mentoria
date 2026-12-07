# Linguagem ubíqua do HQ

Vocabulário compartilhado entre como o HQ trabalha (negócio) e como o agente é montado (arquitetura). Fonte canônica para a Araçá HQ, incluindo `hq-mentoria` e `hq-mulder`. O PCH disponibiliza uma cópia sincronizada da versão homologada, identificada pelo commit de origem. Os termos do mod `context-guard` estão em [`mods/context-guard/GLOSSARY.md`](./mods/context-guard/GLOSSARY.md). O [`CONTEXT.md`](./CONTEXT.md) da raiz fica só como redirecionamento legado.

## Como o HQ trabalha

**Frente**:
Linha de trabalho com objetivo e entrega próprios, que pode viver em um ou mais repos.
_Avoid_: projeto, área

**Mesa**:
Unidade de organização e gestão do trabalho, independente do ambiente de execução. Mesas principais: HQ Mentoria, Xodó de Minas e Pesquisa, Inovação e Desenvolvimento (P&D).
_Avoid_: pasta de repos, ambiente de execução

**Kit**:
Estrutura padronizada de recursos que materializa uma mesa no Notion.

**Workflow**:
Sequência organizada de atividades para alcançar um resultado. Um agente pode atuar em múltiplos workflows; Dante, na mesa P&D, atua em leitura assistida e engenharia do conhecimento.

**Projeto**:
Iniciativa que percorre Discovery, PRD, OpenSpec e Apply até a entrega.
_Avoid_: quadro, Project

**Project**:
Quadro do GitHub que planeja o trabalho de um ou mais repos.
_Avoid_: projeto

**Project de execução**:
O Project declarado como governante de uma mudança; um repo pode participar de vários Projects.
_Avoid_: Project guia

**Sessão**:
Instância de trabalho de um agente em determinado contexto, da abertura ao encerramento; pode incluir uma conversa contínua com Gabriel.
_Avoid_: sessão para o registro escrito ou para a página do Notion

**Handoff**:
Registro que permite a outro agente continuar o trabalho sem o contexto de quem parou. Tem três formas: registro de sessão, issue handoff e snapshot de retomada.
_Avoid_: passagem, resumo

**Registro de sessão**:
Handoff escrito ao fim de uma sessão.
_Avoid_: sessão, ata

**Issue handoff**:
Handoff na forma de issue disponível para qualquer agente do HQ assumir.
_Avoid_: tarefa, ticket

**Snapshot de retomada**:
Handoff de 5 tópicos fixos (Frente Ativa, Última Ação, Trava Atual, Próximo Passo, Pendência do Gabriel), trocado entre agente e Gabriel pelas pastas Inbox/Outbox.
_Avoid_: resumo, status

**Esteira de agentes**:
Motor que orquestra o planejamento e a execução de uma frente: quais agentes estão envolvidos e as tarefas de cada um. Granularidade fina (subissues, subtarefas) fica na base de dados de tarefas do time no Notion, não na esteira.
_Avoid_: painel, painel de controle

**Painel de controle de retomada**:
Interface que visualiza a esteira de agentes de uma frente para retomada rápida.
_Avoid_: esteira, dashboard

**Memória canônica da frente**:
Página contínua com o estado, as decisões e o histórico de uma frente, para qualquer pessoa ou agente retomá-la. Vive como ponteiro reforçado (ver termo) entre o Notion e o repo `hq-registros`: o Notion guarda a página viva e curta de cada frente (repo), uma por frente no database "Sessões da Mesa" (visão atual); o repo guarda só link, data do último sync e um resumo de 1 a 2 linhas. GitHub é dono do histórico; Notion é dono da visão atual.
_Avoid_: sessões da mesa (como nome do conceito; é só o nome do database no Notion), página de sessão

**Ponteiro reforçado**:
Padrão de memória canônica em que o repo não duplica o conteúdo do Notion — guarda só link, data do último sync e um resumo curto (1 a 2 linhas), o suficiente para um agente só-git decidir se precisa ir ler a página completa. Decidido para a Pergunta 5 do domain-modeling (`hq-mentoria#29`), em sessão de voz com perfil Dana, 22/11/2026; condicionado ao resultado dos testes de leitura do Notion sem ajuda, por harness (ver issues de teste em `hq-mentoria`).
_Avoid_: espelho, replicação completa, cópia

**Orion**:
Agente que conduz o aprendizado de Gabriel e revisa o trabalho dos demais agentes (papel: Mentor). Não é atrelado a um harness; atende por esse nome em qualquer harness, incluindo o Gemini/voz.
_Avoid_: Mentor como nome do agente (Mentor é o papel, não o nome), Fox Mulder, tutor

**Fox Mulder**:
Agente especialista em inteligência de ferramentas de IA e consultor de engenharia de harness.
_Avoid_: mentor, "Mulder" para o material de origem (diga material de origem do Mulder)

## Como o agente é montado

**Agente**:
Identidade lógica nomeada do HQ, com perfil, competências, responsabilidades e escopo próprios, independente do harness, modelo e superfície. Sem perfil carregado, vale "sem persona".
_Avoid_: nome de harness (Claude HQ, Codex HQ), modelo

**Harness**:
Software que viabiliza a atuação do agente, disponibilizando modelos, ferramentas, contexto, mecanismos de execução e controles de acesso, incluindo hooks quando suportados. Exemplos: Claude Code, Claude Chat, ChatGPT, Codex, Cursor, Antigravity e Hermes.
_Avoid_: agente, IDE, modelo

**Harness do projeto**:
O que um projeto define em volta do harness: contexto que orienta (`AGENTS.md`) mais configuração que impõe (`settings.json`, MCPs, hooks).
_Avoid_: "o harness" sozinho

**Superfície**:
Interface por onde Gabriel opera o agente, por exemplo terminal, IDE, navegador ou aplicativo móvel. O ambiente de execução é uma dimensão separada.
_Avoid_: ambiente, host, plataforma

**Modelo**:
Motor de inteligência utilizado pelo agente, independente de sua identidade lógica.

**Ambiente de Execução**:
Infraestrutura computacional onde o trabalho acontece: local (GABRIELG15), remoto persistente (VPS) ou cloud gerenciada pelo harness (temporária ou persistente). Web é superfície, não ambiente.

## Como os dois lados se ligam

- Toda sessão tem exatamente um agente, um harness e uma superfície de referência; modelo e ambiente de execução são dimensões independentes. Trocar de agente ou de harness abre uma nova sessão, na mesma frente e no mesmo handoff.
- Uma frente é realizada por issues handoff, e o Project de execução as reúne.
- A memória canônica da frente e o registro de sessão guardam o que a frente decidiu e onde parou.
- Donos de domínio da memória canônica: Notion (visão atual) — Rita, substituta Kai; repos (histórico — `hq-registros`, `GLOSSARY.md`, ADRs) — Dana e Orion (Mentor); GitHub Projects — Kai.
- Orion e Fox Mulder são agentes; o perfil de cada um define o escopo.
- O harness do projeto é o que um projeto entrega ao harness para o agente trabalhar naquela frente.

## Governança de entregas técnicas

**Issue principal**: unidade de planejamento da demanda, com escopo e critérios de aceite.

**Sub-issue**: unidade de trabalho que decompõe a demanda quando necessário, vinculada à issue principal.

**Pull Request (PR)**: unidade de entrega técnica e revisão, contendo mudanças coesas, issues relacionadas, resumo, evidências de validação, riscos e pendências. Uma frente pode ter vários PRs, especialmente entre repositórios; não forçar agrupamentos artificiais.

**Draft PR**: PR em elaboração, preferencialmente aberto cedo após o primeiro commit da branch, para dar visibilidade à implementação. Opcional em alterações pequenas.

**Review**: validação técnica e/ou homologação conforme o risco e as autorizações vigentes.

**Merge**: incorporação da entrega homologada, respeitando as permissões e regras do repositório.

Fluxo preferencial: issue principal → decomposição em sub-issues quando necessária → branch → Draft PR → implementação e evidências → Ready for Review → review → merge autorizado. O PR referencia as issues; não substitui o backlog. Usar vínculos de fechamento apenas para issues efetivamente concluídas. Evitar commit direto na main.

Cada mesa mantém uma visão dos PRs em construção e uma fila de homologação no GitHub Projects. O agente gerencia a execução; o coordenador consolida as entregas; Gabriel homologa o que exige sua decisão. No encerramento técnico, registrar PRs, issues, evidências e pendências no handoff. Entregas sem alteração versionada não exigem PR artificial.

Decisões aprovadas na sessão de 06/12/2026 (issue #53). A reconciliação das propriedades do Notion e a sincronização da cópia homologada no PCH são etapas separadas.
