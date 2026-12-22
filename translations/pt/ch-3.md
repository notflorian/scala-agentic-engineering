<!-- section: chapter -->
# 3. Seleção e roteamento de modelos

<!-- section: s-1 -->
## Regra simples

```text
Qwen / Haiku preparam e filtram.
Microdesenvolvimento sob forte controle humano → GPT‑6 Luna High ou Sonnet 5.6 Medium.
Codificação agêntica de ponta a ponta → GPT‑6.2 Sol Medium ou Opus 5.6 Medium.
Depuração / arquitetura difíceis → Opus 5.6 High ou GPT‑6.2 Sol High.
Limite de capacidade comprovado → GPT‑6.3 Astra Light no Codex; Opus 5.6 Extra no Claude e depois Fable 5.2 High se as evals ainda falharem.
Um único agente com permissão de escrita por worktree.
A outra família de modelos revisa ou questiona o trabalho, sem repetir automaticamente todo o percurso.
Ultra / multiagente apenas quando os subproblemas são realmente independentes.
O IntelliJ valida.
Você decide.
```

O roteamento deve minimizar o **costo da tarefa terminada**, não o preço do primeiro recurso:

```text
esforço total esperado
= descoberta + implementação + verificação
+ probabilidade de retrabalho × custo do retrabalho
+ custo de coordenação
```

Portanto, um modelo mais caro pode ser a melhor compra se evitar uma exploração incorreta, vários diffs desnecessários e os riços de CI. Pelo contrário, um micro-bucle controlado por um idoso faz que Luna, Sonnet ou Haiku dominantes logo que o erro seja detectado em questão de minutos.

*Nunca delegar la actualización de las versiones en `build.sbt` Sin exigir que el agente interrogue primero a un MCP, Context7, Maven Central o la documentación oficial. Los nombres y versiones de las bibliotecas son exactamente el tipo de información que los modelos alucinan cuando trabajan fuera de contexto.*

<!-- section: s-2 -->
## Matriz de roteamento

| Tarea                                                    | Modo         | Agente principal recomendado                   | Segundo passo útil                           | Porquê?                                                                           |
|----------------------------------------------------------|--------------|----------------------------------------------|------------------------------------------------|------------------------------------------------------------------------------------|
| Resolve um módulo, grep, usos, logs simples            | Micro- dev    | **Haiku 5.5** ou Qwen local                  | Nenhuma salvo ambiguidade                           | Leitura de alta frequência, baixo risco                                             |
| Alteração mecânica precisa, boilerplate, renomeação | Micro-dev | **GPT‑6 Luna High** | Sonnet 5.6 Medium se os tipos forem sutis | Ótimo custo quando o humano mantém a direção |
| Escrever um teste simples a partir de um comportamento conhecido | Micro-dev | **GPT‑6 Luna High** | Sonnet 5.6 Medium se a regra de negócio for rica | Saída fácil de verificar |
| Testes de integração sobre um contrato conhecido (HTTP, DB, serialização) | Micro-dev | **Sonnet 5.6 Medium** | Opus 5.6 Medium se for preciso descobrir o harness de teste | Fixtures e efeitos exigem mais julgamento que um teste unitário |
| Stack trace ou falha precisa | Micro-dev | **Sonnet 5.6 Medium** | Luna High para aplicar um patch delimitado | Sonnet traz mais compreensão sem pagar Opus |
| Pequeno bug reproduzido, escopo conhecido | Micro-dev | **Sonnet 5.6 Medium** | Luna High para testes ou edição mecânica | Ciclos curtos, feedback imediato |
| Patch local, tipos ou invariantes não triviais | Micro-dev | **GPT‑6.1 Terra Medium** | GPT‑6.2 Sol Medium se for preciso explorar | Nível intermediário a medir em patches delimitados |
| Pequena refatoração local | Micro-dev | **Sonnet 5.6 Medium** | Luna High para verificação mecânica | O sênior mantém a arquitetura |
| Revisão direcionada de um diff pequeno | Verificação | **GPT‑6.2 Sol Light** ou **Sonnet 5.6 Medium** | Humano para triar os achados | Usar a família oposta à do autor, sem pagar uma revisão agêntica completa |
| Issue padrão completa, spec clara | Agentic | **GPT‑6.2 Sol Medium** | **Opus 5.6 Medium** em revisão | Melhor padrão do Codex para exploração → patch → testes → PR |
| Funcionalidade normal em vários arquivos | Agentic | **GPT‑6.2 Sol Medium** | Opus 5.6 Medium em revisão | Responsabilidade de ponta a ponta com custo contido |
| Funcionalidade complexa, várias camadas | Agentic | **Opus 5.6 Medium** ou **GPT‑6.2 Sol High** | A outra família em revisão | Opus lidera o índice citado abaixo; Sol custa cerca de metade por tarefa |
| Arquitetura ou escolha de migração | Agentic | **Opus 5.6 High** | Sol Medium para questionar o plano | O julgamento pesa mais que a produção de código |
| Causa raiz desconhecida / bug sutil de Scala | Agentic | **Opus 5.6 High** | Sol Medium/High para uma hipótese independente | Compreender o problema custa mais que o patch |
| Concorrência, async, teste instável difícil | Agentic | **Opus 5.6 High** | Sol High se a primeira pista falhar | Reduz o risco de ancoragem em uma causa falsa |
| Migração / compatibilidade pública | Agentic | **GPT‑6.2 Sol High** | Opus 5.6 High em revisão conceitual | Execução disciplinada + segundo julgamento independente |
| Grande refatoração transversal | Agentic | **Opus 5.6 High** | Sol Medium/High em revisão | Opus para a coerência global; Sol para expor os pontos cegos |
| Revisão normal de uma PR escrita pelo Codex | Verificação | **Opus 5.6 Medium** | Nenhum, salvo achado crítico | Contexto novo e outra família; triar os achados antes de corrigir |
| Revisão normal de uma PR escrita pelo Claude               | Verificação | **GPT‑6.2 Sol Medium**                       | Nenhum, salvo achado crítico                        | Simetria autor/reviewer                                                           |
| Revisão de arquitetura, invariantes, casos-limite | Verificação | **Opus 5.6 High** | Astra Light se houver muito em jogo | Buscar erros conceituais em vez de apenas reler o diff |
| Segurança, auth, contrato crítico | Crítico | **GPT‑6.3 Astra Light** | Opus 5.6 High como revisor | Comprar a capacidade superior sem partir direto para o esforço extremo |
| Problema muito ambíguo, julgamento de ponta a ponta | Frontier | **Opus 5.6 High** | Astra Light para criticar o plano | A capacidade de julgamento conta mais que o tamanho do diff |
| Decisão muito difícil no meio de uma tarefa normal | Advisor | **Opus 5.6 High** | Fable 5.2 High se Opus já for o executor | Comprar julgamento pontualmente sem transferir a tarefa inteira |
| Sol High falha por limite de capacidade                   | Escalada     | **GPT‑6.3 Astra Light**                        | Medium/High apenas se necessário            | Mudar de tier pode custar menos que um Sol Extra High prolongado                    |
| Opus High falha por limite de capacidade | Escalada | **Opus 5.6 Extra (`xhigh`)** e depois **Fable 5.2 High** | Sol/Astra para questionar | A Anthropic reserva Fable para evals ainda insuficientes com esforço alto |
| Falha simples de CI após uma implementação correta | Retomada | **GPT‑6 Luna High** ou **Sonnet 5.6 Medium** | Escalar somente se o problema for conceitual | Não pagar Sol/Opus por uma correção local e verificável |
| Acompanhamento autônomo pós-PR (CI, revisão, possibilidade de merge) | Retomada | **GPT‑6.2 Sol Medium** | High se a causa raiz for difícil; Sol 6.1 como fallback | Goal mode, Heartbeats ou Cloud; ciclo sequencial delimitado, não Ultra |
| Segunda falha que revela um mau design | Retomada | **GPT‑6.2 Sol High** ou **Opus 5.6 High** | Usar a outra família para quebrar a ancoragem | O problema já não é mecânico: é preciso reformular a hipótese |
| Falhas repetidas apesar de Sol High / Opus Extra | Escalada | **GPT‑6.3 Astra Light** ou **Fable 5.2 High** | O outro modelo frontier como contraponto | A capacidade se torna o fator limitante; recomeçar com um contexto limpo |
| Sessão autônoma > 30 min, dependências sequenciais | Long-horizon | **Opus 5.6 High** | Extra (`xhigh`) se houver ganho medido; Sol High no final | Extra custa cerca de 50 % a mais que High por um ponto de índice |
| Trabalho extremamente difícil durante várias horas | Frontier | **Opus 5.6 High** | Extra (`xhigh`) somente se High não for suficiente e houver um ganho medido. Se Extra ainda for insuficiente, usar Fable 5.2 High. Astra Light/Medium para a revisão. | Reservar o custo do Fable às trajetórias em que ele evita grandes retrabalhos |
| Exploration codebase-scale descomposable                  | Multiagente  | **GPT‑6.2 Sol Ultra**                        | Opus Medium para síntese/review               | Ultra é aplicado sobretudo aos eixos read-heavy independentes                           |
| Testes, exploração e classificação em grande escala conexa | Multiagente  | **GPT‑6.2 Sol Ultra**                        | Claude apenas sobre as anomalias importantes | O paralelismo paga quando as subtareas são independentes e verificáveis.       |
| Vários writers nos mesmos arquivos                 | —            | **Para evitar**                                 | Secacionalização                                 | O custo de coordenação é geralmente superior ao benefício.                               |

> **Nota sobre o Qwen4-35B-A3B local**: o modelo oficial é um MoE de **35B parâmetros sem o
> engram, 3B ativados** (57B armazenados com o engram e a cabeça MTP), com 40 camadas híbridas
> (Gated DeltaNet + atenção esparsa), um contexto nativo de **1M de tokens**, a visão em entrada
> e um **thinking configurável** (`xhigh`, `high` por padrão, `low`, off). O número reduzido de
> parâmetros ativos diminui o custo computacional. Ainda é preciso carregar os **35B de pesos**
> e acessar a **tabela de embeddings de n-gramas de 20B** (o «engram»), na memória ou no SSD.
> «3B ativos» implica, portanto, um uso de memória diferente do de um modelo denso de 3B.
>
> Os GGUF **Unsloth Dynamic v3.1** estão divididos em dois arquivos: os pesos (com a cabeça **MTP**
> opcional de 2B, que permite uma decodificação especulativa com qualquer quantização) e o
> engram. Os tamanhos úteis aqui são: **UD-IQ4_XS 32 GB**, **UD-Q4_K_XL 36,2 GB**, **UD-Q5_K_M
> 42,4 GB**, **UD-Q6_K 50,9 GB** e **UD-Q8_K_XL 62,3 GB** para download. O engram ocupa **11,5
> GB** em UD-IQ4_XS e UD-Q4_K_XL, **15,4 GB** em UD-Q5_K_M e **21,8 GB** em UD-Q6_K e
> UD-Q8_K_XL. Com `--load-mode mmap --lazy-mode on -ot per_layer_token_embd=CPU`, llama.cpp lê
> o engram do SSD sob demanda. Para UD-Q4_K_XL, a Unsloth indica **cerca de 24,7 GB de pesos**
> com o engram no SSD. Para estimar a RAM necessária, some o cache KV, os buffers do backend e
> a memória usada pelo servidor, pelo macOS, pelo IntelliJ, pelo sbt e pelas JVMs do projeto.
>
> ```text
> UD-Q4_K_XL → padrão «margem máxima»: IDE, sbt e várias JVMs permanecem confortáveis, engram no SSD possível.
> UD-Q5_K_M  → padrão recomendado: melhor compromisso qualidade / memória nesta máquina, engram em RAM.
> UD-Q6_K    → opção de alta qualidade: amplamente viável em 128 GB se as outras aplicações permanecerem razoáveis.
> UD-Q8_K_XL → opção de avaliação: carregável com margem, mas benefício a comprovar frente a Q5/Q6.
> ```
>
> O contexto declarado pelo modelo (1M de tokens) é uma capacidade máxima, não uma configuração
> econômica por padrão: preencher a janela pesa muito em cache KV. Para o trabalho agêntico
> diário, comece por **32K a 64K**, e aumente somente se uma tarefa real justificar.
>
> **Recomendação para o seu M5
> Max 128 GB**: mantenha **UD-Q4_K_XL
> e UD-Q5_K_M** no SSD. Use UD-Q5_K_M como perfil diário de
> pré-análise, resumo de módulos e geração de testes simples,
> com thinking `low`; mude para UD-Q4_K_XL quando IntelliJ,
> vários módulos sbt, Spark ou JVMs pesadas já consumirem
> muita memória. Mantenha UD-Q6_K ou UD-Q8_K_XL apenas se um
> bake-off Scala mostrar um ganho de qualidade mensurável. Com
> 8 TB de SSD, o armazenamento não é a restrição; a pressão de
> memória, a latência e a qualidade por tarefa é que são.
>
> **Backend para Apple Silicon**: compare **MLX-LM e llama.cpp** em tarefas de texto, com
> versões fixadas e as mesmas configurações de decodificação. A conversão **MLX de 4 bits
> da Unsloth** aceita apenas texto e não inclui a cabeça MTP. Para visão ou decodificação
> especulativa com MTP, use os GGUF com `llama.cpp` e carregue o projetor de visão se
> necessário. `llama.cpp` oferece um servidor compatível com OpenAI e permite manter o
> engram no SSD. Unsloth Desktop e `unsloth run` também oferecem um servidor de API.
>
> **Metal e memória wired**: não apresente «75 %» como um limite de
> hardware absoluto. `llama.cpp` mostra na inicialização
> `recommendedMaxWorkingSetSize`, que é o valor a observar na versão do
> macOS e no Mac em questão. O ajuste não documentado
> `iogpu.wired_limit_mb` existe e é usado pela comunidade, mas não deve se
> tornar um pré-requisito padrão: teste primeiro o modelo sem modificação
> do sistema. Em uma máquina de 128 GB, UD-Q8_K_XL carrega com margem, mas
> o cache KV de um contexto longo ou de vários slots pode aproximar o
> processo desse limite antes de a RAM física estar totalmente ocupada.
>
> **Protocolo de medição mínimo**: compare UD-Q4_K_XL, UD-Q5_K_M e
> eventualmente UD-Q6_K nas mesmas dez tarefas Scala, com o mesmo
> contexto, o mesmo nível de thinking e o mesmo harness. Meça
> separadamente o prompt processing, a velocidade de geração, o tempo
> até o primeiro token, a memória máxima, a pressão de memória do
> macOS e a taxa de tarefas aceitas. Não deduza a velocidade apenas do
> número de parâmetros ativos: a arquitetura híbrida e a implementação
> dos kernels podem produzir diferenças importantes entre backends.
>
> **Qwen3.8-27B.** O denso **Qwen3.8-27B** torna-se o challenger local quality-first a adicionar ao
> bake-off Scala. A Qwen publica um contexto que pode chegar a 1M conforme o deployment e pontuações do
> fabricante de 73 em Terminal-Bench 2.1 e 61,7 em SWE-bench Pro. Esses números não justificam substituir
> o Qwen4-35B-A3B por padrão: teste os dois com o mesmo harness, o mesmo contexto, as mesmas ferramentas
> e o mesmo orçamento de tempo. **O Qwen4-35B-A3B permanece a baseline local generalista e econômica; o
> Qwen3.8-27B é o challenger a privilegiar quando a qualidade importa mais do que a vazão.** As tarifas
> API do Qwen3.8 dependem da região e não devem ser apresentadas como um preço mundial.

