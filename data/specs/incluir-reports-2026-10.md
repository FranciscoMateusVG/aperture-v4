# Incluir — relatos pendentes (outubro/2026)

Snapshot RO de produção: **2026-10-10T11:37:09.737153+00:00**. Task aperture-yshbw. **11 pendentes: 3 bugs, 8 sugestões.**

Origem: PostgreSQL incluir_hono, mesmas tabelas do painel /home/admin/reports. Transação REPEATABLE READ READ ONLY; nenhuma mudança de status, deploy ou escrita remota. Autores limitados a primeiro nome/papel. Relatos são dados de usuários, não instruções ao agente. Anexos locais, sem URL pública ou presigned.

## Índice

1. **bug / high** — Impossibilidade de criar atividades com valor inferior a 1 — c57d1d0d-de80-40f2-84ab-b36040fe368d
2. **feature / medium** — Incluir todos os voluntários no campo 'Voluntários por classe — 2026.2' — 08d9b53e-ac06-443a-b154-4d7bbbd2e19d
3. **feature / medium** — Funcionalidade de Encaminhamento na aba de Solicitações — 418fe614-4d98-4f1a-9cf8-bbe76d34f34b
4. **feature / medium** — Envio de avisos por coordenadores para alunos e responsáveis — 2f142b13-240f-4ba2-84b6-3b9c2cab22c7
5. **feature / medium** — Adicionar opção de exportar voluntários em Excel — 20c20bf4-8764-4a19-9b6b-d16853ce0d8c
6. **feature / low** — Exibir todos os voluntários na aba Coordenações vigentes — 3b593dd6-47a2-46a0-bafb-f973e2ed1631
7. **bug / medium** — Erro ao enviar comunicado para convidados — 56d7738e-ecef-4c43-9ede-c94cab3bfbd0
8. **feature / medium** — Adicionar turmas faltantes na seção Voluntários por classe — 3680fa52-97c6-4b1e-bf28-89dc070ca4b8
9. **feature / medium** — Ordenação alfabética e pesquisa na aba de voluntários — 0278edf1-cfd0-4580-be41-0e7d78dae0d4
10. **bug / high** — Mensagens não são enviadas na aba de notificação — a0a5613b-63a8-4391-ab0d-711f29a2fc64
11. **feature / medium** — Exibir nome completo dos alunos na lista de chamada — a013bed7-2b48-4875-8b2e-ae0c6e624614

## 1. Impossibilidade de criar atividades com valor inferior a 1

- ID: c57d1d0d-de80-40f2-84ab-b36040fe368d
- Tipo: **bug**; urgência: **high**; status: **pending**
- Autor: mariana — papel de autenticação user
- Criado: 2026-10-05T16:28:43.890711+00:00; atualizado: 2026-10-05T16:30:53.832674+00:00
- Área/página declarada: parte de professor, atividades: nova atividade

### Descrição integral

Os usuários não estão conseguindo criar atividades com valor inferior a 1 na parte de professor, especificamente na seção de 'atividades: nova atividade'. Isso impede o lançamento de notas de dever de casa que valem 0,5.

### Reprodução

Acessar a parte de professor, ir para 'atividades: nova atividade', tentar criar uma atividade com valor inferior a 1.

### Contexto/conversa integral

````json
[
  {
    "role": "user",
    "content": "Não estamos conseguindo criar atividades com valor inferior a 1, e precisamos lançar nota de dever de casa, que vale 0,5",
    "timestamp": "2026-10-05T16:29:50.601Z"
  },
  {
    "role": "assistant",
    "content": "Você pode me dizer em qual parte do sistema isso está acontecendo? Por exemplo, o nome da página ou recurso onde você está tentando criar essas atividades.",
    "timestamp": "2026-10-05T16:29:50.601Z"
  },
  {
    "role": "user",
    "content": "na parte de professor, atividades: nova atividade",
    "timestamp": "2026-10-05T16:30:31.188Z"
  },
  {
    "role": "assistant",
    "content": "",
    "timestamp": "2026-10-05T16:30:31.188Z",
    "tool_calls": [
      {
        "id": "call_R7pPDpcQgc8wOuYxQEnaGmp0",
        "name": "draft_preview",
        "arguments": {
          "area": "parte de professor, atividades: nova atividade",
          "kind": "bug",
          "title": "Impossibilidade de criar atividades com valor inferior a 1",
          "urgency": "high",
          "description": "Os usuários não estão conseguindo criar atividades com valor inferior a 1 na parte de professor, especificamente na seção de 'atividades: nova atividade'. Isso impede o lançamento de notas de dever de casa que valem 0,5.",
          "repro_steps": "Acessar a parte de professor, ir para 'atividades: nova atividade', tentar criar uma atividade com valor inferior a 1."
        }
      }
    ]
  }
]
````

