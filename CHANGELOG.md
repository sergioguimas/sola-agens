# Changelog

Todas as mudanças notáveis deste projeto são documentadas neste arquivo.

O formato é baseado em [Mantenha um Changelog](https://keepachangelog.com/pt-BR/1.1.0/),
e este projeto adere ao [Versionamento Semântico](https://semver.org/lang/pt-BR/spec/v2.0.0.html).

## [Não publicado]

## [1.3.2] - 2026-12-16

### Segurança

- Go 1.26.12 (go.mod e Dockerfile): corrige 4 vulnerabilidades de `net/http` da biblioteca padrão alcançáveis pelo serviço (GO-2026-6859, 7049, 7051 e 7052).
- Imagem de build do Docker e actions de terceiros do CI fixadas por digest/commit.

## [1.3.1] - 2026-12-16

### Corrigido

- Mensagem de cliente entregue com mais de 2 minutos de atraso (WhatsApp escoando fila) é gravada e não é respondida. Antes, o atendente podia responder por cima da equipe, cuja mensagem ainda não tinha chegado para pausar a conversa.

## [1.3.0] - 2026-12-16

### Adicionado

- Modo triagem no WhatsApp: quando o sistema informa agenda fechada (`janelaMaximaDias = 0`), o atendente não oferece, não consulta e não promete horário. Descobre o serviço e a preferência de dia e turno, avisa que a equipe confirma pessoalmente e chama a equipe uma vez por pedido, com o motivo novo `triagem`. Pedido de remarcar também vira triagem; cancelar e confirmar seguem como antes.
- O sistema marca com `x-atendente-agenda` as operações que mostram ou gravam horário. Com a agenda fechada elas somem das ferramentas do turno (WhatsApp e web) e, se o modelo tentar chamá-las, valem como ferramenta inexistente. Com janela de 1 dia ou mais nada muda.

### Modificado

- Canal web com agenda fechada: o chat responde que a marcação online está fechada e orienta a falar com o estabelecimento, sem ferramentas de agenda e sem preencher o formulário.
- O motivo `triagem` entra no enum de `chamar_humano`. Se o sistema ainda não conhecer o motivo e recusar, o atendente escala de novo com `fora_da_politica`, e a equipe é avisada do mesmo jeito.

## [1.2.0] - 2026-11-04

### Adicionado

- Canal web: entrada `POST /a/{agente}/v1/web` para o chat da página pública do Eliza. O agente aconselha, consulta catálogo e horários e devolve ações que preenchem o formulário; nunca grava nada. Documento e telefone digitados são mascarados antes de ir ao modelo e à base, o texto das conversas some em 7 dias e há teto diário de turnos por organização. Vem desligado (bloco `web` no registro do agente). Bateria: `go run ./avaliacao -web`.
- Chat de treino do atendente, primeira fase: a dona do estabelecimento conversa com o agens, que faz o papel de cliente em ensaios e guarda como ela responde. Vem desligado (bloco `treino` no registro do agente, com `ELIZA_TREINO_SECRET`) e ainda não muda o atendimento dos clientes. Rotas assinadas em `/a/{agente}/v1/treino/sessoes`.
- Aprendizado do chat de treino: ao encerrar, o agens extrai o jeito de escrever (tratamento, saudações, emojis, pontuação, tom, exemplos) e grava uma versão do perfil de estilo. Padrão só entra depois de aparecer em duas sessões ou de ser declarado, e afirmação de fato vira nota para revisar, nunca estilo. Sessão parada por 30 minutos é encerrada sozinha. O perfil ainda não chega ao atendimento.
- API do painel de treino: ler o perfil e como ele entraria no prompt, listar versões, observações e notas, voltar a uma versão, rejeitar e restaurar padrões, decidir notas e zerar o perfil. A assinatura dessas rotas cobre método e caminho, então vale só para a rota assinada.
- Avaliação do chat de treino com o modelo real: `go run ./avaliacao -treino`.

### Corrigido

- Respostas do Gemini e do Groq agora têm limite de tamanho (8 MB e 1 MB). Antes eram lidas sem teto, e uma resposta anômala podia ocupar a memória do processo que atende todas as conversas.

### Segurança

- Compila com Go 1.26.10, que elimina as 28 vulnerabilidades da biblioteca padrão alcançáveis pelo código na versão 1.26.0. A imagem de build deixa de usar tag flutuante, e a imagem final passa para `distroless/static-debian13`, fixada por digest.
- Redirect para outro host, esquema ou porta não é mais seguido nas chamadas de saída (sistema, OpenAPI, Gemini, Groq). O ticket do cliente, os headers fixos e a `x-goog-api-key` não vazam mais para terceiros, e o sistema que redirecionar para fora tem a chamada abortada.
- O segredo HMAC da entrada e o `AGENS_ADMIN_TOKEN` precisam de no mínimo 32 caracteres. Abaixo disso o processo não sobe e diz qual variável corrigir; o token vazio continua desligando a rota de apagamento.
- O mimetype do áudio é validado antes de virar cabeçalho do multipart do Groq. Um valor inválido, inclusive com quebra de linha, falha a transcrição antes de sair qualquer chamada.
- Dependências atualizadas: SQLite embutida 3.54.1 (`modernc.org/sqlite` v1.61.1), `x/text` v0.43.0 e `x/sys` v0.49.0. Nenhuma tinha CVE conhecido.
- O YAML dos agentes passa a ser lido com `go.yaml.in/yaml/v3`, continuação mantida do `gopkg.in/yaml.v3`, que foi arquivado sem manutenção. O formato dos arquivos não muda.

## [1.1.0] - 2026-11-02

### Modificado

- Pausa por intervenção humana passa de 12 h para **4 h** por padrão (`AGENS_PAUSA_HUMANA_HORAS`). Com 12 h, o cliente atendido à mão de manhã ficava sem o agente à tarde. Quem já tem `AGENS_PAUSA_HUMANA_HORAS=12` no `.env` precisa trocar o valor ou apagar a linha.

## [1.0.0] - 2026-11-02

### Adicionado

- Plataforma interna de atendente (bot LLM) da Sola em Go, com o Eliza como primeiro sistema: lê a OpenAPI do sistema em tempo de execução, atende por WhatsApp em texto e áudio, identifica o cliente pelo ticket do sistema, confirma e cancela pelo fastpath, pausa quando a equipe responde pelo celular e trata avisos do sistema (lembretes) sem pausar.
- Multi-tenant (agente + tenant) com configuração em camadas (motor → sistema → tenant), store SQLite com retenção de 90 dias e bateria de avaliação com Gemini real.

[Não publicado]: https://github.com/sergioguimas/sola-agens/compare/v1.3.2...HEAD
[1.3.2]: https://github.com/sergioguimas/sola-agens/compare/v1.3.1...v1.3.2
[1.3.1]: https://github.com/sergioguimas/sola-agens/compare/v1.3.0...v1.3.1
[1.3.0]: https://github.com/sergioguimas/sola-agens/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/sergioguimas/sola-agens/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/sergioguimas/sola-agens/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/sergioguimas/sola-agens/releases/tag/v1.0.0