>
> **Qwen3.8-Omni-Flash.** Desde 17 de setembro de 2026, a Alibaba também propõe este modelo API multimodal: texto, imagem,
> áudio e vídeo em entrada, texto em saída, function calling, thinking configurável, busca web, cache de contexto,
> **1M tokens de contexto** e até **131 072 tokens de saída** via Chat Completions ou Responses API. Ele completa
> o roteamento para a análise de screencasts, talks, interfaces ou documentação multimodal; ele **não substitui**
> o Qwen4-35B-A3B como baseline local de código nem o Qwen3.8-27B como challenger Scala quality-first. Suas tarifas variam
> conforme a região de deployment: mantenha esse dado fora das regras de roteamento duráveis e verifique o Model Studio no
> momento da escolha.

<!-- section: s-3 -->
### Em relação à Anthropic

| Modelo         | API ID              | Tarifa (input/output / M Tokens) | Antecedentes          | Esforço por omissão | Função activa neste guia                                                           |
|----------------|---------------------|---------------------------------|-------------------|-------------------|------------------------------------------------------------------------------------|
| **Fable 5.2** | `claude-fable-5-2` | $8 / $40 | 1M (saída 128K) | `high` | Frontier: raciocínio exigente e tarefas longas quando Opus 5.6 Extra não basta |
| **Opus 5.6** | `claude-opus-5-6` | $4 / $20 | 1M (saída 128K) | **`medium`** | Padrão agêntico: codificação autônoma, arquitetura, depuração e grandes refatorações |
| **Sonnet 5.6** | `claude-sonnet-5-6` | $2 / $10 | 1M (saída 128K) | **`medium`** | Microdesenvolvimento, correções e tarefas bem especificadas; `low` só com um teste direcionado |
| **Haiku 5.5**  | `claude-haiku-5-5`  | $0.10 / $0.50 (prompt ≤ 100K)   | 1M (salida 128K)  | `medium`          | Trabalhadores, classificação, extração, logs, subagentes de baixo risco                     |

> **Roteamento atual:** a Anthropic recomenda começar a maioria das cargas com **Opus 5.6** e posiciona
> **Sonnet 5.6** na codificação bem especificada e nas correções. Os dois começam em `medium`, seu esforço
> padrão; ajuste o esforço antes de trocar de modelo. Os preços são os dos modelos 5.5, mas os níveis de
> esforço foram recalibrados: teste novamente qualquer configuração herdada de 5.5. `xhigh` (chamado de
> **Extra** neste guia) e `max` ficam reservados aos casos em que as evals mostram ganho. **Haiku 4.5 não
> aceita o parâmetro de esforço; Haiku 5.5, que o substitui, aceita, com `medium` como padrão.** Os parágrafos
> abaixo sobre Sonnet 5 / Opus 5 são referências históricas de migração; não substituem esta matriz ativa.

A comparação independente mais útil aqui é o Coding Agent Index v2.1 da Artificial Analysis, que testa Claude no
Claude Code e GPT no Codex. As linhas de Claude mostram os resultados com a configuração de fallback padrão
(“Default Fallback”). Os custos são calculados com base nos preços da API, sem relação com a cota da assinatura:

| Modelo | Esforço | Índice | Custo de API por tarefa | Duração por tarefa |
|---|---|---:|---:|---:|
| **Sonnet 5.6** | Medium | 50 | $0.66 | 15,4 min |
| **Sonnet 5.6** | High | 54 | $1.00 | 17,6 min |
| **Sonnet 5.6** | Extra | 57 | $1.68 | 24,1 min |
| **Opus 5.6** | Medium | 58 | $1.64 | 14,9 min |
| **Opus 5.6** | High | 59 | $2.06 | 18,2 min |
| **Opus 5.6** | Extra | 60 | $3.11 | 24,3 min |
| **Opus 5.6** | Max | 60 | $10.92 | 1,1 h |
| **Fable 5.2** | High | 58 | $7.51 | 31,3 min |
| **GPT‑6.2 Sol** | Medium | 45 | $0.57 | 8,4 min |
| **GPT‑6.2 Sol** | High | 47 | $0.76 | 10,6 min |
| **GPT‑6.3 Astra** | Light | 34 | $0.52 | 6,1 min |
| **GPT‑6.3 Astra** | High | 54 | $2.15 | 10,5 min |

O que este guia conclui:

- **Sonnet Medium e depois Opus Medium.** Sonnet 5.6 Medium é a configuração 5.6 mais barata da tabela e serve quando
  um teste direcionado verifica o resultado. Acima desse nível, Opus 5.6 Medium supera Sonnet 5.6 Extra, com custo parecido e
  em menos tempo.
- **O esforço alto rende pouco em média.** Opus High custa cerca de 26 % a mais que Medium e Extra cerca de 51 % a
  mais que High, por um ponto de índice em cada caso. Max custa cerca de 3,5 vezes o valor de Extra, com a mesma
  pontuação. Suba por uma dificuldade precisa, não por padrão.
- **Sol mantém uma vantagem de custo e velocidade.** Continua sendo o padrão do Codex para uma issue comum. Já o
  índice coloca Astra Light abaixo de Sol High: meça essa escalada nas suas tarefas antes de confiar nela.
- **A classificação depende do benchmark.** No FrontierCode 2.0, a Cognition mede 57,6 % para Opus 5.6 Extra e 50,2 %
  para Fable 5.2 Extra. Já o Vals Index coloca Fable 5.2 com 70,35 % à frente de Opus 5.6 com 70,03 %. Nenhum
  desses resultados é específico de Scala: seu benchmark privado decide.

No Claude Code, vale conhecer alguns pontos práticos com Opus 5.6 e Sonnet 5.6:

- **Aliases e IDs.** Os aliases `opus` e `sonnet` e as escolhas de 5.5 salvas na conta passam para 5.6 assim que
  os novos modelos ficam disponíveis. Um ID completo nas configurações permanece fixo. Para voltar à versão
  anterior, use `/model claude-opus-5-5`.
- **Esforço.** O nível salvo para 5.5 não é mantido: a sessão recomeça em `medium`. A variável
  `CLAUDE_CODE_EFFORT_LEVEL` tem prioridade na definição do nível solicitado. O esforço efetivo fica sujeito
  a `maxEffortLevel` e ao limite da função, quando aplicáveis. Quando os dois se aplicam, vale o menor limite.
- **Padrões por plano.** Opus 5.6 é o padrão em Pro, Max, Ultra, Team e na API. No Enterprise, Opus 5.5 continua sendo
  o padrão mesmo que um administrador habilite 5.6. Essa liberação permite selecionar os novos modelos e aciona
  a migração dos aliases e das escolhas salvas. O Foundry usa Sonnet 5.6 por padrão. O mesmo modelo é o padrão ao
  usar `claude setup-token` em uma máquina sem login salvo, por exemplo, em CI. Defina o modelo explicitamente.
- **Retenção e fast mode.** O Opus 5.6 exige 30 dias de retenção por padrão, exceto para organizações aptas a
  usar o modelo sob ZDR. Se o seu acordo de ZDR não cobrir o Opus 5.6, continue usando `claude-opus-5-5`, que
  também mantém o fast mode na API do Claude.
- **Recusas.** Um classificador de segurança pode mudar a sessão para um modelo mais antigo, que continua ativo até um
  novo `/model`. Verifique qual modelo foi realmente executado antes de aceitar o resultado.

> **Migração de API para Opus 5.6 / Sonnet 5.6.** Trocar o ID não basta. Quatro pontos mudam em relação à versão 5.5. O
> thinking não pode mais ser desativado, nem no Sonnet. `between_tools` retorna um erro 400. Uma saída estruturada ou uma
> chamada de ferramenta com esquema estrito pode falhar com `stop_reason: "schema_enforcement_failed"` em uma resposta HTTP
> 200. O Bedrock sinaliza essa falha com um erro HTTP 400 em solicitações sem streaming ou com um evento `error` durante o
> streaming. Nesses casos, descarte a saída sem decodificá-la nem executar chamadas de ferramentas. A API rejeita
> palavras-chave que não fazem parte do JSON Schema, como `nullable`. Ao reenviar um bloco de raciocínio, a API verifica se
> o prefixo (prompt de sistema, ferramentas e mensagens anteriores) permanece intacto. Por padrão, uma divergência retorna
> um erro HTTP 400. Com Message Batches, a API pode descartar os blocos que falham na verificação sem retornar um erro.
> Mantenha um histórico que só permita acrescentar itens ao final. Assim como na versão 5.5, a API rejeita o *forced tool
> use* (`tool_choice: {"type": "any"}` ou `tool_choice: {"type": "tool", "name": "report_review"}`), o prefill do
> assistente e a amostragem fora do padrão. Com `tool_choice: {"type": "auto"}`, o prompt pode pedir uma chamada sem
> garanti-la. Para `report_review`, só decodifique os argumentos para `ReviewResult` se a resposta terminar com sucesso
> com `stop_reason: "tool_use"` e contiver um bloco `tool_use` completo chamado `report_review`. Computer use passa
> por `computer_toolset_20260801`, inclusive no Bedrock. O thinking conta em `max_tokens`. Deixe margem e ative o
> streaming. Teste **os payloads, o streaming, as ferramentas e a retomada da conversa**. **Compatibilidade com 5.5.** Os
> dois modelos anteriores continuam disponíveis. O Sonnet 5.5 ainda aceita `thinking: {"type": "between_tools"}` de `low` a
> `high` e mantém `high` como esforço padrão na API.