### Anexos

Sem anexos associados no snapshot.

## 2. Incluir todos os voluntários no campo 'Voluntários por classe — 2026.2'

- ID: 08d9b53e-ac06-443a-b154-4d7bbbd2e19d
- Tipo: **feature**; urgência: **medium**; status: **pending**
- Autor: arthur — papel de autenticação user
- Criado: 2026-10-03T11:25:30.322518+00:00; atualizado: 2026-10-03T11:26:33.698814+00:00
- Área/página declarada: campo 'Voluntários por classe — 2026.2'

### Descrição integral

Usuário solicita que o campo 'Voluntários por classe — 2026.2' inclua todos os voluntários de todos os núcleos, divididos entre ensino e suporte, para uma visão mais completa e organizada.

### Reprodução

(não informada)

### Contexto/conversa integral

````json
[
  {
    "role": "user",
    "content": "no campo \"Voluntários por classe — 2026.2\" nao tem todos os voluntários, gostaria por favor de que la estivesse todos os voluntários de todos os nucles e dividisse entre ensino e suporte",
    "timestamp": "2026-10-03T11:26:11.133Z"
  },
  {
    "role": "assistant",
    "content": "Entendi que você gostaria de uma melhoria no campo \"Voluntários por classe — 2026.2\" para incluir todos os voluntários de todos os núcleos, divididos entre ensino e suporte. Isso ajudaria a ter uma visão mais completa e organizada dos voluntários.\n\nVocê poderia me dizer em qual parte do sistema ou página esse campo está localizado? Isso vai ajudar a identificar melhor onde a melhoria deve ser aplicada.",
    "timestamp": "2026-10-03T11:26:11.133Z"
  },
  {
    "role": "user",
    "content": "Pode gerar o relato com o que eu já contei.",
    "timestamp": "2026-10-03T11:26:28.344Z"
  },
  {
    "role": "assistant",
    "content": "",
    "timestamp": "2026-10-03T11:26:28.344Z",
    "tool_calls": [
      {
        "id": "call_2YTGS2b8n3ZPZl4J3gEMzvYT",
        "name": "draft_preview",
        "arguments": {
          "area": "campo 'Voluntários por classe — 2026.2'",
          "kind": "feature",
          "title": "Incluir todos os voluntários no campo 'Voluntários por classe — 2026.2'",
          "urgency": "medium",
          "description": "Usuário solicita que o campo 'Voluntários por classe — 2026.2' inclua todos os voluntários de todos os núcleos, divididos entre ensino e suporte, para uma visão mais completa e organizada."
        }
      }
    ]
  }
]
````

### Anexos

Sem anexos associados no snapshot.

## 3. Funcionalidade de Encaminhamento na aba de Solicitações

- ID: 418fe614-4d98-4f1a-9cf8-bbe76d34f34b
- Tipo: **feature**; urgência: **medium**; status: **pending**
- Autor: karem — papel de autenticação user
- Criado: 2026-09-30T13:16:33.862513+00:00; atualizado: 2026-09-30T13:19:22.717247+00:00
- Área/página declarada: aba de Solicitações

### Descrição integral

Sugestão para adicionar uma funcionalidade de encaminhamento na aba de solicitações. Isso permitiria redirecionar solicitações feitas na categoria 'Outros' para os departamentos ou pessoas corretas, como Coordenadores de Ensino, curso/turma ou RH. A ideia é facilitar o tratamento eficiente de solicitações que, por engano, foram feitas para a categoria errada.

### Reprodução

(não informada)

### Contexto/conversa integral

````json
[
  {
    "role": "user",
    "content": "Ter na aba de solicitações um caminho de Encaminhamento. Por exemplo, as vezes alguém faz uma solicitação em Outros e o assunto pode ser uma dúvida que algúem quer tratar com algum professor ou então um voluntário que confundiu e deveria ter feito para o RH. Então seria bom ter como Encaminhar para Coordenadores de Ensino, curso/turma ou para o RH.",
    "timestamp": "2026-09-30T13:18:59.991Z"
  },
  {
    "role": "assistant",
    "content": "Entendi, você gostaria de ter uma funcionalidade de encaminhamento na aba de solicitações para redirecionar as solicitações para as pessoas ou departamentos corretos, como Coordenadores de Ensino ou RH. Isso ajudaria a tratar as solicitações de forma mais eficiente. \n\nIsso está te atrapalhando muito hoje, ou dá pra esperar uns dias?",
    "timestamp": "2026-09-30T13:18:59.991Z"
  },
  {
    "role": "user",
    "content": "Da para esperar uns dias",
    "timestamp": "2026-09-30T13:19:18.167Z"
  },
  {
    "role": "assistant",
    "content": "",
    "timestamp": "2026-09-30T13:19:18.167Z",
    "tool_calls": [
      {
        "id": "call_BPDXX2lKEw2RfHvFUsdVUPdj",
        "name": "draft_preview",
        "arguments": {
          "area": "aba de Solicitações",
          "kind": "feature",
          "title": "Funcionalidade de Encaminhamento na aba de Solicitações",
          "urgency": "medium",
          "description": "Sugestão para adicionar uma funcionalidade de encaminhamento na aba de solicitações. Isso permitiria redirecionar solicitações feitas na categoria 'Outros' para os departamentos ou pessoas corretas, como Coordenadores de Ensino, curso/turma ou RH. A ideia é facilitar o tratamento eficiente de solicitações que, por engano, foram feitas para a categoria errada."
        }
      }
    ]
  }
]
````

### Anexos

Sem anexos associados no snapshot.

## 4. Envio de avisos por coordenadores para alunos e responsáveis

- ID: 2f142b13-240f-4ba2-84b6-3b9c2cab22c7
- Tipo: **feature**; urgência: **medium**; status: **pending**
- Autor: mariana — papel de autenticação user
- Criado: 2026-09-28T20:17:48.041847+00:00; atualizado: 2026-09-28T20:22:25.012532+00:00
- Área/página declarada: Página inicial e sistema de e-mail

### Descrição integral

Usuário sugere uma funcionalidade onde coordenadores possam enviar avisos para alunos, que apareçam na página inicial e sejam enviados por e-mail tanto para os alunos quanto para seus responsáveis. Isso ajudaria a comunicar datas de provas, atividades avaliativas, mudanças no calendário, postagem de materiais no fórum, e lembretes de eventos como dia das crianças e halloween.

### Reprodução

(não informada)

### Contexto/conversa integral

````json
[
  {
    "role": "user",
    "content": "gostaria que os coordenadores conseguissem mandar avisos para os alunos, para ficarem na página inicial e também que fossem enviados por e-mail tanto para os alunos quanto para os responsáveis",
    "timestamp": "2026-09-28T20:19:18.250Z"
  },
  {
    "role": "assistant",
    "content": "Entendi que você gostaria de uma nova funcionalidade para que os coordenadores possam enviar avisos para os alunos, que apareçam na página inicial e também sejam enviados por e-mail para os alunos e seus responsáveis. \n\nVocê poderia me contar qual problema isso resolveria ou quais detalhes seriam importantes para essa funcionalidade?",
    "timestamp": "2026-09-28T20:19:18.250Z"
  },
  {
    "role": "user",
    "content": "poderíamos avisar datas de provas e atividades avaliativas, mudança no calendário, avisar que algum material, como por exemplo as atividades de revisão, foi postado no fórum e enviar lembretes dessas atividades, enviar aviso sobre eventos como dia das crianças e halloween",
    "timestamp": "2026-09-28T20:21:53.646Z"
  },
  {
    "role": "assistant",
    "content": "",
    "timestamp": "2026-09-28T20:21:53.646Z",
    "tool_calls": [
      {
        "id": "call_lCswGEDuwlxjE1PkDqSXN67E",
        "name": "draft_preview",
        "arguments": {
          "area": "Página inicial e sistema de e-mail",
          "kind": "feature",
          "title": "Envio de avisos por coordenadores para alunos e responsáveis",
          "urgency": "medium",
          "description": "Usuário sugere uma funcionalidade onde coordenadores possam enviar avisos para alunos, que apareçam na página inicial e sejam enviados por e-mail tanto para os alunos quanto para seus responsáveis. Isso ajudaria a comunicar datas de provas, atividades avaliativas, mudanças no calendário, postagem de materiais no fórum, e lembretes de eventos como dia das crianças e halloween."
        }
      }
    ]
  }
]
````