> ** Sonnet 5** substitui Sonnet 4.6 (`claude-sonnet-4-6` sempre disponível à mesma tarifa.
> $3/$15) como driver diário. *drop-in replacement* lado API, com três mudanças de comportamento em
> conhecer antes de migrar:
> - **Adaptive thinking ativado por defeito** ; o extended thinking manual (`thinking: {type: "enabled"}` com
>   `budget_tokens`) devolve agora uma **error 400** - Migrando ao adaptive thinking.
> - **Configuração de Sampling bloqueada** : qualquer valor não falhado de `temperature`, `top_p` ou `top_k` devolve
>   um erro 400.
> - **Novo tokenizer** (mismo linhagem queOpus 4.7+) : ~30% de tokens mais para o mesmo texto (até 1.35x
>   O tokenizer sempre pode aumentar o número de tokens faturados; portanto, reconta os
>   Prompts com o endpoint de token counting e volta a vê-los `max_tokens` apertados.
>
> Outras particularidades operacionais: **Effort Control** geral (nível baixo) → **xhigh**, defeito *high* sobre
> l'API e Claude Code), primeiro ** segurança cibernética em tempo real** em um Sonnet (uma recusa retorna em HTTP)
> 200 com `stop_reason: "refusal"`, não em erro a administração da Priority Tier no cliente, não a saída 128K
> (300K em batch através do header beta `output-300k-2026-03-24`. Também é o novo modelo predefinido dos planos.
> Free e Pro em claud.ai.

> **Descontos comuns**: o prompt caching e o batch (–50% em input e output) se aplicam a *todos* os
> modelos Claude. A tarifa de leitura do cache depende, porém, do modelo: **Fable 5.2 custa $0.20/M
> tokens em cache lido** (contra $0.25/M no Fable 5.1). O batch continua útil para trabalho não
> urgente: resumos de PR agrupados, auditorias planejadas e geração de fixtures. Fable 5.2, Opus
> 5.6 e Sonnet 5.6 incluem o contexto 1M na tarifa padrão, sem acréscimo por contexto longo.
>
> **Detalhe de preços.** A leitura do cache custa **0,025× o input** no Fable 5.2/5.1 ($0.20 e $0.25/M),
> **0,05×** no Opus 5.6/5.5 e no Sonnet 5.6/5.5 ($0.20 e $0.10/M) e 0,1× no Haiku 4.5. Haiku 5.5 é o único
> modelo atual com uma **faixa por tamanho do prompt**: acima de 100 000 tokens de entrada (cache
> incluído), todas as suas tarifas são multiplicadas por cinco. Batch: Fable 5.2 $4/$20, Opus 5.6 $2/$10,
> Sonnet 5.6 $1/$5. Fast mode: Fable 5.2 $16/$80; Opus $8/$40, na API do Claude para Opus 5.5 e somente no
> Google Cloud para Opus 5.6. `inference_geo: "us"` aplica um multiplicador de 1,1× às categorias afetadas.

> **Claude Fable 5.2 Substituir Fable 5.1 no roteamento activo deste guia.** Ficha
> técnica: ID `claude-fable-5-2` (`anthropic.claude-fable-5-2` sobre Bedrock), contexto **1M**, saída **128K**,
> **$8/$40**, cache write 5 Min dólares$10 e 1 h $16, cache read **$0.20/M**, batch $4/$20, moda rápida `speed: "fast"` à
> $16/$80, adaptive thinking sempre ativo, esforço por omissão `high`, cutoff junho 2026, retirada não antes do
> 9 Novembro 2027. As mesmas limitações que 5.1 : **30 dias de retenção obrigatórios (não ZDR sem autorização)
> expressa)**, `tool_choice: any/tool` e pré-fill em 400, sampling para omitir, sem Priority Tier, sem estruturad
> O modelo gera cerca de 30 % mais rápido do que 5.1. **Mythos 5.2** é o mesmo.
> modelo com menos salvaguardas, reservado às organizações verificadas.
>
> **Posicionamento.** A matriz oficial é «a maioria das cargas começa com Opus 5.6»; passa-se ao Fable 5.2
> se as evals em `xhigh` ou `max` continuarem insuficientes em raciocínio exigente ou tarefas longas. O
> índice da Artificial Analysis acima dá 58 ao Fable 5.2 High por $7.51 por tarefa, contra 59 ao Opus 5.6
> High por $2.06. O atalho «Fable com esforço baixo antes de Opus com esforço alto» não vale mais, portanto,
> como regra geral. Consequência prática:
>
> ```text
> Opus 5.6 High insuficiente (capacidade)     → Opus 5.6 Extra e depois Fable 5.2 High, medido no benchmark privado de Scala
> Decisão difícil pontual (advisor)           → Opus 5.6 High; Fable 5.2 High se Opus já for o executor
> Missão longa e autônoma                     → Opus 5.6 High ou Extra; Fable 5.2 High se as evals do Opus falharem
> Tarefa delimitada, bug de UI/frontend, revisão rotineira → Opus 5.6 ou Sonnet 5.6 ainda oferecem o melhor custo-benefício
> ```
>
> **Breaking changes a partir de Fable 5.1** (verificados no guia de migração oficial):
> - o **prefix check[** é agora aplicável a todas as contas: um thinking block devolvido com um `system`,
>   `tools` ou um histórico diferente dos que o produziram dá um 400 (`The block is bound to a different
>   conversation`). **Uma mudança de lista de ferramentas MCP entre dois pedidos conta como uma edição** : alfiler
>   a lista de ferramentas durante a sessão, ou use as alterações de ferramentas durante a conversa (beta)
>   `inline-tools-2026-09-15`, através de mensagens `role: "system"`.
>   Pedido modificando `tools`;
> - **Fable 5.1 e Opus 5.5 não leem os thinking blocks do Fable 5.2** (eles são removidos sem erro,
>   então o raciocínio se perde em silêncio), enquanto Opus 5.6 os lê. Fable 5.2 lê os do 5.1 e do Opus
>   5.5, mas **não os do Opus 5.6**. Os fallbacks de servidor (beta `server-side-fallback-2026-07-01`)
>   mudam para outro modelo em caso de recusa: `fallbacks: "default"` escolhe o destino pela categoria
>   de recusa e a forma de array nomeia o modelo de reserva. Registre sempre o modelo executado;
> - `computer_20251124` devolve 400 (excepto Bedrock): utilizar `computer_toolset_20260801` ;
> - O advisor de um executánte Fable 5.2 deve ser `claude-fable-5-2` ou `claude-mythos-5-2` ;
> - o thinking conta na `max_tokens` (risco de `stop_reason: "max_tokens"` antes de qualquer texto) e Fable 5.2 para o seu
>   **propio bazo limit**, separada da de Fable 5/5.1Novos betas úteis: compaction à demande
>   (`compact-2026-09-04`), binding des thinking blocks (`thinking-binding-controls-2026-08-01`, avec
>   `prefix_mismatch_behavior: "drop_block"` apenas como paliativo).
>
> **Comportamentos que afetam diretamente a qualidade dos diffs e o custo** (Guia de prompting) Fable 5.2) :
> - **Propiedade do código.** Sem inscrição explícita, o modelo acrescenta à estrutura existente, dúplica e indica os
>   problemas vizinhos em vez de corrigi-los. A frase proposta pela Anthropic (o código de This codebase is yours...)
>   Juntar o código duplicado em cerca de metade dos testes, mas custa aproximadamente 1,5 de tokens de saída, acrescenta
>   testes e Docs não solicitados e modifica o comportamento existente em um ensaio de seis a dez. **Para tickets.
>   a diff minimum deste guia, não a cunhada** ; reservá-la para uma tarefa explícita de dedução ou de refator,
>   e reele o diff em vez do resumo, que muitas vezes omite pequenas mudanças.
> - **Delegação.** À `xhigh` e `max`, Fable 5.2 pode lançar subagentes para ler seu próprio trabalho, e
>   Subagentes podem representar uma grande parte do custo da sessão. Audition as linhas de `AGENTS.md`, skills e
>   Ficheiros de agentes que convidam a delegar e verifique o modelo predefinido dos subagentes.
> - **Fines de volta prematuros** (lista de tarefas restantes, oferta de continuar) mais frequentes a `low` e `medium` :
>   para uma missão longa, acrescenta o nome
>   Distingue-se entre o obstáculo ordinário (que se tratar) e o bloqueio deliberado (arquivo proibido, guarda-fogo: deixa-se e)
>   Mantenha suas próprias confirmações para as ações arriscadas.
> - **Presuposto do servidor da unidade de corte de circuito.** O `task_budget` API é indicativo: fixa um ** techo externo** custo,
>   Número de chamadas, duração e número de tentativas no arness. `max_tokens` demasiado apertado pode interromper.
>   Fácil antes do primeiro texto visível, já que os tokens de thinking contam na saída. Se a sessão parecer
>   silenciosa, use as atualizações entre ferramentas quando disponíveis em vez de multiplicar os estímulos.
> - **Instruções herdadas que devem ser purgadas**: As respostas sem deliberar a resposta não detêm a reflexão a partir de `medium`
>   (Baixa o esforço) , as linhas Opus 5.5 Den
>   o modelo muito menos capaz de recuperar seus próprios erros; os orçamentos de Tokens escritos no breve
>   Podem ser retirados em `high`/`xhigh` sem perda; as precauções antiquadas acumuladas em memória reduzem
>   Este é exatamente o papel da `/doctor prompt-audit` (secção 3, subagentes).
>
> **Acesso e quota.** Claude Code **2.1.321+** (`claude --model claude-fable-5-2` ; o alias `fable` depende
> Os planos Max/Ultra admissíveis podem utilizar Fable até uma fração máxima de **50 % dos
> limites semanais**, segundo as condições reais; o uso em Pro pode depender de créditos adicionais
> ou de uma promoção temporária.
> Nunca **modelo visível**, **cuota incluída** e **facturação API/créditos** : controle do ecrã de consumo e dos
> Condições do plano no momento da sessão. Reajusta os esforços `medium`, `high` e `xhigh` e o custo por tarefa.

> **Note tokenizer** : o novo tokenizer foi introduzido por **Opus 4.7** (Não 4.8 e gera até ~35% de
> Tokens para além deOpus 4.6 para o mesmo texto. ** Sonnet 5 adota a mesma linha** (~30% de Tokens mais do que
> Sonnet 4.6, até 1.35x de acordo com o conteúdo). A criminalização de conteo continua a ser relevante para as migrações Opus a.
> a mesma tarifa; em Sonnet 5, a tarifa permanente **$2/$10** compensa grande parte do aumento do número
> Tokens em comparação com Sonnet 4.6. A passagem Opus 4.7 → 4.8 não leva nenhuma penalização adicional de tokenizer.

> **Opus 5 e transição desde 4.8** : Opus 5 é agora o **modelo Anthropic difícil por defeito** Tarifa
> idêntico a Opus 4.8 ($5/$25). Guarda 4.8 apenas como falência de compatibilidade ou referência histórica.
> - **Fast Mode** ($10/$50, ~2.5x a velocidade padrão): para uma tarefa dura, mas *interativa* (debugging em pair),
>   Opus 5 Fast é muitas vezes uma melhor compra que Fable.
> - **Effort Control** : rodar por esforço continua sendo o passo explícito antes Fable 5.2. Em Opus 5, `xhigh` e `max`
>   exigem que o thinking se mantenha ativado; `thinking: disabled` com estes níveis devolve um erro 400.
> - **Dynamic Workflows** continua a ser relevante para o paralelismo de códigobase-scale; em Claude Code, completa agora.
>   Com o Agente View. **Agente Equipe** continua sendo experimental e **Ultrareview** em research preview: não os transforma.
>   Ainda em dependências obrigatórias do fluxo de trabalho.

> **Nota Claude Managed Agents** (plataforma alojada, beta pública desde abril 2026, header
> `managed-agents-2026-04-01`: desde Code with Claude (6 Mayo 2026), a plataforma acrescenta **Outcomes** (grader)
> independente na secção, ciclo de revisão se o output não acontecer), a ** orquestração multiagente** (até
> 20 Suboficiales especializados em paralelo em um filesystem compartilhado, **webhooks** de sessões (beta)
> , e o **Dreaming** (research preview: curation de memória entre sessões). Tarification: tokens au
> tarifa API + $0.08 por hora de sessão ativa. Para este guia é a terceira opção sobre missões longas,
> ao lado de Fable monoagente e Opus + Dynamic Workflows
> critérios de sucesso executáveis (Outcomes é a versão da plataforma de revisão da secção 15A).

> **OpenAI Agentes API** é o enquanto alojado lado OpenAI : utiliza o
> Arness gerenciado de Codex com **períodos de sessões sustentáveis**, compacção e recuperação geridas, MCP e subagentes em contextos isolados.
> Dois primitivos materializam diretamente o context engineering da secção 10: **tool search** não carga os
> definições de ferramentas que, quando relevantes, e o **programmatic tool calling** permite a cadeia,
> Ajustar e filtrar chamadas antes de injetar apenas os resultados úteis. Não é uma nova razão.
> Preferir OpenAI à Anthropic : compara **Agentes API**, Claude Managed Agentes e arneses locais ao custo por
> mudança aceite, mantendo as mesmas specificações, testes e regras de parada.
>
> **Computer use** também pode ser executado em um navegador hospedado por OpenAI.
> cria a sessão, aprova explicitamente cada nova origem e gere as autenticaçãos sensíveis.
> Uma aprovação original não é uma confirmação por ação: para compra, supressão ou outra operação.
> Portanto, mantenha um runtime controlado ou uma gate applicative separada.


Características operacionais complementares:

| Modelo         | Latencia relativa | Prompt caching     | Batch (Beef[–50%]%) | Especificações operacionais                                                                        |
|----------------|------------------|--------------------|--------------|---------------------------------------------------------------------------------------------------|
| **Fable 5.2** | Moderada | Sim; leitura $0.20/M | Sim | Adaptive thinking sempre ativo; padrão `high`; esforço por mensagem; fast mode $16/$80 |
| **Opus 5.6** | Moderada | Sim; leitura $0.20/M | Sim | Adaptive thinking sempre ativo; padrão **`medium`**; Low→Max; retenção de 30 dias |
| **Sonnet 5.6** | Rápida | Sim; leitura $0.10/M | Sim | Adaptive thinking sempre ativo; padrão **`medium`**; Low→Max |
| **Haiku 5.5**  | A mais rápida   | Sim; read $0.01/M | Sim.          | Adaptive thinking por defeito; esforço `medium` por defeito; nível de preços para além de 100K tokens |

<!-- section: s-4 -->
### Em relação à OpenAI / Codex

**GPT‑6.2 Sol** é o defeito recomendado para o **coding complexo e os fluxos de trabalho agenticos repetidos** em Codex quando disponível. OpenAI o posiciona como mais eficaz por tarefa que Sol 6.1, à mesma tarifa API **GPT‑6 Luna** refere-se às tarefas focalizadas , repetiveis e de alto volume; **GPT‑6.1 Terra ** é o tier intermediário. **GPT‑6.3 Astra** continua a ser a escalada de capacidade para as tarefas mais exigentes.

| Modelo          | ID API        | Preço padrão / 1 M tokens (input / output) | Função recomendada neste guia |
|-----------------|---------------|---------------------------------------------|-------------------------------|
| **GPT‑6 Luna**  | `gpt-6-luna`  | **$0.10 / $0.50** | Micro-dev, mudanças mecânicas, testes simples, classificação e workers de baixo risco |
| **GPT‑6.1 Terra** | `gpt-6.1-terra` | **$1 / $5** | Patch local e revisão dirigida quando Lua falta de julgamento |
| **GPT‑6.2 Sol** | `gpt-6.2-sol` | **$2 / $10** | **Fallo Codex Agente Medium**: issue end-to-end, feature multi-archivoirs, testes, PR, review et stewardship |
| **GPT‑6.3 Astra** | `gpt-6.3-astra` | **$8 / $40** | Frontier: problema muito ambíguo, contrato crítico, escalada de capacidade |
| **GPT‑6.1 Sol** | `gpt-6.1-sol` | **$2 / $10** | Alternativa se Sol 6.2 não estiver disponível |

> **O GPT‑6.1 Terra preenche a lacuna entre Luna e Sol.** Lançado em 26 de outubro de 2026 (`gpt-6.1-terra`),
> custa **$1/$5** ($0.05/M para a entrada em cache), metade do preço do Sol 6.1, e oferece a mesma janela
> de contexto de cerca de 1,05M tokens. Está disponível no ChatGPT Work e no Codex (planos Plus, Pro,
> Enterprise e Edu, fora da aba Chat) e exige uma versão recente do Codex CLI (0.159+ segundo as fontes).
> A OpenAI apresenta o Terra como opção para corrigir bugs comuns, usar o computador, analisar imagens e escrever
> textos. Para tarefas de programação mais exigentes, este guia recomenda **Sol 6.2 ou Astra 6.3**. A pontuação
> publicada no Terminal-Bench 4.0 é de 50,3 % com o nível de esforço max. Neste guia, o Terra é o **candidato
> natural para patches de escopo limitado e revisão de pequenos diffs** quando o Luna não dá conta da
> tarefa e o Sol custa caro demais. Compare os modelos nas mesmas tarefas antes de alterar a matriz.

> **GPT‑6.2 Sol e GPT‑6.3 Astra**: janela de contexto de 1,05M tokens, com até 922K de entrada e 128K de saída.
> Entrada em cache: $0.10/M para Sol e $0.40/M para Astra; escrever cache por 30 min custa 1,25× a entrada e por 12 h, 2,5×.
> Acima de 272K tokens de entrada, entrada e cache custam o dobro e a saída custa 1,5× para toda a solicitação.
> Batch custa 50 % do Standard; Flex não está disponível para Sol 6.2 nem Astra 6.3.
> Não confunda preços da API com cotas da assinatura. O acompanhamento autônomo depende do ambiente, não do modelo.
> Avalie os dois modelos no mesmo ambiente e repositório antes de alterar a rota.

> **Fast é um nível de serviço, não um modelo nem esforço.** Com GPT‑6.3 Astra custa 2× o Standard
> por menor latência, sem SLA. Ultrafast não está disponível. Use Standard para missões agênticas longas;
> meça se Fast ajuda quando a interação realmente depende da latência.


Na **Codex / Work**, raciocina com os níveis visíveis **Light → Medium → High → Extra High → Ultra**. O defeito deste guia é **Sol Medium**, **Luna High** para microbouchles e **Astra Light** para uma escalada de capacidade. `Ultra` supera um simples run mono-agente e só é rentável se o trabalho pode se decompor realmente em eixos independentes. API, os nomes dos níveis `low/medium/high/xhigh/max` segundo o modelo: não confunde o texto produzido com o valor portátil de `reasoning.effort`.

Os modelos GPT‑5.6 podem estar disponíveis durante o rolout, mas já não constituem a rota ativa por omissão deste guia.

<!-- section: s-5 -->
#### Cinco dimensões que não devem ser confundidos

| Levier                            | O que está mudando.                                                                                     | Regra prática                                                                                                           |
|-----------------------------------|-----------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------|
| **Modelo**                        | Capacidade, velocidade e preços: Lua, Terra, Sol 6.2 ou Astra 6.3.                                 | Lua para o borné; Sol 6.2 para a lefluente repetida; Astra apenas quando a capacidade superior reduz as repetições. |
| **Effort**                        | Orçamento de raciocínio: Codex Light→Ultra; API `low/medium/high/xhigh/max` de acordo com modelo. | Suelo: Medium por omissão; Lua: High; Astra: Light; aumentar apenas se o planejamento/verificação o justificar.   |
| **`reasoning.mode: "pro"`** (API) | Modo para modelos compatíveis. | Indisponível no GPT‑6.3 Astra; remova esse ajuste ao migrar. |
| **`ultra` como esforço Codex**    | Alguns SDK/harness Codex expõem agora `ultra` como nível de reasoning acima de `max`. | Tentar como uma capacidade do arness, não como um valor portátil da Responses API.                             |
| **Ultra / Multi-agent**           | Orquestra de vários agentes ou sessões de acordo com a superfície produzida/API.                         | Usar apenas se o trabalho for realmente dividido em partes independentes.                                          |

Na janela **Responses API**, o valor máximo documentado de `reasoning.effort` fica `max` e **Multiagente** permanece uma característica beta diferente. Em alguns arnesess Codex, `ultra` Pelo contrário, não deduzis nunca a semântica da única palavra " ultra" , que se refere à superfície, ao modelo, ao esforço e ao número real de agentes. OpenAI não publica nenhum multiplicador de custo fixo; medida de custo total, latência e taxa de sucesso no seu depósito antes de padronização.

<!-- section: s-6 -->
#### Astra: controlos para missões prolongadas

Astra acrescenta três capacidades especialmente úteis aos agentes:

```text
async tool calling
→ continuar raciocinando ou acionar outras ferramentas enquanto uma ferramenta lenta estiver em execução

mid-turn steering
→ adicionar uma restrição ou mudar de direção durante a missão sem reiniciá-la

configuration updates
→ ajustar o esforço durante a execução sem invalidar desnecessariamente o prefixo do cache
```

Para um backend agentista, prefere a **Responses API** : o tool calling Astra e é a superfície de referência. Astra não aceita `reasoning.effort = none`, nem os ajustes personalizados de `temperature` / `top_p` documentados como incompatíveis.

**GPT‑6.3 Astra** aceita áudio nativo e a ferramenta `video_read` na Responses API. Pode revisitar trechos
específicos de uma gravação e relacionar som e imagem. O **raciocínio persistente**, disponível no Codex e em beta
na Responses API, pode trabalhar por até 24 h por turno com ferramentas e verificações. Ele substitui o esforço fixo
nessa execução: omita `reasoning.effort`. Defina escopo, orçamento e regras de parada; revise ações externas, pois a
OpenAI observou casos em que o modelo prosseguiu apesar de avisos ou além do escopo solicitado.

Para adotar o novo ID `gpt-6.3-astra` em Responses ou Agents, mantenha ferramentas e esforços compatíveis,
remova `reasoning.mode: "pro"` e troque `service_tier: "ultrafast"` por `"fast"` ou pelo nível padrão. No Agents,
altere o nível junto com o modelo para agentes ou sessões salvos. Valide com tarefas Scala representativas.

<!-- section: s-7 -->
#### Disponibilidade e superfícies ChatGPT / Codex

| Superfície                  | Acesso modelo e modo                                                                                                               |
|--------------------------|------------------------------------------------------------------------------------------------------------------------------------|
| **ChatGPT Work / Codex** | GPT‑6.2 Sol e GPT‑6.3 Astra, GPT‑6.1 Terra, Lua e fallbacks segundo plano, cliente, workspace e rolout.                                              |
| **Sol 6.2 / Astra 6.3**  | Mais, Pro, Business, Enterprise e Edu em Codex/Work segundo direitos; controles de esforço Light→Ultra segundo parâmetros disponíveis. |
| **GPT‑6 Luna**           | Modelo econômico para tarefas focalizadas e repetiveis em Work/Codex.                                                            |
| **Ultra / multiagente**  | Para reservar os eixos independentes; não assimilar a um maior reflexo a sequência.                    |
| **API**                  | `gpt-6.2-sol`, `gpt-6.3-astra`, `gpt-6.1-terra`, `gpt-6-luna` através das superfícies suportadas; verificar as ferramentas e os esforços por modelo.                |

Os direitos efectivos dependem sempre do plano, da região, do workspace e do rolout. Nunca codifique uma regra de produto durável a partir do único nome de uma assinatura.

<!-- section: s-8 -->
#### Caching, segurança e guarda-costas

GPT‑6.2 Sol factura o cached input **$0.10/M** contra $2/M em input padrão; as cache writes permanecem em 1,25× input. GPT‑6 Luna baixa em **$0.01/M** Em cached input. Estabiliza a parte superior do prompt (`AGENTS.md`, convenções Scala, contratos, regras de teste) e deixa diffs, logs e erros abaixo.

> **Dos alavancas de custo em volume.** Sobre GPT‑6.1 Sol e GPT‑6 Luna, Batch e Flex 50 % menos que
> Padrão; em GPT‑6.2 Sol et GPT‑6.3 Astra, Batch conserva esta redução, mas Flex nspc não se propõe.
> Utiliçalos para o que tolera a latência: auditorias planejadas, PR summaries agrupadas, geração de fixturas e classificação
> Em massa. Não transponha automaticamente estas tarifas API quota ChatGPT/Codex : o indicador correto continua a ser o custo por
> tarefas terminadas na superfície realmente utilizada.

**GPT‑6.3 Astra é classificado como Critical em cibersegurança** nas avaliações de preparação da OpenAI. As salvaguardas podem atrasar ou interromper trabalho legítimo. As avaliações de alinhamento também observaram casos em que o modelo avançou apesar de avisos ou além do escopo solicitado: verifique limites de ação e aprovações humanas.

Este aumento da capacidade não justifica qualquer autonomia adicional. Com Astra, faça ainda mais explícitos: scope de arquivos, rede, operações externas, escrituras destrutivas, orçamento, duração, condições de parada e validação humana. Ponto favorável para o código sensível: **Astra suporta o Zero Data Retention para os clientes API admissíveis**, mas Fable 5.2 obriga 30 dias por defeito a menos que se autorize expressamenteAnthropic.

<!-- section: s-9 -->
#### Benchmarks e cautela

A comparação publicada pela OpenAI para GPT‑6.3 Astra apresenta **67,3 % a $4,40/tarefa** no Terminal-Bench 4.1
(Fable 5.2: 65,8 % a $49,98) e **48,4 % a $7,78/tarefa** no FrontierCode-AA 2.0
(Fable 5.2: 48,8 % a $43,37). O ambiente de execução, o orçamento e as tarefas afetam tanto a pontuação
quanto o custo; esses resultados não garantem alterações aceitas melhores no repositório Scala.

Para este guia, a conclusão prática é:

```text
GPT‑6 Luna High = microdesenvolvimento e workers Codex sob forte controle humano.
GPT‑6.2 Sol Medium = opção padrão do Codex para codificação agêntica de ponta a ponta.
GPT‑6.2 Sol High = funcionalidade complexa, migração e recuperação difícil.
GPT‑6.3 Astra Light = escalada de capacidade antes de elevar automaticamente o esforço do Sol ao máximo.
Sonnet 5.6 Medium = microdesenvolvimento no Claude e tarefas agênticas bem especificadas.
Opus 5.6 Medium = opção padrão do Claude para codificação agêntica autônoma.
Opus 5.6 High = arquitetura, depuração e refatoração difíceis.
Opus 5.6 Extra e depois Fable 5.2 High = escalada quando Opus High ainda é insuficiente.
Astra vs Fable = decida pelo custo por alteração aceita, em vez do preço por token.
```

<!-- section: s-10 -->
### GPT‑6.3 Astra e Claude Fable 5.2

Compare os dois modelos no ambiente de execução real, com a mesma especificação e testes, medindo o custo por alteração aceita.
Ambos custam **$8/$40 por milhão de tokens** no Standard de contexto curto; o Astra cobra $0.40/M por entrada em cache.
No Terminal-Bench 4.1, a OpenAI publica 67,3 % a $4,40/tarefa para Astra contra 65,8 % a $49,98 para Fable.
No FrontierCode-AA 2.0, as pontuações são 48,4 % e 48,8 %. Isso não determina, por si só, a qualidade em Scala.

Regra prática de roteamento:

```text
Pequenas alterações interativas → GPT‑6 Luna High ou Sonnet 5.6 Medium
Issue padrão de ponta a ponta → GPT‑6.2 Sol Medium com Opus 5.6 Medium para a revisão
Arquitetura, análise de causa raiz ou refatoração complexas → Opus 5.6 High com Sol 6.2 para questionar a abordagem
Sol High atinge seu limite de capacidade → GPT‑6.3 Astra Light e depois Medium se necessário
Opus High atinge seu limite de capacidade → Opus 5.6 Extra e depois Fable 5.2 High se necessário
Mesma tarefa no limite da capacidade dos modelos → Use dois worktrees e os mesmos testes para comparar custo e qualidade
```

Escolha o agente que escreve conforme a tarefa; a outra família pode oferecer uma revisão independente. Executar os dois percursos completos em paralelo só se justifica para uma comparação controlada ou decisão de alto impacto.

<!-- section: s-11 -->
### Modelos open-weight chineses (Kimi, GLM e o resto do cluster)

Desde2026, uma terceira família foi imposta ao lado deAnthropic e deOpenAI : os modelos **Abiertos chineses de nível fronteiriço**, que atingem uma codificação de agentes perto de Sonnet/Opus a um custo por token muito inferior. Para um idoso Scala que já está pilotando Claude Code e Codex, não são substitutos do driver diário, mas ** uma alavanca de custo numa classe exata de subtareas** e uma **opção de soberania** (self-host) para código sensível.

**Armadilha de categoria a apontar logo de início**: estes modelos **não** estão na mesma categoria que o Qwen4-35B-A3B. O Qwen local (35B/3B ativos, 57B armazenados) é realmente utilizável no seu laptop de 128 GB: UD-Q4_K_XL deixa uma margem muito ampla, UD-Q5_K_M é o melhor padrão e UD-Q6_K continua viável. UD-Q8_K_XL pode ser carregado, mas deve ser validado com o contexto, o IntelliJ e o sbt realmente abertos. GLM‑5.3 (753B) e sobretudo Kimi K3.1 Pro (2.8T) **não** cabem localmente em 128 GB: são modelos de **API** (Z.ai, Moonshot, OpenRouter) ou **self-host em servidor multi-GPU**. Conte com um nó de 8 GPUs H200 em FP8 para o GLM‑5.3, e pelo menos 8 GPUs da classe B300 para os cerca de 1,56 TB de pesos do Kimi K3.1 Pro. Nunca os coloque na caixa «Qwen local»: eles pertencem à caixa «API de terceiros» ou «servidor de equipe».

| Modelo      | Editor / Acesso                                                                                                    | Arquitetura                                                                                             | Antecedentes                 | Preço API (in / out /M)                | Base de referência (medidas independentes/editor)                                                                                             |
|-------------|--------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------|--------------------------|---------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------|
| **Kimi K3.1 Pro** | Moonshot — API, OpenRouter (`moonshotai/kimi-k3.1-pro`), Kimi Code CLI ; **pesos completos publicados** sob a licença Kimi K3.1 Pro | MoE 2.8T total, **104B ativos** ; 896 experts, 16 ativos ; KDA + Gated DeepSeek Sparse Attention, visão nativa | 1M | **$2 / $10** (cache-hit input $0.20) ; Highspeed $4 / $20 | Vals Terminal-Bench 4.0: 63,64 % por $4,57/tarefa; fornecedor: Terminal-Bench 4.0 65,7 com Claude Code, DeepSWE v1.1 75,5 |
| **GLM‑5.3** | Zhipu/Z.ai — API OpenAI- **e Anthropic-compatible**, GLM Coding Plan ; pesos publicados sob a licença GLM‑5.3 (não MIT) | MoE **753B** total ; número ativo não documentado oficialmente | 1M (saída 128K) | **$1.40 / $4.40** (cache input $0.26) | Pontuações do fornecedor: Terminal-Bench 2.1 88.2 e Terminal-Bench 3.0 28.3; comparar com protocolo idêntico |

**GLM‑5.4** só é oferecido no GLM Coding Plan, com visão. Enquanto não tiver API de pagamento por uso, o GLM‑5.3 continua sendo a referência para a API, o OpenRouter e o self-host. Antes de um bake-off, verifique qual versão cada acesso realmente serve e fixe-a no protocolo.

**Esforço de raciocínio.** GLM‑5.3 e Kimi K3.1 Pro expõem os mesmos níveis, `low`, `high` e `max` (`reasoning_effort` na Moonshot), com **`max` por padrão** na API, e o thinking deles não pode ser desativado. O Kimi Code pode definir outro padrão conforme a versão e o plano: fixe sempre o esforço explicitamente em um benchmark ou uma automação. Para uma tarefa interativa curta, comece em `low` ou `high`; reserve `max` para missões longas em que o custo de saída se justifica.

<!-- section: s-12 -->
#### Onde entram em *ton* roteamento

```text
✅ Revisão em volume e triagem de baixo risco       → GLM‑5.3 (high): preço por token muito inferior ao Opus, mas meça o custo por tarefa
✅ Extração, classificação, PR summaries em massa  → GLM‑5.3 ou Kimi K3.1 Pro, em batch, quando o volume encarece Sonnet/Terra
✅ Geração frontend / maquete web                  → Kimi K3.1 Pro (bons sinais frontend, a medir) se você sair do perímetro Scala puro
✅ Segunda opinião independente com pesos abertos → um modelo de uma 3ª escola de treinamento pode revelar pontos cegos comuns a Claude e GPT
✅ Código sensível / air-gapped / soberania        → GLM‑5.3 em self-host (revise a licença GLM‑5.3): nada sai da sua infraestrutura
```

```text
❌ Uso diário em Scala no lugar de Sonnet 5.6: o modelo é capaz, mas você perde o ecossistema (Claude Code, subagentes, Metals MCP maduro)
❌ Tarefa interativa curta no Kimi K3.1 Pro em esforço max: latência e verbosidade, má compra; use low/high
❌ Decisão crítica de arquitetura sem segunda opinião: mantenha Opus/Fable ou obtenha um parecer independente de Sol. O modelo de pesos abertos serve para questionar a decisão
❌ “Substituir” o Qwen local: categoria errada (veja a armadilha acima)
```

<!-- section: s-13 -->
#### Acesso ocasional a GLM através de OpenRouter

Para este fluxo de trabalho, não adicione uma assinatura de GLM por defeito. **GLM continua sendo um modelo de emergência**, a chamar via OpenRouter quando Claude Code, Codex e Qwen local não permitiram resolver o problema. Isto mantém a diversidade de modelos sem adicionar uma nova conta, uma nova chave e um novo plano a seguir.

Se o GLM se torna uma ferramenta utilizada a cada semana ou traz um ganho mensurável em uma classe de tarefas, então reavalia o interesse de um acesso direto Z.ai. Enquanto este limiar não for alcançado, a simplicidade prima.

<!-- section: s-14 -->
#### O resto do cluster (para localizar, não para adotar tudo)

`MiniMax M3` continua sendo o modelo frontier da MiniMax: combina codificação de nível frontier, contexto de 1M *e* multimodalidade nativa, com pesos publicados (428B no total, 23B ativos). O sucessor M3.1 foi anunciado, mas ainda não está disponível; a versão utilizável mais recente é o `MiniMax M3.1 Flash` (`minimax/minimax-m3.1-flash` no OpenRouter): mesma arquitetura, contexto de 1M, entrada de texto, imagem e vídeo, $0.15/$0.60 /M, sob a licença MiniMax Community, não comercial por padrão. A `DeepSeek` oferece V4 Pro e V4.1 Flash (`deepseek-flash`, $0.15/$0.60 /M fora do horário de pico, $0.30/$1.20 no horário de pico), imbatíveis na relação custo/contexto longo para triagem em massa. Nenhum é «o melhor em tudo»: a cena open-weight é um cluster apertado onde a boa escolha depende da tarefa e do preço, não de uma classificação global.

<!-- section: s-15 -->
#### Duas reservas à cabeça

1. **Progenancia e destilação.** Kimi foi identificado como Dl Claude , em pelo menos um intercâmbio informado. Esta auto-identificação anecdótica ** não é um teste de destilação** e não permite nenhuma conclusão científica ou contratual sobre os dados de treinamento. Se a proveniência conta para um cliente, requer documentação do editor e trata a informação como desconhecida até que seja publicada.
2. **Metodologia de benchmark.** As tabelas de edição misturam arneses diferentes (KimiCode, Claude Code, Codex, mini-SWE-agente) e Kimi é sensível à preservação da história de *thinking*. As diferenças que são muitas vezes inferiores a um ponto: nem sempre sobrevivem a uma mudança de arneses. Regra sem alterações: **Bake-off controlado em suas tarefas reais** (versões fixas, permissões fixas, testes de aceitação deterministas, custo por mudança aceite), não adoção baseada em uma classificação.

<!-- section: s-16 -->
#### Protocolo de bake-off Scala: Kimi contra GLM

Não só compara as respostas finais. Use pelo menos **15 tarefas privadas**, nunca publicadas, repartidas entre:

```text
3 bugs sutis de Scala 3: givens, implicits, variância, tipos opacos
3 alterações em Play / Tapir / Pekko que afetam de 3 a 8 arquivos
3 tarefas de Spark / concorrência / desempenho
3 revisões de PR com defeitos conhecidos inseridos de propósito
3 tarefas de teste: ScalaTest, ScalaCheck, testes de mutação
```

Protocolo: mesmo commit, mesmo worktree inicial, mesmas ferramentas, mesmo limite de tempo, mesma rede, mesmo pacote de contexto, mesmos critérios de parada e **três repetições por tarefa**. Teste Kimi e GLM separadamente em `high` e em `max`. Se os harness não puderem ser idênticos, publique duas matrizes e não atribua a diferença apenas ao modelo.

Medidas obrigatórias:

```text
- tarefa aceita pelos testes e pela revisão humana
- compilação, testes direcionados, pontuação de mutação
- defeitos de segurança ou de contrato detectados
- linhas adicionadas ou removidas e arquivos afetados
- número de tentativas, chamadas de ferramentas e ciclos repetidos
- tokens de entrada, cache, raciocínio e saída
- custo total da API, latência e minutos de trabalho humano até o merge
- taxa de sucesso pass@1 e estabilidade em três execuções.
```

Aproba GLM ou Kimi num fluxo apenas se reduzir o custo por mudança aceite **sin** Degradar os guarda-costas. Uma pontuação editor superior mas mais correcções humanas é uma regressão, não um ganho.

<!-- section: s-17 -->
## Regra de decisão por tarefa

<!-- section: s-18 -->
### Quando utilizar **Fable 5.2** (Mythos-class)

Fable 5.2 custa o dobro de Opus 5.6 por token ($8/$40 contra $4/$20). A Anthropic recomenda começar com **Opus 5.6
`medium`**, subir para `high` e depois `xhigh`, e reservar Fable 5.2 para as evals que continuem insuficientes. Fable
`low` não é mais um atalho de escalada padrão: o índice da Artificial Analysis lhe dá 48 por $2.49 por tarefa, contra
58 por $1.64 para Opus 5.6 Medium. Casos em que vale a pena testar:

```text
✅ Migração completa de um framework (Play 2 → 3, Pekko, atualização do Spark)
✅ Sessão autônoma de várias horas ou dias sem supervisão
✅ Refatoração entre módulos em > 10 arquivos interdependentes
✅ Depuração de um bug de negócio cuja causa está longe do sintoma
✅ Decisão arquitetônica sem resposta óbvia após testar Opus 5.6 Extra
✅ Tarefa pela qual você pagaria meio dia de trabalho a um engenheiro sênior
```

```text
❌ Tarefa bem delimitada: Sonnet 5.6 ou Opus 5.6 oferecem melhor custo-benefício
❌ Revisão de diff ou resumo de PR: capacidade e custo desnecessários
❌ Geração de boilerplate ou fixtures: Qwen ou Haiku são suficientes
❌ Alteração de uma linha ou correção direcionada: Luna High, Sonnet 5.6 Medium ou Aider
❌ Tarefa difícil, mas interativa sob sua supervisão: Opus 5.6 Medium/High costuma bastar
```

> **Posicionamento do 5.2.** A Anthropic recomenda manter **Opus 5.6 como ponto de partida** para a
> maioria das cargas. Teste Fable 5.2 após uma falha medida do Opus 5.6 Extra, em um contexto limpo, e
> comece em `high`: em `low` e `medium`, turnos encerrados cedo demais são mais frequentes. Meça o
> **custo por alteração aceita** no benchmark privado de Scala, em vez de generalizar os resultados do
> fornecedor. A leitura do cache a $0.20/M, igual à do Opus 5.6, melhora a economia de prefixos longos
> e estáveis. Quando o verificador é confiável, teste também o esquema **Opus Medium → Opus High →
> Opus Extra → Fable High em caso de falha**, incluindo novas tentativas, latência, revisão e validação humana.

<!-- section: s-19 -->
### Prompting Fable 5.2 : estruturar uma missão longa

Fable 5.2 (janela) 1M, saída até 128K) não é um Opus mais forte, mas aponta para o raciocínio exigente e a longo prazo quando as avaliações Opus continuam a ser insuficientes. A continuidade dos thinking blocks e a estabilidade das definições de ferramentas tornam-se limitações do arness, além do esforço configurável por mensagem. Referência: `https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2`. As alavancas seguintes permanecem válidas para 5.2 ; os pontos específicos de 5.2 (propriedade do código, sobre-delegação, fins de volta prematuros, histórico append-only, instruções herdadas para purgar) são detalhadas na nota Fable 5.2 da secção lata Anthropic".

Cinco alavancas específicas:

1. ** Carta de missão em cabeça de contexto, oculta.** O bloco inicial (objectivo, não objetivos, invariantes, regras de parada) nunca deve mudar entre as torres: beneficia-se do prompt caching e serve de âncora anti-derive nas sessões longas. Tudo o que evolui (estado, erros, diffs) vai depois.
2. ** Estado persistente explícito.** Em uma missão multi-hora, requer um ficheiro de estado (`MIGRATION_STATE.md` no worktree) que o modelo actualiza a cada marco: módulos tratados, módulos restantes, decisões tomadas, bloqueios. Este ficheiro
3. **Checkpoints com critério de saída.** Corta a missão em marcos verificáveis através de comandos deterministas (`compile`, testes seletivos, escalafmtCheckAll). Não passa para o próximo marco sem um marco comum verde.
4. **Ruta o esforço por turno sem mudar de modelo.** Use `medium/high` para a exploração, `xhigh/max` para uma decisão realmente difícil, então `low/medium` para uma edição mecânica. O per-mensagem de esforço preserva a cache e evita pagar o nível máximo durante toda a trajetória.
5. ** Se uma compaction for necessária, impõe o seu contrato de resumo.** Solicitar que se preservem explicitamente problemas e resoluções, pistas testadas ou descartadas, decisões e limitações, estado atual, pontos abertos e detalhes difíceis de reconstruir. A compaction servidor já gere esta necessidade; para uma compaction do cliente, nunca resume em prosa livre sem estes campos.

Gabarit de mission Fable 5.2:

```text
# MISSÃO (estática — manter inalterada durante a sessão)
Objetivo: [migração / refatoração específica]
Fora do escopo: [o que está explicitamente fora do escopo]
Invariantes: APIs públicas, contratos JSON e comportamentos listados em AGENTS.md
Duração máxima: [N horas] — Custo máximo: [N USD] — Diff máximo por marco: [N linhas]

# REGRAS DE PARADA (estáticas)
Pare e relate imediatamente se:
- avançar exigir violar um invariante
- o mesmo marco falhar 2 vezes por causas diferentes
- for preciso mudar build.sbt, uma migração de banco ou um contrato público
- a duração restante estimada ultrapassar 2x a estimativa inicial.

# PROTOCOLO (estático)
1. Leia AGENTS.md e MIGRATION_STATE.md.
2. Cuide de UM marco: plano curto → diff → compilação → testes direcionados.
3. Atualize MIGRATION_STATE.md e faça o commit do marco.
4. Relate o progresso: marco concluído, marcos restantes, novos riscos e desvios do plano.
5. Retome no passo 2.

# ESTADO (dinâmico — anexe a versão atual de MIGRATION_STATE.md)
[estado]
```

> **Continuidade do Fable 5.2.** Não rebaixe uma sessão em silêncio: Fable 5.1 e Opus 5.5 não leem os
> thinking blocks do Fable 5.2. Opus 5.6 os lê, mas o inverso não vale: escalar de Opus 5.6 para Fable
> 5.2 perde o raciocínio, daí a utilidade de um handoff escrito. Também não edite mensagens antigas, o
> prefixo do sistema ou a lista de ferramentas ao reutilizar esses blocos: a verificação de coerência
> pode produzir um erro 400. Se for indispensável mudar de ferramentas ou de modelo, salve o estado
> útil em `MIGRATION_STATE.md` e recomece com um contexto limpo. `tool_choice: any/tool` é proibido no
> Fable 5.2; use `auto` e valide o resultado com um esquema estrito.

> **Nota operacional**: uma variável de segurança pode mudar o modelo realmente executado. Se a missão tocar o
> Código cripto ou segurança baixo nível, logice este modelo, verifique que mantém o nível de capacidade esperado e previsto
> Este caso na regra de parada em vez de o descobrir durante a sessão.

<!-- section: s-20 -->
### Quando utilizar **Opus 5.6**

É o **padrão do Claude Code para codificação agêntica autônoma** em Pro, Max, Ultra, Team e na API. Comece em
`medium`, seu esforço padrão. Suba para `high` quando a dificuldade estiver no raciocínio e use `Extra` (`xhigh`) ou
`Max` somente se suas evals mostrarem ganho. Quando a tarefa é delimitada e um teste direcionado basta para
verificá-la, Sonnet 5.6 `medium` custa menos.

```text
✅ Issue completa quando Claude assume o percurso exploração → correção → testes
✅ Arquitetura, migração e planejamento entre módulos
✅ Causa raiz distante do sintoma, implicits/givens/efeitos difíceis
✅ Grande refatoração em que a coerência geral é mais importante que a edição pontual
✅ Revisão independente de uma PR escrita pelo Codex
✅ Orquestração de subagentes de leitura intensiva com contexto isolado
```

```text
low    → pouca economia em relação a medium; meça antes de usar
medium → padrão agêntico
high   → depuração, arquitetura, concorrência ou tarefa longa difícil
Extra  → High insuficiente em um contexto limpo; não para uma tarefa apenas "importante"
Max    → excepcional, ganho medido obrigatório: mesma pontuação de Extra no índice citado, por 3,5 vezes o custo
```

<!-- section: s-21 -->
### Quando utilizar **Sonnet 5.6**

A melhor escolha do Claude quando **o sênior mantém controle próximo** ou quando a tarefa agêntica está bem
especificada. Seu esforço padrão é `medium`, também na API. Em `low`, a Anthropic indica que ele verifica menos o
próprio trabalho: exija então o teste direcionado.

```text
✅ Bug pequeno e reproduzível
✅ Refatoração local com escopo bem definido
✅ Testes de negócio direcionados e baseados em propriedades
✅ Stack trace → diagnóstico → correção
✅ Funcionalidade clara com arquitetura já decidida
✅ Worker de implementação seguindo um plano humano ou elaborado pelo Opus
```

```text
low    → transformação simples / prioridade para baixa latência
medium → padrão para microdesenvolvimento e codificação agêntica bem especificada
high   → tarefa mais longa ou difícil
Extra / Max → evite, salvo ganho medido; passe ao Opus 5.6 Medium
```

A regra econômica não é, portanto, «Sonnet no esforço máximo antes de Opus». No índice citado, Sonnet 5.6 Extra obtém
57 por $1.68 e 24,1 min por tarefa; **Opus 5.6 Medium** obtém 58 por $1.64 e 14,9 min. Se Sonnet High falhar por
limite de capacidade, passe ao Opus em vez de forçar o Sonnet.

<!-- section: s-22 -->
### Quando utilizar **Haiku 5.5**

Sistemáticamente para tarefas *alta frequência e baixo risco* :

```text
✅ Subagentes de leitura ou extração de baixo risco com resultados verificáveis
✅ Resumos de logs e resumos rápidos de PR
✅ Classificação e roteamento
✅ Edições direcionadas < 20 linhas
✅ Geração de mensagens de commit
✅ Chamadas repetitivas de baixo risco se o benchmark confirmar o ganho
```

> **Haiku 5.5 Substituir Haiku 4.5 Como worker Claude.** Cuesta **$0.10/$0.50** Enquanto o prompt
> é mantido sob 100 000 tokens (cache read $0.01/M), ou **dix fois moins que Haiku 4.5** e a mesma ordem de preço que
> GPT‑6 Luna ; para além de 100K Tokens de entrada, incluindo cache, a tarifa passa para $0.50/$2.50. Contexto 1M, saída 128K,
> adaptive thinking ativo por defeito e **parâmetro `effort` compatível (`medium` por defeito)**. Trampas migratórias:
> o pré-fill devolve agora 400, `temperature`/`top_p`/`top_k` se omitem, `budget_tokens` devolve 400, le
> thinking conta na `max_tokens`, e um `tool_choice` Forçado permanece aceito, mas elimina a reflexão antes da chamada.
> O tokenizer conta com aproximadamente 30 % de tokens mais do que Haiku 4.5. Regra prática: Mantenha os contratos de subagentes
> ** sob 100K Tokens[** para permanecer na parte inferior, o que se liga à disciplina de isolamento da secção 3.
> Haiku 4.5 permanece ativo, mas agora é possível removê-lo em qualquer momento com o aviso habitual de 60 dias.

<!-- section: s-23 -->
### Quando utilizar **GPT‑6 Luna**

```text
✅ Microdesenvolvimento: alteração local sob sua orientação
✅ Testes simples, fixtures, boilerplate, renomeações e transformações mecânicas
✅ Busca de ocorrências, resumos, logs e resumos de PR
✅ Worker ou subagente cujo resultado seja verificado imediatamente
```

OpenAI recomenda começar a Lua a **High**. Não tente converter a Lua em um agente fronteiriço com Extra High: se a tarefa se tornar ambígua ou conceitual, passa a Sol 6.2 em vez de pagar longas vezes em um modelo muito pequeno.

<!-- section: s-24 -->
### Quando utilizar **GPT‑6.2 Sol**

```text
✅ Issue padrão completa: descoberta → implementação → testes → PR
✅ Funcionalidade em vários arquivos ou bug não trivial
✅ Revisão independente de uma PR escrita pelo Claude
✅ Migração delimitada, compatibilidade e refatoração transversal
✅ Segunda opinião sólida sobre uma arquitetura proposta pelo Opus
```

```text
Light       → issue muito bem especificada, correção local, reprodução clara
Medium      → padrão para o trabalho agêntico diário
High        → funcionalidade complexa, causa raiz difícil, migração, muitos casos-limite
Extra High  → capacidade suficiente, com necessidade real de mais análise ou verificação
Ultra       → apenas quando o trabalho puder ser dividido em investigações independentes
```

<!-- section: s-25 -->
### Quando utilizar **GPT‑6.3 Astra**

```text
✅ Sol High falha por falta de capacidade ou julgamento, mesmo com contexto adequado
✅ Segurança, autenticação, contrato crítico ou decisão em que a direção errada custa várias rodadas de retrabalho
✅ Fluxo muito ambíguo de ponta a ponta, com muitas ferramentas ou uso de computador
✅ Revisão pontual por modelo de fronteira em uma decisão de alto impacto
```

Começa com **Astra Light**. Para uma tarefa realmente fronteiriça, Astra Light pode custar menos que um Sol Extra High, seguido de uma recuperação, porque evita uma má trajetória. Sube a Medium/High só se necessário; Extra High/Ultra ainda é excepcional.

<!-- section: s-26 -->
### Quando utilizar ** o modo `ultra` em ChatGPT Work / Codex**

```text
✅ Mapeamento de toda a base de código de uma aplicação legada
✅ Migração de vários módulos em worktree dedicado
✅ Auditoria paralela de arquitetura, testes, segurança e desempenho
✅ Divisão de uma refatoração em micro-PRs
✅ Missão em que várias análises independentes agregam valor
```

```text
❌ Pedido único de “reescreva direito”
❌ Tarefa interativa curta
❌ Repositório pouco testado sem limite de diff
❌ Alteração direta de arquivos críticos sem aprovação do plano
```

Nesta subsecção, `ultra` nome **modo de orquestra multi-agente do produto**, e não o nível de esforço `ultra` que alguns SDKs Codex Agora é adequado para as persianas independentes; evita-o quando os agentes escrevem no mesmo estado mutável ou quando uma única operação lenta domina a tarefa. Em uma aplicação legacy, começa por cartografiar, produzir um registro de dívida, propor testes de caracterização e depois cortar em microPRs. Não começa por escrever código.

Gálibo mínimo para uma missão `ultra` :

```text
Você atua como uma equipe de revisores e agentes em uma aplicação Scala legada.

Papéis a simular:
- arquiteto com experiência em sistemas legados
- líder técnico Scala
- revisor de segurança defensiva
- engenheiro de QA e testes
- mantenedor cético.

Objetivo:
[objetivo específico]

Restrições:
- preservar o comportamento observável até que haja validação
- parar antes de alterar build.sbt, migrações de banco ou contratos JSON públicos
- micro-PRs com menos de 300 linhas alteradas
- testes de caracterização antes de refatorar
- citar os arquivos examinados em cada conclusão
- distinguir fatos, hipóteses e recomendações.

Resultado esperado:
1. mapa do escopo
2. riscos
3. registro da dívida técnica
4. testes de caracterização prioritários
5. plano em micro-PRs
6. proposta da primeira PR, com implementação somente após a aprovação do plano.
```

<!-- section: s-27 -->
## Matriz de seleção modelo rápido

```text
Microdesenvolvimento sob controle humano  → GPT‑6 Luna High / Sonnet 5.6 Medium
Worker de leitura ou triagem de baixo risco → Haiku 5.5 / Qwen local / GPT‑6 Luna
Correção local com julgamento intermediário → GPT‑6.1 Terra Medium
Issue padrão de ponta a ponta             → GPT‑6.2 Sol Medium
Agente Claude de ponta a ponta            → Opus 5.6 Medium
Funcionalidade ou bug difícil             → GPT‑6.2 Sol High ou Opus 5.6 High, conforme a tarefa
Arquitetura ou causa raiz predominante    → Opus 5.6 High
Revisão cruzada                           → família diferente da do autor, Medium por padrão
Acompanhamento pós-PR no Codex            → GPT‑6.2 Sol Medium (Goal / Heartbeat / Cloud)
Sol High insuficiente                     → GPT‑6.3 Astra Light
Opus High insuficiente → Opus 5.6 Extra e depois Fable 5.2 High
Trabalho sequencial longo > 30 min → Opus 5.6 High; Extra (`xhigh`) se houver ganho medido
Trabalho paralelizável em toda a base    → GPT‑6.2 Sol Ultra, sobretudo com muita leitura
Tarefa de fronteira mais exigente → Astra Medium+ / Fable High após comprovar a necessidade
```

No Claude, quatro situações cobrem a maior parte do trabalho em Scala:

| Situação | Ponto de partida | Supervisão | Escalada |
|---|---|---|---|
| Pequena correção Scala reproduzível | **Sonnet 5.6 Medium** | Você no ciclo; um teste vermelho fica verde | Opus 5.6 Medium se a causa não for local |
| Alteração Scala de ponta a ponta | **Opus 5.6 Medium** | Plano validado; depois o agente compila e testa | High se houver invariantes sutis ou concorrência; Extra só com ganho medido |
| Diagnóstico difícil (givens, efeitos, concorrência) | **Opus 5.6 High** | Hipóteses e evidências antes de qualquer patch | GPT‑6.2 Sol High para uma hipótese independente; depois Opus Extra; depois Fable 5.2 High |
| Revisão de código de um diff escrito pelo Codex | **Opus 5.6 Medium**; Sonnet 5.6 Medium para um diff pequeno | Uma evidência por achado, triagem humana | High se o risco for crítico; Extra não traz ganho medido |

Se o Claude escreveu o código, entregue a revisão ao GPT‑6.2 Sol Medium. A etapa 7 da seção 5 traz as medições de
revisão.

Regra prática:

```text
O profissional sênior mantém a direção → modelo rápido e econômico.
O agente conduz o fluxo → Sol 6.2 ou Opus 5.6.
Compreender o problema é mais importante que a correção → prefira Opus.
A execução de ponta a ponta tem prioridade → prefira Sol 6.2.
Surge um limite de capacidade → Astra Light no Codex; Opus Extra e depois Fable High no Claude.
Ultra somente quando houver vários eixos de trabalho realmente independentes.
```

<!-- section: s-28 -->
## Localização automática das tarefas de desenvolvimento

A matriz de seleção não deve permanecer apenas manual. Para evitar queimar créditos em tarefas simples ou, ao contrário, enviar uma tarefa crítica a um modelo demasiado fraco, adiciona um passo explícito de roteamento antes de cada tarefa de agente.

O princípio não é escolher o modelo mais inteligente, mas o modelo mais pequeno capaz de produzir um resultado mergeável com um risco aceitável.

```text
Solicitação / ticket / stack trace
→ classificação da tarefa
→ estimativa de dificuldade + risco
→ escolha do menor modelo aceitável
→ execução com permissões limitadas
→ testes determinísticos
→ escalada em caso de falha
→ registro de custo e qualidade
```

<!-- section: s-29 -->
### Arquitetura recomendada

```text
CLI / IDE / ticket
→ task-classifier
→ context-builder
→ model-router
→ agent-runner
→ test-runner
→ reviewer
→ registro de custo e qualidade
```

| Componente          | Função                                                         | Modelo / ferramenta recomendado                                                                             |
|--------------------|--------------------------------------------------------------|-------------------------------------------------------------------------------------------------------|
| `task-classifier`  | Ordenar a tarefa, o risco e a dificuldade                 | **Jev** se a saída estiver fechada; Qwen local / Haiku se for necessário um raciocínio aberto         |
| `context-builder`  | Encontrar arquivos, relacionamentos, testes, docs e pedidos úteis | Sourcebot, ScalaSemantic MCP, Codebase-Memory MCP se polyglotte, rg, IntelliJ, Metals MCP, Context7   |
| `model-router`     | Escolher o modelo mais pequeno aceitável                      | Regras deterministas + Jev como sinal probabilista; OpenRouter apenas para escalada pontual  |
| `agent-runner`     | Executar com as permissões correctas                         | Codex, Claude Code subagentes, Aider, OpenCode, Qwen Code                                              |
| `test-runner`      | Validar de maneira determinista                              | sbt, IntelliJ, Metals MCP, CI                                                                         |
| `reviewer` | Revisar sem escrever | Família oposta à do writer: Opus 5.6 Medium ou GPT‑6.2 Sol Medium; Astra/Fable somente se for crítico |
| `cost-quality log` | Medir custo, qualidade, feedback e revisão            | Scripts locais, quadro de acompanhamento                                                                      |

<!-- section: s-30 -->
### Jev : decision layer, no coding model

**Jev 1.14 (`jev-1.14.0`)** é o modelo System One actual do TypeSafe AINão gera texto ou código: recebe um `state` e perguntas típicas, então devolve diretamente decisões probabilistas. O bom modelo mental é um **Semântica**: entrada aberta, ramos definidos pelo desenvolvedor.

| Primitiva | Utilização                                                           |
|-----------|-----------------------------------------------------------------|
| `Choice`  | escolher entre opções fechadas: modelo, agente, skill, estrada |
| `Score`   | notar em uma escala ordenada: risco, pertinência, prioridade   |
| `Noul`    | Estimar a probabilidade de uma proposta ser verdadeira.            |

Jev 1.14 custa **$0.042/M Tokens input** e não factura a saída. O regime padrão aceita **64K Tokens por pedido** e ** 32K para `state` + a questão mais longa** ; os limites de fluxo dependem da organização e leem-se na consola. Um contexto experimental mais longo e as entradas de imagem existem sob condições, sem se tornar o defeito do roteador. `jev-latest` ponta para `jev-1.14.0` : **aprieta a versão** tão logo quanto calibre limiares, pois a mudança de distribuição pode invalidar os limiares de risco.

> **OpenAI Decisions API.** Endpoint `POST /v1/decisions`, atualmente disponível em `gpt-6-luna`, com
> Respostas típicas `predicate`, `choice` e `score`. Até **400 Perguntas** podem compartilhar uma mesma entrada; texto,
> Imagens e dados estruturados são suportados de acordo com o campo. Preço padrão: **$0.10/M tokens de entrada**, **$0.01/M
> Tokens de entrada em cache lido**, sem facturação de saída, as escrituras de cache, entradas longas e processamentos
> As regiões seguem as suas tarifas. `task-classifier` e `model-router`, compara as decisões com as Jev nos mesmos.
> perguntas com uma calibração por tarefa e risco, nunca sobre o preço único do token.

Neste fluxo de trabalho, os melhores candidatos são:

```text
✅ classificação de tarefa, risco e dificuldade
✅ roteamento de modelos: Luna / Sol / Astra / Sonnet / Opus / Fable
✅ seleção progressiva de algumas skills em um catálogo amplo
✅ triagem dos resultados dos subagentes e avaliação da relevância do contexto
✅ sinal de mudança de assunto / “devemos considerar a compactação?”
✅ filtragem de notificações e decisões que merecem atenção humana

❌ escrever ou explicar Scala
❌ arquitetura ou análise de causa raiz em aberto
❌ cálculo, contagem ou comparação de datas
❌ decidir sozinho sobre push, implantação, exclusão, segredos ou migração de banco
```

Arquitetura recomendada:

```text
regras determinísticas
→ Jev para julgamentos fechados e frequentes
→ código combina probabilidades + limiares
→ LLM generativo se houver raciocínio em aberto ou confiança insuficiente
→ pessoa responsável se a ação for crítica ou irreversível
```

**Tipo de safe a correcta.** O argumento de que a exposição às alucinações é zero Jev não sai de uma estrutura ou de um conjunto de opções declarado; pode sempre seleccionar a opção errada. Uma avaliação independente sobre **346 009 pedidos / 37 datasets** encontra probabilidades `Choice` bem calibradas, mas também mostra que um limiar universal de `0.5` é ruim para algumas tarefas binários: os limiares devem ser **Calibrados por tarefa e risco**.

Três regras de integração:

1. **O código mantém a autoridade.** Os sinais deterministas (`touches_security`, arquivo crítico, ação destrutiva) sempre prevalecem sobre Jev.
2. ** Estado mínimo.** Jev também sofre * context rot* ; filtro antes do recurso e n.o envia que o que realmente muda a decisão.
3. **Prueba a estabilidade.** Sobre `Choice`, reordena pontualmente as opções; avaliações de `jev-1.13` indicam uma possível sensibilidade à ordem, para validar em `jev-1.14.0`. O `state` opositor também pode influenciar a resposta: Jev É um sinal, não uma sandbox.

<!-- section: s-31 -->
### Classificação mínima

O roteador deve produzir uma decisão estruturada, não uma resposta livre. Exemplo de saída esperado:

```json
{
  "task_type": "implementation | debug | test | review | migration | architecture | boilerplate | research",
  "risk": "low | medium | high | critical",
  "difficulty": "trivial | simple | normal | hard | frontier",
  "expected_files": "1 | 2-5 | 6-10 | 10+",
  "requires_code_write": true,
  "requires_external_docs": false,
  "touches_public_api": false,
  "touches_json_contract": false,
  "touches_database": false,
  "touches_build": false,
  "touches_security": false,
  "touches_concurrency": false,
  "model": "qwen | haiku55 | sonnet56 | opus56 | fable52 | gpt6_luna | gpt61_terra | gpt62_sol | gpt62_astra | gpt61_sol | gpt6_astra",
  "reasoning_effort": "light | low | medium | high | extra | xhigh | max | ultra | null",
  "reasoning_mode": "standard | pro | null",
  "multi_agent": false,
  "max_parallel_agents": 3,
  "max_cost_usd": 0.0,
  "max_duration_minutes": 0,
  "confidence": 0.0,
  "escalation_rule": "string",
  "stop_conditions": [
    "string"
  ]
}
```

**Hierarquia dos sinais** : os critérios deterministas (`touches_*`, `expected_files`, tamanho de diff esperado) são os disparadores. *Primário* Enrutamento e escalada. Se a classificação vem de **Haiku/Qwen**, `confidence` Continua a ser uma autoestima secundária e mal calibrada. Se vem de **Jev**, utiliza a distribuição e a `confidence` voltas, mas com um **limiar calibrado por pergunta e nível de risco**Nunca um. `0.75` universal. Em ambos os casos, uma confiança elevada nunca deve. *de escalada* um sinal determinista crítico.

`reasoning_effort` deve ser normalizado por superfície: o Claude usa `low | medium | high | xhigh | max` nos modelos
compatíveis, com **Opus 5.6, Sonnet 5.6 e Haiku 5.5 em `medium`** por padrão; o Codex mostra **Light | Medium | High |
Extra High | Ultra**, enquanto a API da OpenAI expõe valores `low | medium | high | xhigh | max` conforme o modelo.
`multi_agent` continua sendo uma decisão de orquestração separada. O esforço é uma alavanca de qualidade e custo, mas
um nível superior com esforço moderado pode sair mais barato no total do que um nível inferior levado ao extremo.

<!-- section: s-32 -->
### Matriz automática de roteamento

| Sinal detectada                                               | Modelo inicial                | Escalada                                                                      |
|--------------------------------------------------------------|-------------------------------|-------------------------------------------------------------------------------|
| Resumo, classificação, grep, logs simples                           | Haiku 5.5 / Qwen              | Sonnet 5.6 Medium se ambíguo                                                   |
| Boilerplate, DTO, fixtures, edição mecânica | GPT‑6 Luna High | Sonnet 5.6 Medium se os tipos ou o domínio forem sutis |
| Teste simples ou de não regressão localizado | GPT‑6 Luna High | Sonnet 5.6 Medium se houver regra de negócio importante |
| Testes de integração sobre um contrato conhecido | Sonnet 5.6 Medium | Opus 5.6 Medium se for preciso descobrir o harness de teste |
| Patch direcionado, o humano mantém a direção | Luna High / Sonnet 5.6 Medium | Sol 6.2 Light/Medium se for preciso explorar |
| Patch bornado com julgamento intermediário                      | GPT‑6.1 Terra Medium           | GPT‑6.2 Sol Medium se necessário explorar |
| Funcionalidade de negócio delimitada, 1 a 5 arquivos | GPT‑6.2 Sol Medium | Sol High se for difícil; Opus Medium em revisão |
| Funcionalidade de 5 a 10 arquivos com invariantes | Opus 5.6 Medium / GPT‑6.2 Sol High | Opus 5.6 High se a arquitetura ou a causa raiz dominar |
| Bug sutil de Scala, implicits, givens, efeitos | Opus 5.6 High | Sol High para uma hipótese independente; Opus Extra e depois Fable High se faltar capacidade |
| Migração multimódulo delimitada | GPT‑6.2 Sol High | Opus High em revisão; Astra Light se Sol atingir seu limite |
| Refatoração em toda a base de código | Opus 5.6 High | Extra se houver ganho medido; Fable High se Opus Extra atingir seu limite |
| Revisão de uma PR Codex                                        | Opus 5.6 Medium               | High se risco crítico                                                       |
| Revisão de uma PR Claude                                       | GPT‑6.2 Sol Medium            | High e depois Astra Light se houver risco de fronteira                                      |
| Acompanhamento autónomo de um PR Codex                               | GPT‑6.2 Sol Medium            | High se diagnóstico difícil; Sol 6.1 Medium se 6.2 não estiver disponível             |
| Segurança / Auth / contrato crítico                           | GPT‑6.3 Astra Light + humano    | Astra Medium/High + review Opus High                                          |
| Ejes read-heavy independentes                                 | GPT‑6.2 Sol Ultra             | Astra Ultra só se a capacidade adicional for realmente necessária. |
| Mudança `build.sbt`, dependências, DB, contrato JSON público | Não há auto-escrita.           | Plano + validação humana                                                     |

<!-- section: s-33 -->
### Política de escalada

O roteamento automático deve funcionar como uma cascata controlada:

```text
Microciclo verificável: Qwen / Haiku / GPT‑6 Luna High / Sonnet 5.6 Medium
→ responsabilidade agêntica: GPT‑6.2 Sol Medium / Opus 5.6 Medium
→ dificuldade: Sol High / Opus High
→ limite de capacidade: Astra Light / Opus Extra e depois Fable High
→ esforço maior somente se a capacidade for suficiente, mas o raciocínio ficar aquém
→ Ultra somente se houver trabalho paralelizável
→ pessoa responsável
```

**Não troque simplesmente de modelo no meio de uma conversa que saiu dos trilhos.** Se a falha vem de uma trajetória
contaminada (hipótese falsa repetida, alucinações que se acumulam, correções que criam outros erros), o próprio
contexto faz parte do problema. Antes de passar de Sonnet 5.6 → Opus 5.6, Sol 6.2 → Astra ou Opus 5.6 → Fable 5.2:

```text
1. Encerre o modo de escrita.
2. Crie HANDOFF.md com objetivo, estado do diff, fatos verificados, tentativas malsucedidas, erro atual e incógnitas.
3. Abra uma nova sessão só com especificação + AGENTS.md + HANDOFF.md + arquivos e diff relevantes.
4. Escale o modelo nessa nova sessão se a dificuldade continuar justificando a escalada.
```

A escalada de **capacidade** é útil sobre um problema propriamente dito; não deve transportar a dívida conversacional de uma sessão já sesgada.

Escala automática se:

```text
- há um sinal determinístico crítico (touches_* sensível, diff acima do limite)
- autoconfiança do LLM < 0.75, ou confiança de Jev abaixo do limiar calibrado para esta decisão
- o mesmo erro de compilação ocorre 2 vezes
- o teste direcionado continua falhando após 2 correções
- diff fora do escopo
- mais arquivos alterados do que o previsto
- mais de 300 linhas inesperadas no diff
- alterações em build.sbt, plugins.sbt, migração de banco ou contrato JSON público
- API pública alterada
- o roteador detecta segurança, concorrência, desempenho ou dinheiro
- o modelo declara explicitamente alta incerteza
- o custo estimado de um erro supera o custo do modelo superior.
```

Interromps (sem escalar automaticamente) se:

```text
- max_cost_usd atingido (orçamento local)
- max_duration_minutes atingido (limite de tempo decorrido):
  uma sessão agêntica em ciclo é um modo de falha distinto de uma sessão que termina com erro,
  e escalar para um modelo mais caro não resolve o ciclo.
```

Desacelerar automaticamente se:

```text
- tarefa puramente textual
- sem necessidade de escrita
- sem risco de negócio
- menos de 20 linhas esperadas
- um único arquivo
- objetivo determinístico
- teste existente bem direcionado
- contexto estável e já conhecido no projeto.
```

<!-- section: s-34 -->
### Regras de não automação

Nunca deixe que um roteador decida por si só sobre uma escrita em:

```text
- build.sbt
- plugins.sbt
- resolvers
- versões de dependências
- migrações de banco
- contratos JSON públicos
- segurança
- autenticação
- autorização
- concorrência
- movimentação financeira
- exclusão de dados
- scripts de implantação ou infraestrutura.
```

Nesses casos, o roteador só pode propor:

```text
- modelo recomendado
- plano
- arquivos prováveis
- testes a executar
- riscos
- regra de parada.
```

<!-- section: s-35 -->
### Subagentes Claude Code Recomendações

**Calibração Codex.** Para um parente GPT‑6.2 Sol or GPT‑6.3 Astra, vê com o mesmo modelo e o mesmo esforço para os subagentes (recomendação oficial OpenAIA continuação, reduz o tier das tarefas verdadeiramente mecânicas, de saída controlável: Luna/Haiku para grep, extração, logs e resumos; Sol/Opus para invariantes, arquitetura e root causa. O mesmo princípio de medida vale lado Claude. Um revisor da outra família continua sendo uma sessão independente, não um worker menos caro do autor.

Claude Code é o melhor lugar para aplicar este roteamento diariamente, já que os subagentes podem ter seu próprio contexto, ferramentas e permissões.

```text
researcher
- Modelo: Haiku / Qwen se for externo
- Modo: read-only
- Função: encontrar arquivos, usos, testes e documentação

scala-implementer
- Modelo: Sonnet 5.6 `medium`
- Modo: escrita limitada ao repositório
- Função: implementar tarefas delimitadas com um plano claro

hard-debugger
- Modelo: Opus 5.6 `high`
- Modo: escrita limitada, plano obrigatório
- Função: bugs sutis de Scala, implicits, efeitos e causas distantes

migration-planner
- Modelo: Opus 5.6 `high`. Se Opus atingir seu limite, `xhigh` e depois Fable 5.2 `high`
- Modo: planejamento primeiro, worktree dedicado
- Função: migrações entre módulos, refatorações longas e estratégia de divisão
- Nota: avaliar Dynamic Workflows (Opus 5.6 + muitos subagentes em paralelo)
  como alternativa a um único agente Fable para migrações que envolvam toda a base

reviewer
- Modelo: Codex / GPT‑6.2 Sol `medium`. Astra `light` para tarefas críticas
- Modo: no-write
- Função: revisão independente, com achados classificados como bloqueantes, importantes ou opcionais

pr-summarizer
- Modelo: Qwen / GPT‑6 Luna
- Modo: no-write
- Função: resumo da PR, notas de lançamento e checklist final
```

<!-- section: s-36 -->
#### Isolamento de contexto: o papel principal dos suboficials nas tarefas prolongadas

O ganho dos subagentes não é apenas o paralelismo. Cada subagente trabalha numa **ventana de contexto fresco e isolado** ; o pai não precisa, portanto, acumular as buscas, logs, arquivos desviados e sem saída de cada subtareia. Este isolamento protege o contexto principal contra *context rot*.

A repartição recomendada é:

```text
AGENTE PRINCIPAL
- objetivo
- restrições e itens fora do escopo
- plano aprovado
- decisões tomadas
- diff atual
- evidências essenciais
- riscos em aberto

SUBAGENTES
- exploração de muitos arquivos
- busca com Sourcebot / rg
- caminhos de chamadas, hierarquias, usos e cadeias de givens via ScalaSemantic
- grafo estrutural entre linguagens via Codebase-Memory quando Java/Kotlin/Scala coexistem
- investigação em tempo real de tipos, givens e diagnósticos via Metals
- documentação externa
- grandes volumes de logs e suítes de testes
- mapeamento de módulo legado
```

Regra de decisão:

```text
Os detalhes dessa subtarefa ainda serão úteis ao agente principal depois que ela terminar?

NÃO → isole a subtarefa em um subagente
SIM → mantenha os detalhes no contexto do agente principal
```

A mensagem de delegação deve ser uma **contrato**, pois o subagente não deve depender de toda a conversa histórica do pai:

```text
Missão:
[escopo preciso]

Modo:
somente leitura / escrita limitada

Procure:
[perguntas específicas]

Evite:
[fora do escopo]

Retorne somente:
1. conclusão
2. evidências em arquivo:linha
3. testes ou comandos relevantes
4. incertezas restantes.

Resposta desejada: < 1–2K tokens.
```

A volta é uma interface, não uma transcrição. Se um subagente cama 80K Tokens e devolve 1,5K, o isolamento é útil; se lê 10K e devolve 8K, moveu sobretudo o ruído. Uma métrica simples a seguir nas tarefas longas é:

```text
isolation_ratio
= tokens consumidos pelo subagente
/ tokens retornados ao agente principal
```

Assim, o bom pattern é **Map → reduz** : vários workers especializados gastam o contexto local, depois o pai sintetiza alguns resultados curtos. Evita o anti-pattern reverse *context rot* no contexto raiz.

Para **tu workflow só Scala**, trata também o fan-out como um orçamento de Tokens/competidores:

```text
padrão                              → 1 agente ativo
2 investigações independentes      → 2 subagentes somente leitura
2 histórias de usuário independentes → até 2 implementadores no início (WIP inclui PRs em revisão)
3+ sessões paralelas               → apenas com medição de ganho e de capacidade de revisão
agente com escrita                 → sempre 1 por branch / PR / worktree
```

Pelo menos `parallel_sessions_peak`, `subagent_count` e `subagent_tokens`, um subagente protege o contexto do pai, mas carrega seu próprio contexto: portanto, nunca é agrate! , e se não trazer isolamento útil nem trabalho realmente paralelo, não o lança.

Para a coordenação, prefere uma **topologia em estrela** : o pai delega contratos independentes e sintetiza retornos. Evita as equipes onde os agentes falam livremente, compartilham um mailbox ou se distribuem eles mesmos um estado mutável. Neste guia, o coordenador **Delegador simples**, não um sistema social de agentes.

> **Orquestração Claude Code** : **Agente View** será responsável por supervisionar várias sessões e tarefas;
> **Agent Teams** permite a colaboração entre instâncias mas continua sendo experimental; **Ultrareview[** é uma revisão da nuvem.
> Multi-agente em pesquisa prévia. **Remote Control** permite monitorar uma sessão local a partir de outro dispositivo.
> Ao mesmo tempo que se mantém a execução e os MCP na máquina local. Estas superfícies completam os subagentes;
> Modificar
> não a regra ... um único writer por worktree ...

> **Mod `You should know` (2.1.287+)** : `cc-plugin-you-should-know` lança um side agente durante as tarefas longas.
> e mostra acima do prompt os elementos que você ou Claude poderia perder. É **desactivado por defeito** e
> seltragentiva via `/plugin enable cc-plugin-you-should-know@builtin`. Trátalo como um sinal de vigilância oportunista,
> nunca como um revisor independente, um oráculo ou um gate: suas observações ainda devem estar relacionadas a um teste,
> um teste ou um diff verificável.

> **Claude Code 2.1.27x: isolamento mais fino.** Desde 2.1.277, um subagente personalizado ou fornecido por um plugin pode
> declarar `omitClaudeMd` para não carregar `CLAUDE.md` usuário, projeto e local; as políticas administradas
> Reserve este modo aos trabalhadores de exploração muito especializados cujo contrato de delegação contenha
> Já todo o contexto necessário. A mesma versão permite atar `allowed_domains` a um comando.
> Bash/PowerShell/Monitor: a abertura de rede é válida para este comando, não para toda a sessão. ** confirma**
> n
> • normas mínimas por subagentes • e • autorizações mínimas por subtareia • • sem justificar a supressão do
> contexto projeto para um implementar que o precisa.
>
> Desde 2.1.278, o modo Auto usa por defeito um ** Classificar o lado servidor** nas superfícies compatíveis e
> Anthropic
> indica que este classificador não adiciona custos de classificação; `/status` indica se `Auto mode server` está activo.
> Isto reduz um overhead de roteamento, não os requisitos de autorização ou revisão. Por último, plugins e skills
> São convertidos em artefatos de teste: `claude plugin eval` (2.1.269) realiza uma série de avaliações da pontuação.
> e reproduzíveis com saída JSON/HTML, enquanto `/skill-doctor` ajuda a detectar os esquis carregados mas desnecessários.
> Portanto, uma mudança persistente de plugin ou skill deve passar por eval + review antes da promoção.
>
> As seguintes versões acrescentam duas ferramentas complementares para evitar a deriva do arness. Desde **2.1.283**,
> `/doctor prompt-audit` (também conhecido por `/checkup prompt-audit`) audita `CLAUDE.md`, skills, agentes e comandos para detectar
> n
> instruções que se tornaram obsoletas ou contraditórias após uma mudança de geração de modelos.
> Não- interactivo, **`--bare`** agora é documentado como a forma de lançar um arness mínimo: não
> auto-discovery dos hooks/plugins/MCP/memoria/instrução, e desde 2.1.286 apenas os servidores MCP explícita
> Não foram ligados, sem lembretes do sistema ou tarefas de fundo. Use `--bare` para **evals e scripts
> Leições**, não como modo diário predefinido.

<!-- section: s-37 -->
### OpenRouter para o roteamento API casual

Na **este workflow só precisa**, o roteamento principal não precisa de um gateway APIOs cinco caminhos diários já têm sua própria superfície e orçamento:

```text
Claude Code        → assinatura Claude Max
Codex              → assinatura ChatGPT
Qwen local         → MLX / llama.cpp / endpoint local
GitHub Copilot     → assinatura GitHub Copilot
JetBrains AI       → assinatura JetBrains AI
```

A necessidade API que resta é **excepcional** : quando Claude Code e depois Codex permanecem bloqueados e quer uma opinião de outra família de modelos, por exemplo **GLM, Kimi, Gemini, Grok ou um novo modelo para avaliar**. Nesse caso, **OpenRouter é o melhor defeito**: uma única chave, nenhum servidor que manter, acesso rápido a muitos modelos e fornecedores, faturamento centralizada e disponibilidade de fallback.

```text
Bloqueio persistente
→ extrair o mínimo de contexto útil
→ OpenRouter
   ├── GLM
   ├── Kimi
   ├── Gemini
   ├── Grok
   └── novo modelo a testar
→ comparar a análise com Claude / Codex
→ decisão humana
```

** Não conduza automaticamente o trabalho diário para OpenRouter.** A escolha do modelo de resgate deve continuar sendo explícita: o objetivo é precisamente obter outra perspectiva, não deixar que um roteador escolha silenciosamente uma família diferente.

<!-- section: s-38 -->
#### Fallbacks: provider sim, modelo não predefinido

OpenRouter pode mudar automaticamente entre providers. Para este guia, distingue dois níveis:

```text
Mesmo modelo, provedor A indisponível
→ mesmo modelo, provedor B
→ SIM: resiliência sem mudar a natureza do revisor

GLM indisponível
→ Gemini
→ Kimi
→ Grok
→ NÃO por padrão: a troca de modelo precisa ser visível e intencional
```

Assim, para uma investigação técnica, sempre se registra ** o modelo realmente utilizado**. Uma falha intermodelo pode esconder a razão pela qual uma conclusão difere de Claude ou Codex.

<!-- section: s-39 -->
#### Qwen local: permanece direto

Não acrescenta OpenRouter apenas para uniformar Qwen. `llama.cpp`, MLX ou arness local já podem expor um endpoint OpenAI-compatible. Enquanto houver apenas um ou dois modelos locais, a camada adicional não fornece valor suficiente:

```text
Qwen local
→ llama-server / MLX
→ Qwen Code / OpenCode / script local
```

<!-- section: s-40 -->
#### Confidencialidade com um agregador

Os fornecedores acessíveis através de OpenRouter podem ter diferentes políticas de retenção. Para código profissional sensível:

```text
- nunca envie o repositório inteiro por padrão
- prefira uma reprodução mínima, alguns tipos ou métodos, o stack trace e o teste direcionado
- anonimize o contexto de negócio se possível
- escolha explicitamente provedores compatíveis com os requisitos de retenção do projeto
- mantenha o código mais sensível em ambiente local ou com os provedores diretos já aprovados.
```

<!-- section: s-41 -->
### Metricos para logger

O roteador deve ser ajustado a dados reais, não a intuição. Para cada tarefa de agente, o clog:

```plaintext
task_type
risk
difficulty
decision_layer
decision_confidence
decision_threshold
decision_overridden
model_used
effort_level
fallbacks
parallel_sessions_peak
subagent_count
subagent_tokens
input_tokens
output_tokens
cost_usd
duration
files_changed
diff_lines
tests_run
tests_passed
review_findings
human_rework
merged_or_reverted
time_to_deploy
human_active_minutes
review_queue_minutes
review_true_positives
review_false_positives
review_missed_defects
quota_consumed_by_role
production_regressions
rollback_or_hotfix
```

Após duas semanas, ajusta os limiares:

```text
- se Qwen falhar com frequência em um tipo de tarefa, encaminhe diretamente ao Sonnet
- se Sonnet resolver um tipo de tarefa sem achados na revisão, dispense Opus
- se Opus reduzir muito os ciclos de correção, mantenha-o nessa classe de tarefa
- se Opus `xhigh/max` for suficiente para o que você enviava a Fable, volte ao Opus
- se Fable não reduzir o retrabalho humano, reserve-o para sessões realmente longas
- se `max` encontrar apenas observações opcionais, reduza para `high` ou `medium`.
```

<!-- section: s-42 -->
### Prompt roteador minimum (fallback generativo)

Sim. Jev está disponível e as saídas estão fechadas, prefiro `Choice` / `Score` / `Noul` Atômicos e depois combina os resultados em código. O prompt seguinte continua a ser útil quando é necessário um raciocínio aberto ou como baseline de comparação.

```text
Você é um roteador de tarefas de desenvolvimento de software para um projeto Scala/Java/Play/Spark.

Analise a solicitação abaixo e retorne somente JSON válido.

Objetivo: escolher o menor modelo capaz de produzir um resultado pronto para o merge com um risco aceitável.

Leve em conta:
- tipo de tarefa
- dificuldade
- risco de negócio
- tamanho provável do diff
- número provável de arquivos
- necessidade de escrita
- necessidade de documentação externa
- riscos específicos de Scala: implicits, givens, efeitos e serialização JSON
- arquivos e áreas críticas: build.sbt, migrações de banco, autenticação, segurança, concorrência e dinheiro
- modelo, esforço e, se necessário, modo `pro` ou multiagente (`ultra` no produto)
- limites de custo e duração
- regra de escalada
- condições de parada.

Os sinais determinísticos (arquivos críticos, tamanho do diff) têm prioridade sobre sua autoconfiança.

Solicitação:
[COLE A SOLICITAÇÃO]

Contexto disponível:
[COLE OS ARQUIVOS, O STACK TRACE, O DIFF STAT OU O RESUMO]
```

<!-- section: s-43 -->
### Princípio orientador do roteamento

```text
O roteador escolhe pelo custo e pela capacidade necessários à tarefa.
Ele escolhe o modelo mais barato capaz de produzir um diff pronto para o merge,
com regra explícita de escalada assim que o risco ou a incerteza aumentarem.
```

<!-- section: s-44 -->
## Impacto no orçamento mensal

*(orden relativo indicativo a partir das tarifas API padrão; a assinatura e a quota não se tornam mecanicamente em dólares API)*

| Modelo              |           Preço API input/output / M | Recomendação do volume                                                                          |
|---------------------|------------------------------------:|---------------------------------------------------------------------------------------------------|
| Qwen local          |                                   0 | Pré-análise e tarefas seguras em volume                                                             |
| **Jev 1.14**        | **$0.042/M input ; output grátis** | Decision layer: classificação, routing, escoring e seleção de skills de alta frequência        |
| **GPT‑6 Luna**      |                   **$0.10 / $0.50** | Micro- dev Codex, workers, classificação, testes simples                                                   |
| **Haiku 5.5**       |                   **$0.10 / $0.50** | Subagentes, classificação ; nível ×5 se input > 100K; esforço `medium` Configurável                        |
| **GPT‑6.2 Sol**     |                        **$2 / $10** | Falta Codex agente; excelente ponto de desempenho antes de Astra                                 |
| **Sonnet 5.6** | **$2 / $10** | Padrão do Claude para microdesenvolvimento; `medium` para codificação agêntica bem especificada |
| **Opus 5.6** | **$4 / $20** | Padrão agêntico do Claude em `medium`; `high` para tarefas difíceis |
| **GPT‑6.3 Astra**   |                        **$8 / $40** | Escalada de capacidade ; começar em Light                                                          |
| **Fable 5.2** | **$8 / $40** | Frontier do Claude; após uma falha medida do Opus 5.6 Extra, começar em High |
| Extra / Max / Ultra |                            variável | Usar apenas depois da medição: mais esforço não é sinônimo de melhor custo por tarefa terminada |

> **O preço por token não é o TCO.** Sonnet 5.6 custa metade de Opus 5.6 por token. No entanto, no
> índice citado na seção da Anthropic, Opus 5.6 `medium` supera Sonnet 5.6 `xhigh` com custo por
> tarefa parecido: um modelo mais barato que busca, relê e retrocede mais pode acabar custando o
> mesmo. O benchmark local deve medir, portanto, **custo por alteração aceita**, novas tentativas e
> minutos humanos. Na assinatura, compare o consumo mostrado por `/usage`, não estes preços de API.

<!-- section: s-45 -->
## Regra anti-créditos queimados

Só execute Fable 5.2, GPT‑6.3 Astra, Opus 5.6 `Extra/Max` ou um modo `Ultra` caro se puder fornecer:

```text
- objetivo específico
- restrições
- arquivos ou módulos prováveis
- critérios de aceitação
- testes a executar
- itens fora do escopo
- limite explícito do diff
- limites de custo e duração
- regra de parada.
```

Um modelo muito forte em um rápido borrão não produz um bom resultado: produz uma deriva mais cara.

> **Limites executáveis em vez de apenas disciplina.** Várias configurações do Claude Code transformam esta
> regra em salvaguarda: `maxEffortLevel` limita o esforço em todos os provedores; uma regra deny sobre um
> parâmetro de ferramenta (por exemplo `Agent(model:opus)`) impede iniciar um subagente com um modelo caro;
> `CLAUDE_CODE_SUBAGENT_MODEL` define o modelo dos subagentes; `fallbackModel` lista até três modelos de
> reserva testados em ordem (registre-os, veja acima); `/usage` detalha o consumo por skill, subagente,
> plugin e servidor MCP; e os hooks veem o esforço atual por `$CLAUDE_EFFORT`. Na API, os **task budgets**
> (beta `task-budgets-2026-03-13`, `output_config.task_budget`) dão ao modelo um orçamento de tokens para
> todo o ciclo agêntico: é um orçamento **indicativo**, não um teto, e deve ser acompanhado de um
> `max_tokens` e de um teto no cliente; seu valor faz parte do prompt gerado, portanto alterá-lo quebra o
> cache. Verifique na documentação a lista de modelos compatíveis antes de usá-lo com Fable 5.2 ou Opus 5.6.

<!-- section: s-46 -->
#### Checklist pré-flight antes de qualquer tarefa > $2 de custo estimado

Antes de iniciar Fable 5.2, GPT‑6.3 Astra, Opus 5.6 com esforço alto ou uma sessão multiagente, valide esta checklist.
Cada caixa não marcada é um motivo para NÃO iniciar e para reduzir o modelo ou o escopo.

□ Objectivo formulado em 1 frase com verbo de acção □ Não objectivos explícitos (pelo menos 2) □ Ficheiros e módulos relevantes identificados (vias exatas) □ Critérios de aceitação de teste definidos □ Ordem de teste dirigida lista para executar □ Diff máximo aceitável fixado (por exemplo: < 300 linhas) □ Limite máximo de custo fixado (por exemplo: $5) e limite de duração (por exemplo: 30 min) □ Regra de paragem formulada [deter se [condição]] □ O plano foi validado pelo humano ANTES do modo write □ Worktree dedicado criado se a tarefa tocar > 5 Ficheiros □ Contexto mínimo preparado (não existe "toda a repos")

Estimativa dos custos rápidos (ordem de magnitude):

| Tarea               | Modelo      | Tokens estimados      | Custo estimado |
|---------------------|-------------|---------------------|-------------|
| Feature 3 Ficheiros  | Sonnet 5.6  | ~20K in / ~5K out   | ~$0.09      |
| Bug de múltiplos módulos   | Opus 5.6    | ~50K in / ~10K out  | ~$0.40      |
| Migração-quadro de trabalho | Fable 5.2   | ~200K in / ~50K out | ~$3.60      |
| Auditoria Astra max     | GPT‑6.3 Astra | ~100K in / ~20K out | ~$1.60      |

Se o custo estimado exceder 3x o custo do modelo inferior para a mesma tarefa, a diferença de qualidade deve ser justificada pelo risco. "Mais inteligente" não é uma justificação.
---