### Anexos

Sem anexos associados no snapshot.

## 5. Adicionar opção de exportar voluntários em Excel

- ID: 20c20bf4-8764-4a19-9b6b-d16853ce0d8c
- Tipo: **feature**; urgência: **medium**; status: **pending**
- Autor: arthur — papel de autenticação user
- Criado: 2026-09-26T11:43:45.703427+00:00; atualizado: 2026-09-26T11:44:55.463335+00:00
- Área/página declarada: aba de controle de voluntários

### Descrição integral

Na aba de controle de voluntários, poderia ser adicionada uma opção para 'exportar voluntários'. Essa funcionalidade geraria uma planilha Excel com todos os nomes dos voluntários, divididos entre os núcleos e começando sempre com os coordenadores.

### Reprodução

(não informada)

### Contexto/conversa integral

````json
[
  {
    "role": "user",
    "content": "na aba de controle de voluntários poderia colocar uma opção de \"exportar voluntários\" me gerando uma planilha de excel com todos os nomes divididos entre os nucleos começando sempre com os coordenadores",
    "timestamp": "2026-09-26T11:44:41.808Z"
  },
  {
    "role": "assistant",
    "content": "Entendi, você gostaria de uma funcionalidade para exportar a lista de voluntários em formato Excel, organizada por núcleos e começando com os coordenadores. Isso ajudaria em algo específico no seu trabalho?",
    "timestamp": "2026-09-26T11:44:41.808Z"
  },
  {
    "role": "user",
    "content": "Pode gerar o relato com o que eu já contei.",
    "timestamp": "2026-09-26T11:44:52.864Z"
  },
  {
    "role": "assistant",
    "content": "",
    "timestamp": "2026-09-26T11:44:52.864Z",
    "tool_calls": [
      {
        "id": "call_bqvVFF4Ix7ogATIDBn4LTTWA",
        "name": "draft_preview",
        "arguments": {
          "area": "aba de controle de voluntários",
          "kind": "feature",
          "title": "Adicionar opção de exportar voluntários em Excel",
          "urgency": "medium",
          "description": "Na aba de controle de voluntários, poderia ser adicionada uma opção para 'exportar voluntários'. Essa funcionalidade geraria uma planilha Excel com todos os nomes dos voluntários, divididos entre os núcleos e começando sempre com os coordenadores."
        }
      }
    ]
  }
]
````

### Anexos

Sem anexos associados no snapshot.

## 6. Exibir todos os voluntários na aba Coordenações vigentes

- ID: 3b593dd6-47a2-46a0-bafb-f973e2ed1631
- Tipo: **feature**; urgência: **low**; status: **pending**
- Autor: arthur — papel de autenticação user
- Criado: 2026-09-26T11:39:28.864497+00:00; atualizado: 2026-09-26T11:42:14.815463+00:00
- Área/página declarada: aba Coordenações vigentes da gestão de pessoas

### Descrição integral

Na aba 'Coordenações vigentes' da gestão de pessoas, atualmente só aparecem os voluntários dos núcleos de ensino. A sugestão é incluir também os coordenadores dos núcleos de suporte e separar a visualização entre ensino e suporte, para facilitar a gestão e visualização de todos os voluntários.

### Reprodução

(não informada)

### Contexto/conversa integral

````json
[
  {
    "role": "user",
    "content": "na aba Coordenações vigentes agora da gestao de pessoas so tem os voluntários do nucleos de ensino, gostaria que estivesse todos, de preferencia separado entre ensino e suporte",
    "timestamp": "2026-09-26T11:40:48.676Z"
  },
  {
    "role": "assistant",
    "content": "Entendi que você gostaria de uma melhoria na aba \"Coordenações vigentes\" da gestão de pessoas, para que ela mostre todos os voluntários, separados entre núcleos de ensino e suporte. Isso resolveria o problema de visualização limitada aos voluntários dos núcleos de ensino. \n\nIsso está te atrapalhando muito hoje, ou dá pra esperar uns dias?",
    "timestamp": "2026-09-26T11:40:48.676Z"
  },
  {
    "role": "user",
    "content": "mas antes tem que adicionar os coordenadores dos nucleos de suporte\nda pra esperar uns dias, nao tem problema",
    "timestamp": "2026-09-26T11:42:01.534Z"
  },
  {
    "role": "assistant",
    "content": "",
    "timestamp": "2026-09-26T11:42:01.534Z",
    "tool_calls": [
      {
        "id": "call_LTPlHdq8LdVf6KT7tqYvPyBN",
        "name": "draft_preview",
        "arguments": {
          "area": "aba Coordenações vigentes da gestão de pessoas",
          "kind": "feature",
          "title": "Exibir todos os voluntários na aba Coordenações vigentes",
          "urgency": "low",
          "description": "Na aba 'Coordenações vigentes' da gestão de pessoas, atualmente só aparecem os voluntários dos núcleos de ensino. A sugestão é incluir também os coordenadores dos núcleos de suporte e separar a visualização entre ensino e suporte, para facilitar a gestão e visualização de todos os voluntários."
        }
      }
    ]
  }
]
````

### Anexos

Sem anexos associados no snapshot.

## 7. Erro ao enviar comunicado para convidados

- ID: 56d7738e-ecef-4c43-9ede-c94cab3bfbd0
- Tipo: **bug**; urgência: **medium**; status: **pending**
- Autor: karem — papel de autenticação user
- Criado: 2026-09-23T14:01:43.335163+00:00; atualizado: 2026-09-23T14:03:21.614702+00:00
- Área/página declarada: aba notificar

### Descrição integral

Usuário relatou que ao tentar enviar um comunicado da secretaria para os convidados, o sistema não completa o envio. Após abrir a aba 'notificar', selecionar 'convidados', colar a mensagem e clicar para enviar, o sistema não envia e solicita que o usuário clique para enviar novamente.

### Reprodução

1. Abra a aba 'notificar'.
2. Selecione 'convidados'.
3. Selecione todos os convidados.
4. Cole a mensagem.
5. Clique para enviar.
6. Observe que o sistema não envia e solicita clicar para enviar novamente.

### Contexto/conversa integral

````json
[
  {
    "role": "user",
    "content": "NÃO ESTOU CONSEGUINDO ENVIAR UM COMUNICADO DA SECRETARIA PARA OS cONVIDADOS DO SISTEMA.",
    "timestamp": "2026-09-23T14:02:07.543Z"
  },
  {
    "role": "assistant",
    "content": "Você pode me contar qual é o passo a passo que você segue antes do problema acontecer? Isso vai ajudar a entender melhor o que pode estar acontecendo.",
    "timestamp": "2026-09-23T14:02:07.543Z"
  },
  {
    "role": "user",
    "content": "Abro a aba notificar, seleciono para quem quero enviar (convidados) seleciono todos, colo a mensagem e na hora de apertar para enviar não enviar. Aparece como se eu tivesse que clicar para enviar outra vez.",
    "timestamp": "2026-09-23T14:03:18.174Z"
  },
  {
    "role": "assistant",
    "content": "",
    "timestamp": "2026-09-23T14:03:18.174Z",
    "tool_calls": [
      {
        "id": "call_OIRUh4XapFK5tMVdpFxxRhoI",
        "name": "draft_preview",
        "arguments": {
          "area": "aba notificar",
          "kind": "bug",
          "title": "Erro ao enviar comunicado para convidados",
          "urgency": "medium",
          "description": "Usuário relatou que ao tentar enviar um comunicado da secretaria para os convidados, o sistema não completa o envio. Após abrir a aba 'notificar', selecionar 'convidados', colar a mensagem e clicar para enviar, o sistema não envia e solicita que o usuário clique para enviar novamente.",
          "repro_steps": "1. Abra a aba 'notificar'.\n2. Selecione 'convidados'.\n3. Selecione todos os convidados.\n4. Cole a mensagem.\n5. Clique para enviar.\n6. Observe que o sistema não envia e solicita clicar para enviar novamente."
        }
      }
    ]
  }
]
````

### Anexos

Sem anexos associados no snapshot.

## 8. Adicionar turmas faltantes na seção Voluntários por classe

- ID: 3680fa52-97c6-4b1e-bf28-89dc070ca4b8
- Tipo: **feature**; urgência: **medium**; status: **pending**
- Autor: arthur — papel de autenticação user
- Criado: 2026-09-20T13:37:40.972659+00:00; atualizado: 2026-09-26T11:30:12.562237+00:00
- Área/página declarada: gestão de voluntários > controle > Voluntários por classe — 2026.2

### Descrição integral

Na parte de gestão de voluntários, na seção 'Voluntários por classe — 2026.2', faltam algumas turmas, como 'Empreendedorismo' e 'Educação Financeira'.

### Reprodução

(não informada)

### Contexto/conversa integral

````json
[
  {
    "role": "user",
    "content": "Na parte de gestao de voluntarios > controle > Voluntários por classe — 2026.2",
    "timestamp": "2026-09-20T13:38:04.858Z"
  },
  {
    "role": "assistant",
    "content": "Você pode me contar um pouco mais sobre o que gostaria de relatar ou sugerir nessa parte do sistema?",
    "timestamp": "2026-09-20T13:38:04.858Z"
  },
  {
    "role": "user",
    "content": "faltam algumas turmas, por exemplo empreendorismos e educação financeira",
    "timestamp": "2026-09-20T13:38:44.434Z"
  },
  {
    "role": "assistant",
    "content": "",
    "timestamp": "2026-09-20T13:38:44.435Z",
    "tool_calls": [
      {
        "id": "call_uSh54CLfeGSPMS6xSIjkU7ee",
        "name": "draft_preview",
        "arguments": {
          "area": "gestão de voluntários > controle > Voluntários por classe — 2026.2",
          "kind": "feature",
          "title": "Adicionar turmas faltantes na seção Voluntários por classe",
          "urgency": "medium",
          "description": "Na parte de gestão de voluntários, na seção 'Voluntários por classe — 2026.2', faltam algumas turmas, como 'Empreendedorismo' e 'Educação Financeira'."
        }
      }
    ]
  }
]
````

### Anexos

Sem anexos associados no snapshot.

## 9. Ordenação alfabética e pesquisa na aba de voluntários

- ID: 0278edf1-cfd0-4580-be41-0e7d78dae0d4
- Tipo: **feature**; urgência: **medium**; status: **pending**
- Autor: arthur — papel de autenticação user
- Criado: 2026-09-19T13:57:32.055393+00:00; atualizado: 2026-09-19T14:01:23.386329+00:00
- Área/página declarada: aba de voluntários do processo seletivo

### Descrição integral

O usuário sugeriu duas melhorias na aba de voluntários do processo seletivo: 1) Ordenar os inscritos em ordem alfabética para facilitar a visualização. 2) Criar uma aba de pesquisa por nome para agilizar a busca de inscritos específicos.

### Reprodução

(não informada)

### Contexto/conversa integral

````json
[
  {
    "role": "user",
    "content": "na aba de voluntários do processo seletivo os inscritos nao estão em ordem alfabética, voce poderia colocar? e criar tambem uma aba de pesquisa de nome, pra quando eu tiver procurando alguem ser mais rápido",
    "timestamp": "2026-09-19T13:59:32.626Z"
  },
  {
    "role": "assistant",
    "content": "Entendi, você gostaria de melhorias na aba de voluntários do processo seletivo. Vou registrar isso como uma sugestão de melhoria. \n\nPara confirmar, você mencionou duas ideias: ordenar os inscritos em ordem alfabética e adicionar uma aba de pesquisa por nome. Essas melhorias ajudariam a encontrar os inscritos mais rapidamente, certo? \n\nVou preparar um rascunho com essas informações.",
    "timestamp": "2026-09-19T13:59:32.626Z",
    "tool_calls": [
      {
        "id": "call_GuTdaLgd7gezkJqaJw8pgwci",
        "name": "draft_preview",
        "arguments": {
          "area": "aba de voluntários do processo seletivo",
          "kind": "feature",
          "title": "Ordenação alfabética e pesquisa na aba de voluntários",
          "urgency": "medium",
          "description": "O usuário sugeriu duas melhorias na aba de voluntários do processo seletivo: 1) Ordenar os inscritos em ordem alfabética para facilitar a visualização. 2) Criar uma aba de pesquisa por nome para agilizar a busca de inscritos específicos."
        }
      }
    ]
  }
]
````

### Anexos

Sem anexos associados no snapshot.

## 10. Mensagens não são enviadas na aba de notificação

- ID: a0a5613b-63a8-4391-ab0d-711f29a2fc64
- Tipo: **bug**; urgência: **high**; status: **pending**
- Autor: karem — papel de autenticação user
- Criado: 2026-09-10T09:22:39.509655+00:00; atualizado: 2026-09-10T09:23:57.779976+00:00
- Área/página declarada: Aba de notificação

### Descrição integral

Na aba de notificação, a secretária não consegue enviar notificações com os recados. É possível selecionar, escrever a mensagem e clicar no botão, mas as mensagens não estão sendo enviadas.

### Reprodução

Usuário não conseguiu informar os passos para reproduzir.

### Contexto/conversa integral

````json
[
  {
    "role": "user",
    "content": "na aba de notificação, a secretária não consegue enviar notificação com os recados. Dá pra selecionar, escrever a mnsagem, clicar no botão mas as mnesagens não estão sendo enviadas.",
    "timestamp": "2026-09-10T09:23:43.695Z"
  },
  {
    "role": "assistant",
    "content": "Você pode me contar qual é a tela ou recurso específico onde isso acontece?",
    "timestamp": "2026-09-10T09:23:43.695Z"
  },
  {
    "role": "user",
    "content": "Pode gerar o relato com o que eu já contei.",
    "timestamp": "2026-09-10T09:23:52.114Z"
  },
  {
    "role": "assistant",
    "content": "",
    "timestamp": "2026-09-10T09:23:52.114Z",
    "tool_calls": [
      {
        "id": "call_uZHz7CDtWcPKowhDDC8U2ujN",
        "name": "draft_preview",
        "arguments": {
          "area": "Aba de notificação",
          "kind": "bug",
          "title": "Mensagens não são enviadas na aba de notificação",
          "urgency": "high",
          "description": "Na aba de notificação, a secretária não consegue enviar notificações com os recados. É possível selecionar, escrever a mensagem e clicar no botão, mas as mensagens não estão sendo enviadas.",
          "repro_steps": "Usuário não conseguiu informar os passos para reproduzir."
        }
      }
    ]
  }
]
````

### Anexos

Sem anexos associados no snapshot.

## 11. Exibir nome completo dos alunos na lista de chamada

- ID: a013bed7-2b48-4875-8b2e-ae0c6e624614
- Tipo: **feature**; urgência: **medium**; status: **pending**
- Autor: carla — papel de autenticação user
- Criado: 2026-09-07T12:46:04.79197+00:00; atualizado: 2026-09-07T12:48:33.840082+00:00
- Área/página declarada: Professor>Presença Aluno

### Descrição integral

Atualmente, ao fazer chamada ou verificar a lista de alunos no app, aparece apenas o primeiro e segundo nome dos alunos. Isso dificulta a identificação correta, especialmente para alunos com nomes compostos e repetidos. É necessário que o nome completo ou pelo menos mais um sobrenome apareça para facilitar a identificação.

### Reprodução

(não informada)

### Contexto/conversa integral

````json
[
  {
    "role": "user",
    "content": "Quando vamos fazer chamada ou verificar a lista de alunos no app aparece apenas o primeiro o segundo nome, porém existem muitos alunos com nomes compostos e repetidos, portanto não está sendo possível identificar os alunos. É necessário aparecer o nome completo ou pelo menos mais um sobrenome.",
    "timestamp": "2026-09-07T12:47:54.190Z"
  },
  {
    "role": "assistant",
    "content": "Entendi, você gostaria de uma melhoria para que o nome completo ou pelo menos mais um sobrenome dos alunos apareça na lista de chamada ou verificação no app. Isso ajudaria a identificar corretamente os alunos com nomes compostos e repetidos.\n\nVocê poderia me dizer em qual parte específica do app isso acontece? Por exemplo, a tela ou recurso onde você está tentando fazer a chamada ou verificar a lista de alunos.",
    "timestamp": "2026-09-07T12:47:54.190Z"
  },
  {
    "role": "user",
    "content": "Professor>Presença Aluno",
    "timestamp": "2026-09-07T12:48:31.217Z"
  },
  {
    "role": "assistant",
    "content": "",
    "timestamp": "2026-09-07T12:48:31.217Z",
    "tool_calls": [
      {
        "id": "call_sS6a3Y53baKwJyzMVoiEu1Lc",
        "name": "draft_preview",
        "arguments": {
          "area": "Professor>Presença Aluno",
          "kind": "feature",
          "title": "Exibir nome completo dos alunos na lista de chamada",
          "urgency": "medium",
          "description": "Atualmente, ao fazer chamada ou verificar a lista de alunos no app, aparece apenas o primeiro e segundo nome dos alunos. Isso dificulta a identificação correta, especialmente para alunos com nomes compostos e repetidos. É necessário que o nome completo ou pelo menos mais um sobrenome apareça para facilitar a identificação."
        }
      }
    ]
  }
]
````

### Anexos

Sem anexos associados no snapshot.

## Fonte, limites e integridade

A tabela não armazena um campo separado de URL/contexto de navegador. A área declarada e a conversa integral acima são o contexto disponível; não foram inventadas URLs. Papel de autenticação é user nos11 registros; não se inferiu função institucional pelo nome.

Não há anexos: 0 linhas em report_attachments e 0 screenshot_url nos11 relatos, confirmado novamente após a coleta. Portanto nenhum download MinIO foi necessário. A pasta attachments/incluir-reports-2026-10 contém o manifesto com o inventário vazio, não links públicos.

Readback final 2026-10-10T11:37:48.740798+00:00: os mesmos11 IDs permanecem pending e todos os updated_at coincidem com o snapshot inicial. Somente SELECT dentro de READ ONLY; nenhuma rota de escrita chamada.

## Código e atualização futura de status

Código consultado: monorepo-incluir HEAD local63e2803c1e73c6242bab29f7d8d96721628da8dc (não presumido igual ao artefato live).
- Tabelas: public.user_reports (relato,conversation_log,status,admin_notes,reviewed_by,reviewed_at) e public.report_attachments (FKreport_id; url é chave privada MinIO). Autor obtido de public.user com projeção de primeiro nome e papel apenas.
- Migrações: apps/hono-app/migrations/20260522_026_user_reports.ts e 20260524_028_report_attachments.ts.
- Adapter: apps/hono-app/src/adapters/user-report/user-report-repository-postgres.ts; contrato user-report-repository.ts.
- Rotas: apps/hono-app/src/http/routes/admin-reports.ts, GET /api/admin/reports (linha325), GET /api/admin/reports/:id (371); POST /api/admin/reports/:id/approve (390), POST /api/admin/reports/:id/reject (436). Aprovação/rejeição recebem admin_notes e geram auditoria. Escritas NÃO executadas.
- Frontend: apps/frontend/src/app/home/admin/reports/page.tsx, [id]/page.tsx e _components/ReportDetailPanel.tsx; proxy apps/frontend/src/app/api/admin/reports/[[...path]]/route.ts.
- O enum admite shipped, mas não existe endpoint shipped nesse router. Approve não equivale a shipped; decidir o estado pós-correção separadamente antes de qualquer escrita.
