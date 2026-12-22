<!-- section: chapter -->
# 3. Selezione e assegnazione dei modelli

<!-- section: s-1 -->
## Semplici regole

```text
Qwen / Haiku preparano e filtrano.
Micro-sviluppo sotto stretto controllo umano → GPT‑6 Luna High o Sonnet 5.6 Medium.
Programmazione agentica end-to-end → GPT‑6.2 Sol Medium o Opus 5.6 Medium.
Debugging / architettura complessi → Opus 5.6 High o GPT‑6.2 Sol High.
Limite di capacità dimostrato → GPT‑6.3 Astra Light per Codex; Opus 5.6 Extra per Claude, poi Fable 5.2 High se le eval falliscono ancora.
Un solo agente che scrive per worktree.
L'altra famiglia di modelli rivede il lavoro o mette alla prova le scelte, senza duplicare automaticamente l'intero percorso.
Ultra / multi-agente solo quando i sottoproblemi sono davvero indipendenti.
IntelliJ convalida.
Tu decidi.
```

Il routing deve ridurre al minimo il costo ** del compito completato**, non il costo della prima chiamata:

```text
carico totale atteso
= esplorazione + implementazione + verifica
+ probabilità di rilavorazione × costo della rilavorazione
+ costo di coordinamento
```

Un modello più costoso può quindi essere il miglior acquisto se evita una cattiva esplorazione, diversi diffs inutili e loop di frequenza CI. Al contrario, un micro-loop controllato da un senior rende Luna, Sonnet o Haiku dominante non appena l'errore viene rilevato in pochi minuti.

*Non delegare mai l'aggiornamento delle versioni in materia `build.sbt` senza richiedere all'agente di prima intervista un motivo MCP, Context7, Maven Central o documentazione ufficiale. I nomi e le versioni della biblioteca sono esattamente il tipo di informazioni che modella allucinate quando si lavora fuori contesto.*

<!-- section: s-2 -->
## Routing matrice automatica

| Attività | Modalità | Agente principale consigliato | Secondo passaggio utile | Perché |
|----------------------------------------------------------|--------------|----------------------------------------------|------------------------------------------------|------------------------------------------------------------------------------------|
| Riassumere un modulo, grep, utilizzi, log semplici | Micro-dev | **Haiku 5.5** o Qwen locale | Nessuno, salvo ambiguità | Lettura ad alta frequenza, basso rischio |
| Modifica meccanica precisa, boilerplate, rinomina | Micro-dev | **GPT‑6 Luna High** | Sonnet 5.6 Medium se i tipi sono sottili | Ottimo costo quando l'umano mantiene la direzione |
| Scrivere un test semplice da un comportamento noto | Micro-dev | **GPT‑6 Luna High** | Sonnet 5.6 Medium se la regola di business è ricca | Risultato facile da verificare |
| Test di integrazione su un contratto noto (HTTP, DB, serializzazione) | Micro-dev | **Sonnet 5.6 Medium** | Opus 5.6 Medium se l'harness di test va scoperto | Fixture ed effetti richiedono più giudizio di un test unitario |
| Stack trace o errore preciso | Micro-dev | **Sonnet 5.6 Medium** | Luna High per applicare una patch circoscritta | Sonnet offre più comprensione senza pagare Opus |
| Piccolo bug riprodotto, ambito noto | Micro-dev | **Sonnet 5.6 Medium** | Luna High per test o modifiche meccaniche | Cicli brevi, feedback immediato |
| Patch locale, tipi o invarianti non banali | Micro-dev | **GPT‑6.1 Terra Medium** | GPT‑6.2 Sol Medium se serve esplorare | Livello intermedio da misurare su patch circoscritte |
| Piccolo refactoring locale | Micro-dev | **Sonnet 5.6 Medium** | Luna High per la verifica meccanica | Il senior mantiene l'architettura |
| Revisione mirata di un diff piccolo | Verifica | **GPT‑6.2 Sol Light** o **Sonnet 5.6 Medium** | Umano per il triage dei rilievi | Usare la famiglia opposta a quella dell'autore, senza pagare una revisione agentica completa |
| Issue standard completa, spec chiara | Agentic | **GPT‑6.2 Sol Medium** | **Opus 5.6 Medium** in revisione | Migliore scelta predefinita di Codex per esplorazione → patch → test → PR |
| Funzionalità normale su più file | Agentic | **GPT‑6.2 Sol Medium** | Opus 5.6 Medium in revisione | Responsabilità end-to-end a costo contenuto |
| Funzionalità complessa, più livelli | Agentic | **Opus 5.6 Medium** o **GPT‑6.2 Sol High** | L'altra famiglia in revisione | Opus guida l'indice citato più sotto; Sol costa circa la metà per attività |
| Architettura o scelta di migrazione | Agentic | **Opus 5.6 High** | Sol Medium per mettere alla prova il piano | Il giudizio conta più della produzione di codice |
| Causa radice sconosciuta / bug Scala sottile | Agentic | **Opus 5.6 High** | Sol Medium/High per un'ipotesi indipendente | Capire il problema costa più della patch |
| Concorrenza, async, test instabile difficile | Agentic | **Opus 5.6 High** | Sol High se la prima pista fallisce | Riduce il rischio di ancorarsi a una causa falsa |
| Migrazione / compatibilità pubblica | Agentic | **GPT‑6.2 Sol High** | Opus 5.6 High in revisione concettuale | Esecuzione disciplinata + secondo giudizio indipendente |
| Grande refactoring trasversale | Agentic | **Opus 5.6 High** | Sol Medium/High in revisione | Opus per la coerenza globale; Sol per scoprire i punti ciechi |
| Revisione normale di una PR scritta da Codex | Verifica | **Opus 5.6 Medium** | Nessuno, salvo rilievo critico | Contesto fresco e altra famiglia; triage dei rilievi prima di correggere |
| Revisione normale di una PR scritta da Claude | Verifica | **GPT‑6.2 Sol Medium** | Nessuno, salvo rilievo critico | Simmetria autore/revisore |
| Revisione di architettura, invarianti, casi limite | Verifica | **Opus 5.6 High** | Astra Light se la posta in gioco è particolarmente alta | Cercare errori concettuali invece di limitarsi a rileggere il diff |
| Sicurezza, auth, contratto critico | Critico | **GPT‑6.3 Astra Light** | Opus 5.6 High come revisore | Acquistare la capacità superiore senza partire subito dallo sforzo estremo |
| Problema molto ambiguo, giudizio end-to-end | Frontier | **Opus 5.6 High** | Astra Light per criticare il piano | La capacità di giudizio conta più della lunghezza del diff |
| Decisione molto difficile nel mezzo di un'attività normale | Advisor | **Opus 5.6 High** | Fable 5.2 High se Opus è già l'esecutore | Acquistare giudizio al bisogno senza trasferire l'intera attività |
| Sol High fallisce per un limite di capacità | Passaggio superiore | **GPT‑6.3 Astra Light** | Medium/High solo se necessario | Cambiare livello può costare meno di un Sol Extra High prolungato |
| Opus High fallisce per un limite di capacità | Passaggio superiore | **Opus 5.6 Extra (`xhigh`)**, poi **Fable 5.2 High** | Sol/Astra come contraddittorio | Anthropic riserva Fable alle eval ancora insufficienti ad alto sforzo |
| Errore CI semplice dopo un'implementazione corretta | Ripresa | **GPT‑6 Luna High** o **Sonnet 5.6 Medium** | Salire di livello solo se il problema è concettuale | Non pagare Sol/Opus per una correzione locale e verificabile |
| Seguito autonomo dopo la PR (CI, revisione, possibilità di merge) | Ripresa | **GPT‑6.2 Sol Medium** | High se la causa radice è difficile; Sol 6.1 come fallback | Goal mode, Heartbeats o Cloud; ciclo sequenziale circoscritto, non Ultra |
| Secondo errore che rivela una cattiva progettazione | Ripresa | **GPT‑6.2 Sol High** o **Opus 5.6 High** | Usare l'altra famiglia per rompere l'ancoraggio | Il problema non è più meccanico: va riformulata l'ipotesi |
| Errori ripetuti nonostante Sol High / Opus Extra | Passaggio superiore | **GPT‑6.3 Astra Light** o **Fable 5.2 High** | L'altro modello frontier come contraddittorio | La capacità diventa il fattore limitante; ripartire con un contesto pulito |
| Sessione autonoma > 30 min, dipendenze sequenziali | Long-horizon | **Opus 5.6 High** | Extra (`xhigh`) se il vantaggio è misurato; Sol High alla fine | Extra costa circa il 50 % in più di High per un punto di indice |
| Lavoro estremamente difficile per diverse ore | Frontier | **Opus 5.6 High** | Extra (`xhigh`) solo se High non basta e si è misurato un miglioramento. Se anche Extra non basta, passare a Fable 5.2 High. Astra Light/Medium per la revisione. | Riservare il costo di Fable ai percorsi in cui evita grandi rifacimenti |
| Esplorazione scomponibile dell'intera base di codice | Multi-agent | **GPT‑6.2 Sol Ultra** | Opus Medium per sintesi/revisione | Ultra conviene soprattutto per assi read-heavy indipendenti |
| Test, esplorazione e triage altamente parallelizzabili | Multi-agent | **GPT‑6.2 Sol Ultra** | Claude solo sulle anomalie importanti | Il parallelismo conviene quando le sotto-attività sono indipendenti e verificabili |
| Diversi scrittori sugli stessi file precedenti                 | —            | **Per evitare**]                                 | Sequenziamento                                 | I costi di coordinamento superano generalmente il guadagno derivato                               |

> **Nota su Qwen4-35B-A3B in locale**: il modello ufficiale è un MoE da **35B parametri escluso
> l'engram, 3B attivati** (57B memorizzati con l'engram e la testa MTP), con 40 strati ibridi (Gated
> DeltaNet + attenzione sparsa), un contesto nativo da **1M di token**, la visione in ingresso e un **thinking
> configurabile** (`xhigh`, `high` per impostazione predefinita, `low`, off). Il numero ridotto di
> parametri attivi diminuisce il costo computazionale. Occorre comunque caricare i **35B di pesi** e
> accedere alla **tabella di embedding di n-grammi da 20B** (l'«engram»), in memoria o sull'SSD. «3B
> attivi» comporta quindi un consumo di memoria diverso da quello di un modello denso da 3B.
>
> I GGUF **Unsloth Dynamic v3.1** sono suddivisi in due file: i pesi (con la testa **MTP**
> opzionale da 2B, che consente una decodifica speculativa con qualsiasi quantizzazione) e
> l'engram. Le dimensioni utili qui sono: **UD-IQ4_XS 32 GB**, **UD-Q4_K_XL 36,2 GB**, **UD-Q5_K_M
> 42,4 GB**, **UD-Q6_K 50,9 GB** e **UD-Q8_K_XL 62,3 GB** da scaricare. L'engram occupa **11,5
> GB** in UD-IQ4_XS e UD-Q4_K_XL, **15,4 GB** in UD-Q5_K_M e **21,8 GB** in UD-Q6_K e
> UD-Q8_K_XL. Con `--load-mode mmap --lazy-mode on -ot per_layer_token_embd=CPU`, llama.cpp
> legge l'engram dall'SSD su richiesta. Per UD-Q4_K_XL, Unsloth indica **circa 24,7 GB di
> pesi** con l'engram sull'SSD. Per stimare la RAM necessaria, aggiungi la cache KV, i buffer
> del backend e la memoria usata dal server, da macOS, IntelliJ, sbt e dalle JVM del progetto.
>
> ```text
> UD-Q4_K_XL → predefinito «margine massimo»: IDE, sbt e diverse JVM restano confortevoli, engram su SSD possibile.
> UD-Q5_K_M  → predefinito consigliato: miglior compromesso qualità / memoria su questa macchina, engram in RAM.
> UD-Q6_K    → opzione di alta qualità: ampiamente praticabile su 128 GB se le altre applicazioni restano ragionevoli.
> UD-Q8_K_XL → opzione di valutazione: caricabile con margine, ma beneficio da dimostrare rispetto a Q5/Q6.
> ```
>
> Il contesto dichiarato dal modello (1M di token) è una capacità massima, non una configurazione
> economica per impostazione predefinita: riempire la finestra pesa molto in cache KV. Per il lavoro
> agentico quotidiano, parti da **32K a 64K**, e aumenta solo se un'attività reale lo giustifica.
>
> **Raccomandazione per il tuo M5 Max 128 GB**: mantieni **UD-Q4_K_XL
> e UD-Q5_K_M** sull'SSD. Usa UD-Q5_K_M come profilo
> quotidiano di preanalisi, riepilogo dei moduli e generazione
> di test semplici, con thinking `low`; passa a UD-Q4_K_XL
> quando IntelliJ, diversi moduli sbt, Spark o JVM pesanti già
> consumano molta memoria. Mantieni UD-Q6_K o UD-Q8_K_XL solo
> se un bake-off Scala mostra un guadagno di qualità
> misurabile. Con 8 TB di SSD, lo storage non è il vincolo; la
> pressione della memoria, la latenza e la qualità per
> attività lo sono.
>
> **Backend per Apple Silicon**: confronta **MLX-LM e llama.cpp** su attività testuali,
> con versioni fissate e le stesse impostazioni di decodifica. La conversione **MLX a 4
> bit di Unsloth** accetta solo testo e non include la testa MTP. Per la visione o la
> decodifica speculativa con MTP, usa i GGUF con `llama.cpp` e carica il proiettore
> visivo se necessario. `llama.cpp` espone un server compatibile con OpenAI e permette di
> tenere l'engram sull'SSD. Anche Unsloth Desktop e `unsloth run` offrono un server API.
>
> **Metal e memoria wired**: non presentare «75 %» come un limite hardware
> assoluto. `llama.cpp` mostra all'avvio `recommendedMaxWorkingSetSize`,
> che è il valore da osservare sulla versione di macOS e sul Mac
> interessato. L'impostazione non documentata `iogpu.wired_limit_mb`
> esiste ed è usata dalla comunità, ma non deve diventare un prerequisito
> standard: prova prima il modello senza modifiche al sistema. Su una
> macchina da 128 GB, UD-Q8_K_XL si carica con margine, ma la cache KV di
> un contesto lungo o di diversi slot può avvicinare il processo a questo
> limite prima che la RAM fisica sia completamente occupata.
>
> **Protocollo di misurazione minimo**: confronta UD-Q4_K_XL, UD-Q5_K_M ed
> eventualmente UD-Q6_K sulle stesse dieci attività Scala, con lo stesso
> contesto, lo stesso livello di thinking e lo stesso harness. Misura
> separatamente il prompt processing, il throughput di generazione, il
> tempo fino al primo token, la memoria massima, la pressione di memoria di
> macOS e il tasso di attività accettate. Non dedurre la velocità dal solo
> numero di parametri attivi: l'architettura ibrida e l'implementazione dei
> kernel possono produrre differenze importanti tra i backend.
>
> **Qwen3.8-27B.** Il denso **Qwen3.8-27B** diventa il challenger locale quality-first da aggiungere al
> bake-off Scala. Qwen pubblica un contesto che può arrivare fino a 1M a seconda del deployment e punteggi del
> produttore di 73 su Terminal-Bench 2.1 e 61,7 su SWE-bench Pro. Questi numeri non giustificano di sostituire
> Qwen4-35B-A3B per impostazione predefinita: prova entrambi con lo stesso harness, lo stesso contesto, gli
> stessi strumenti e lo stesso budget di tempo. **Qwen4-35B-A3B resta la baseline locale generalista ed
> economica; Qwen3.8-27B è il challenger da privilegiare quando la qualità conta più del throughput.** Le
> tariffe API di Qwen3.8 dipendono dalla regione e non devono essere presentate come un prezzo mondiale.

>
> **Qwen3.8-Omni-Flash.** Dal 17 settembre 2026, Alibaba propone anche questo modello API multimodale: testo, immagine,
> audio e video in ingresso, testo in uscita, function calling, thinking configurabile, ricerca web, cache del contesto,
> **1M token di contesto** e fino a **131 072 token di uscita** via Chat Completions o Responses API. Completa
> il routing per l'analisi di screencast, talk, interfacce o documentazione multimodale; **non sostituisce**
> Qwen4-35B-A3B come baseline locale di codice né Qwen3.8-27B come challenger Scala quality-first. Le sue tariffe variano
> a seconda della regione di deployment: mantieni questo dato fuori dalle regole di routing durature e verifica Model Studio al
> momento della scelta.

<!-- section: s-3 -->
### Lato Anthropic

| Modello:         | API ID urgente              | Tariffa (input/output / M tokens) | Backgroundgrounds          | Sforzo di default | Il ruolo attivo in questa guida                                                           |
|----------------|---------------------|---------------------------------|-------------------|-------------------|------------------------------------------------------------------------------------|
| **Fable 5.2** | `claude-fable-5-2` | $8 / $40 | 1M (output 128K) | `high` | Frontier: ragionamento impegnativo e attività lunghe quando Opus 5.6 Extra non basta |
| **Opus 5.6** | `claude-opus-5-6` | $4 / $20 | 1M (output 128K) | **`medium`** | Scelta agentica predefinita: programmazione autonoma, architettura, debugging e grandi refactoring |
| **Sonnet 5.6** | `claude-sonnet-5-6` | $2 / $10 | 1M (output 128K) | **`medium`** | Micro-sviluppo, correzioni e attività ben specificate; `low` solo con un test mirato |
| **Haiku 5.5**  | `claude-haiku-5-5`  | $0.10 / $0.50 (prompt ≤ 100K)] []]]]   | 1M (uscita 128K) casuale  | `medium`          | Lavoratori, smistamento, estrazione, tronchi, sub-agenti a basso rischio                     |

> **Instradamento attuale:** Anthropic consiglia di iniziare la maggior parte dei carichi con **Opus 5.6** e colloca
> **Sonnet 5.6** sulla programmazione ben specificata e sulle correzioni. Entrambi partono da `medium`, il loro
> sforzo predefinito; regola lo sforzo prima di cambiare modello. I prezzi sono quelli dei modelli 5.5, ma i livelli
> di sforzo sono stati ricalibrati: verifica di nuovo ogni impostazione ereditata da 5.5. `xhigh` (chiamato **Extra**
> in questa guida) e `max` sono riservati ai casi in cui le eval mostrano un vantaggio. **Haiku 4.5 non supporta il
> parametro di sforzo; Haiku 5.5, che lo sostituisce, lo supporta con `medium` come valore predefinito.** I paragrafi
> seguenti su Sonnet 5 / Opus 5 restano riferimenti storici di migrazione; non sostituiscono questa matrice attiva.

Il confronto indipendente più utile qui è il Coding Agent Index v2.1 di Artificial Analysis, che prova Claude in
Claude Code e GPT in Codex. Le righe di Claude riportano i risultati con la configurazione di fallback predefinita
(«Default Fallback»). I costi sono calcolati in base alle tariffe dell'API, indipendentemente dalle quote dell'abbonamento:

| Modello | Sforzo | Indice | Costo API per attività | Durata per attività |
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

Che cosa ne ricava questa guida:

- **Sonnet Medium, poi Opus Medium.** Sonnet 5.6 Medium è l'impostazione 5.6 più economica della tabella ed è adatta
  quando un test mirato verifica il risultato. Oltre questo livello, Opus 5.6 Medium supera Sonnet 5.6 Extra, a un
  costo simile e in meno tempo.
- **Lo sforzo elevato rende poco in media.** Opus High costa circa il 26 % in più di Medium ed Extra circa il 51 % in
  più di High, per un punto di indice ogni volta. Max costa circa 3,5 volte Extra, a parità di punteggio. Sali per una
  difficoltà precisa, non come scelta predefinita.
- **Sol mantiene un vantaggio di costo e velocità.** Resta la scelta predefinita di Codex per una issue standard.
  L'indice colloca però Astra Light sotto Sol High: misura questo passaggio sulle tue attività prima di farvi
  affidamento.
- **La classifica dipende dal benchmark.** Su FrontierCode 2.0, Cognition misura 57,6 % per Opus 5.6 Extra e 50,2 %
  per Fable 5.2 Extra. Il Vals Index colloca invece Fable 5.2 con 70,35 % davanti a Opus 5.6 con 70,03 %. Nessuno
  di questi risultati è specifico di Scala: decide il tuo benchmark privato.

Sul lato Claude Code, alcuni punti pratici da conoscere con Opus 5.6 e Sonnet 5.6:

- **Alias e ID.** Gli alias `opus` e `sonnet` e le selezioni della versione 5.5 salvate nell'account passano alla 5.6
  appena i nuovi modelli sono disponibili. Un ID completo nelle impostazioni resta fisso. Per tornare alla versione
  precedente, usa `/model claude-opus-5-5`.
- **Sforzo.** Il livello salvato per 5.5 non viene ripreso: la sessione riparte da `medium`. La variabile
  `CLAUDE_CODE_EFFORT_LEVEL` ha la precedenza nella scelta del livello richiesto. Lo sforzo effettivo è soggetto a
  `maxEffortLevel` e al limite del ruolo, quando applicabili. Se si applicano entrambi, prevale il limite più basso.
- **Valori predefiniti per piano.** Opus 5.6 è il modello predefinito su Pro, Max, Ultra, Team e API. Su Enterprise,
  Opus 5.5 resta il predefinito anche quando un amministratore abilita la versione 5.6. L'abilitazione permette di
  selezionare i nuovi modelli e fa passare alla nuova versione anche gli alias e le selezioni salvate. Foundry usa
  Sonnet 5.6 come modello predefinito. Lo stesso vale se usi `claude setup-token` su una macchina senza un accesso
  già registrato, per esempio in CI. Imposta il modello esplicitamente.
- **Conservazione e fast mode.** Per impostazione predefinita, Opus 5.6 richiede 30 giorni di conservazione dei
  dati, salvo per le organizzazioni abilitate a usare il modello in regime ZDR. Se il tuo accordo ZDR non copre
  Opus 5.6, continua a usare `claude-opus-5-5`, che mantiene anche il fast mode sull'API Claude.
- **Rifiuti.** Un classificatore di sicurezza può spostare la sessione su un modello precedente, che resta attivo fino
  a un nuovo `/model`. Controlla quale modello è stato davvero eseguito prima di accettare il risultato.

> **Migrazione API a Opus 5.6 / Sonnet 5.6.** Sostituire l'ID non basta. Quattro aspetti cambiano rispetto a 5.5. Il thinking
> non si può più disattivare, nemmeno su Sonnet. `between_tools` restituisce un errore 400. Un output strutturato o una
> chiamata a uno strumento con schema rigoroso può fallire con `stop_reason: "schema_enforcement_failed"` in una risposta
> HTTP 200. Bedrock segnala questo errore con un HTTP 400 nelle richieste senza streaming o con un evento `error` durante lo
> streaming. In questi casi scarta l'output senza decodificarlo né eseguire chiamate a strumenti. L'API rifiuta le parole
> chiave estranee a JSON Schema, come `nullable`. Quando reinvii un blocco di ragionamento, l'API verifica che il prefisso
> (prompt di sistema, strumenti e messaggi precedenti) sia invariato. Se il controllo fallisce, per impostazione predefinita
> restituisce un errore HTTP 400. Con Message Batches, l'API può scartare i blocchi che non superano il controllo senza
> restituire un errore. Mantieni una cronologia che ammetta solo aggiunte in coda. Come nella versione 5.5, l'API rifiuta il
> *forced tool use* (`tool_choice: {"type": "any"}` o `tool_choice: {"type": "tool", "name": "report_review"}`), il prefill
> dell'assistente e il campionamento non standard. Con `tool_choice: {"type": "auto"}`, il prompt può chiedere una chiamata
> senza garantirla. Per `report_review`, decodifica gli argomenti in `ReviewResult` solo se la risposta si conclude
> correttamente con `stop_reason: "tool_use"` e contiene un blocco `tool_use` completo chiamato `report_review`. Computer use
> passa da `computer_toolset_20260801`, anche su Bedrock. Il thinking conta in `max_tokens`. Lascia margine e attiva lo
> streaming. Verifica **payload, streaming, strumenti e ripresa della conversazione**. **Compatibilità con 5.5.** I due
> modelli precedenti restano disponibili. Sonnet 5.5 accetta ancora `thinking: {"type": "between_tools"}` da `low` a `high` e
> mantiene `high` come livello di sforzo predefinito sull'API.

> **Sonnet 5**] Sonnet 4.6 `claude-sonnet-4-6`], sempre disponibile allo stesso prezzo aggiunto
> $3/$15) come autista giornaliero.*drop-in sostituzione[ accidentale* Il mio nome API, con tre cambiamenti comportamentali per arrivare
> sapere prima di migrare:
> - **Il pensiero adattivo abilitato da default** ; il manuale di pensiero esteso ( :`thinking: {type: "enabled"}` con la forza
>   `budget_tokens`) ora ritorna un altro ** errore 400** — migra a pensiero adattativo.
> - ** Parametri di campionamento bloccati**: qualsiasi valore non di default dell'esecuzione `temperature`, `top_p` o `top_k` Responsabilità
>   un errore 400.
> - **Nuovo tokenizer** (stessa linea comeOpus 4.7+): ~30% più gettoni per lo stesso testo (fino a 1.35x
>   Il tokenizer può sempre aumentare il numero di token caricati, quindi contare il rendimento
>   veloce con il punto finale di incontro di token e vedere i `max_tokens` stretti.
>
> Altre specificità operative: **Effort Controllo automatico** generalizzato (basso livello) : → **Traduzione:**, difetti *alto livello* su di noi
> l'API e non è così Claude Code), prima volta **cybersecurity salvaguarda il tempo reale** su un Sonnet (un rifiuto ritorna in HTTP)
> 200 con la forza `stop_reason: "refusal"`, non in errore — da gestire nel cliente), no Priority Tier, output assegnato 128K
> ([300K in lotto tramite l'intestazione beta `output-300k-2026-03-24`)]) È anche il nuovo modello predefinito degli aerei aggiuntivi
> Gratis e Pro su claude.ai.

> **Sconti comuni**: il prompt caching e il batch (–50% su input e output) si applicano a *tutti* i
> modelli Claude. La tariffa di lettura della cache dipende però dal modello: **Fable 5.2 costa $0.20/M
> token in cache letta** (contro $0.25/M per Fable 5.1). Il batch resta utile per il lavoro non urgente:
> riepiloghi di PR raggruppati, audit pianificati e generazione di fixture. Fable 5.2, Opus 5.6 e Sonnet
> 5.6 includono il contesto 1M alla tariffa standard, senza supplemento per il contesto lungo.
>
> **Precisazione sui prezzi.** La lettura della cache costa **0,025× l'input** su Fable 5.2/5.1 ($0.20 e
> $0.25/M), **0,05×** su Opus 5.6/5.5 e Sonnet 5.6/5.5 ($0.20 e $0.10/M) e 0,1× su Haiku 4.5. Haiku 5.5 è
> l'unico modello attuale con una **fascia legata alla lunghezza del prompt**: oltre 100 000 token di input
> (cache inclusa), tutte le sue tariffe sono moltiplicate per cinque. Batch: Fable 5.2 $4/$20, Opus 5.6 $2/$10,
> Sonnet 5.6 $1/$5. Fast mode: Fable 5.2 $16/$80; Opus $8/$40, sull'API Claude per Opus 5.5 e solo su Google
> Cloud per Opus 5.6. `inference_geo: "us"` applica un moltiplicatore di 1,1× alle categorie interessate.

> **Claude Fable 5.2 sostituisce Fable 5.1 nel routing attivo di questa guida.** Particolare attenzione
> Tecnico: ID parametri `claude-fable-5-2` (`anthropic.claude-fable-5-2` su Bedrock), contesto esterno **1M**, uscita corrente **128K**,
> **$8/$40**, scrivere cache 5 Min $10 e non è così 1 h $16, cache lettura **$0.20/M**, lotto $ compensare$4/$20, modalità rapida `speed: "fast"` à
> $16/$80, il pensiero adattativo sempre attivo, lo sforzo predefinito `high`, cutoff giugno impegnati 2026, ritiro non prima dell'inizio
> 9 Novembre 2027. Stessi vincoli come : 5.1: **30 giorni di conservazione obbligatori (no RDA senza autorizzazione)
> Esprimere la voce**, `tool_choice: any/tool` e preriempire in termini di tempo 400, campionamento a omit, no Priority Tier, no strutturato
> outputs per le organizzazioni CMEK. Il modello genera circa probabilità 30 % più veloce rispetto alla 5.1. **Il mio amore 5.2** è la stessa cosa
> modello con meno garanzie, riservato alle organizzazioni verificate.
>
> **Posizionamento.** La matrice ufficiale è «la maggior parte dei carichi inizia con Opus 5.6»; si passa a
> Fable 5.2 se le eval a `xhigh` o `max` restano insufficienti su ragionamento impegnativo o attività lunghe.
> L'indice di Artificial Analysis qui sopra assegna 58 a Fable 5.2 High per $7.51 per attività, contro 59 a
> Opus 5.6 High per $2.06. La scorciatoia «Fable a basso sforzo prima di Opus ad alto sforzo» non vale quindi
> più come regola generale. Conseguenza pratica:
>
> ```text
> Opus 5.6 High insufficiente (capacità)      → Opus 5.6 Extra, poi Fable 5.2 High, da misurare sul benchmark Scala privato
> Decisione difficile occasionale (advisor)   → Opus 5.6 High; Fable 5.2 High se Opus è già l'esecutore
> Incarico lungo e autonomo                   → Opus 5.6 High o Extra; Fable 5.2 High se le eval di Opus falliscono
> Attività circoscritta, bug UI/frontend, revisione ordinaria → Opus 5.6 o Sonnet 5.6 restano le scelte più convenienti
> ```
>
> ** Cambiamenti di cambiamento dal Fable 5.1** (controllato nella guida ufficiale di migrazione):
> - **Il controllo del prefisso** ora vale per tutti gli account. Restituire un blocco di thinking con un `system`,
>   strumenti `tools` o una cronologia diversi da quelli usati per generarlo restituisce un errore 400 (`The block is bound to a different
>   conversation`). **Una modifica all’elenco degli strumenti MCP tra due richieste conta come modifica**. Mantieni
>   fisso l’elenco per tutta la sessione oppure usa le modifiche agli strumenti durante la conversazione (beta
>   `inline-tools-2026-09-15`, tramite messaggi con `role: "system"`). Fai attenzione agli harness che caricano strumenti
>   su richiesta e cambiano `tools`;
> - **Fable 5.1 e Opus 5.5 non leggono i thinking blocks di Fable 5.2** (vengono eliminati senza errore,
>   quindi il ragionamento si perde in silenzio), mentre Opus 5.6 li legge. Fable 5.2 legge quelli di 5.1 e di
>   Opus 5.5, ma **non quelli di Opus 5.6**. I fallback lato server (beta `server-side-fallback-2026-07-01`)
>   passano a un altro modello in caso di rifiuto: `fallbacks: "default"` sceglie la destinazione in base alla
>   categoria di rifiuto, la forma ad array indica il modello di riserva. Registra sempre il modello eseguito;
> - `computer_20251124` restituisce 400 (escluso Bedrock): usare `computer_toolset_20260801`;
> - il consigliere di un esecutore Fable 5.2 deve essere `claude-fable-5-2` o `claude-mythos-5-2`;
> - pensiero conta in aumento `max_tokens` (rischio di attesa `stop_reason: "max_tokens"` prima di qualsiasi testo) e necessità Fable 5.2 per la sua
>   ** limite di tasso proprio**, distinta da Fable 5/5.1Nuove beta utili: compattazione su richiesta
>   (`compact-2026-09-04`), blocchi mentali (attualizzanti`thinking-binding-controls-2026-08-01`, con l'aiuto
>   `prefix_mismatch_behavior: "drop_block"` solo come palliative).
>
> **Comportamenti che influiscono direttamente sulla qualità delle differenze e sul costo aggiunto** (promping guida automatica) Fable 5.2) :
> - **Proprietà del codice.** Senza istruzioni esplicite, il modello aggiunge alla struttura esistente, duplica e segnala la necessità
>   problemi simili invece di correggerli. La frase proposta da Anthropic ("Questa base di codice è tua...") non significa
>   unire il codice duplicato in circa la metà dei test, ma il costo circa 1,5 × token di uscita, aggiungere vuoto
>   test e documenti non richiesti e cambia un comportamento esistente in un processo in sei a dieci. **Per i biglietti
>   alla differenza minima di questa guida, non aggiungerla**; riservarla ad un compito esplicito di deduplica o refactor, ordinarla
>   e rileggere il diff piuttosto che il riassunto, che spesso omette piccoli cambiamenti.
> - **Over-delegation.** A proposito di: `xhigh` e non è così `max`, Fable 5.2 può lanciare i subagenti per rileggere il proprio lavoro, e la conseguente
>   i subagenti possono rappresentare una gran parte del costo della sessione. Audits le linee di `AGENTS.md`, abilità e frequenza
>   file di agenti che invitano a delegare, e controlla il modello predefinito di subagenti.
> - **Premature termina la fase finale** (elenco delle attività rimanenti, offrono di continuare) più frequenti per arrivare `low` e non è così `medium`:
>   per una lunga missione, aggiunge l'istruzione "non fermarsi finché non c'è ancora lavoro richiesto", mentre
>   distinguere l'ostacolo ordinario (da trattare) e il blocco deliberato (file proibito, guardia: da lasciare e anticipare
>   Mantenere le proprie conferme per azioni rischiose.
> - **Bilancio del server ̄circuit break.** Il mondo del lavoro `task_budget` API è indicativo: fisso a frequenza **soffitto esterno** costo, prezzo
>   numero di chiamate, durata e numero di tentativi nell'imbracatura. Troppo stretto `max_tokens` può interrompere
>   Fable prima del primo testo visibile, perché i token di pensiero contano nell'output.
>   silenzioso, utilizza gli aggiornamenti tool-to-tool quando disponibili invece di moltiplicare i rilanci.
> - **Istruzioni inerite per essere purificato** : "risposta senza deliberazione" non interrompe la riflessione da `medium`
>   (meno sforzo); linee "tratta questa risposta come finita" dal prompting temporaneo Opus 5.5 fare il lavoro
>   il modello molto meno in grado di recuperare con i propri errori; i bilanci dei gettoni scritti nel prompt dei comandi
>   può essere rimosso a `high`/`xhigh` senza perdita; le precauzioni di archiviazione obsolete riducono la memoria guidata
>   Questo è esattamente il ruolo di `/doctor prompt-audit` (sezione 3, subagenti).
>
> **Accesso e quota.** Claude Code **2.1.321+** (`claude --model claude-fable-5-2` ; gli alias : `fable` dipende da:
> I piani Max/Ultra ammissibili possono utilizzare Fable fino a una frazione incassata **50 % della percentuale di ricezione
> limiti settimanali**, a seconda delle condizioni effettive; l'uso su Pro può dipendere da crediti aggiuntivi previsti
> o promozione temporanea. Non confondere
> Mai. **modello visibile**, **quota inclusa** e non è così **fatturazione API/crediti ufficiali** : controlla la schermata di consumo e la frequenza
> Recalibrare lo sforzo `medium`, `high` e `xhigh`] e il costo per compito.

> **Nota tokenizer :**: il nuovo tokenizzatore è stato introdotto dal **Opus 4.7** (Non ho paura) 4.8) e genera fino a ~ stanziamenti ~35% della popolazione
> token oltre aOpus alternative 4.6 per lo stesso testo. **Sonnet: 5 adottare la stessa linea abituale** (~30% più gettoni rispetto alla quantità
> Sonnet 4.6], fino a 1.35x a seconda del contenuto). La penalità di conteggio rimane rilevante per Opus a pretendere
> prezzo identico; su Sonnet preciso 5, la tariffa permanente **$2/$10** compensa una gran parte dell'aumento del numero percentuale
> di gettoni in relazione a Sonnet 4.6. Il passaggio Opus 4.7 →] 4.8 non comporta alcuna penalità aggiuntiva per il tokenizer.

> **Opuscolo 5 e la transizione dal vuoto 4.8** Opuscolo 5 è ora il segreto **Modelli su misura Anthropic difficile da default** Votazioni
> identico a quello di Opus 4.8 ($5/$25) Guardia militare 4.8 solo come un fallback di compatibilità o un riferimento storico.
> - **Modalità veloce** ($10/$50, ~2.5x velocità standard): per un compito difficile ma preciso *Interattivo:* (debug in coppie),
>   Opuscolo 5 Veloce è spesso un acquisto migliore di Fable.
> - **Effort Controllo automatico**: guida per sforzo rimane il passo esplicito prima di arrivare Fable 5.2. On Opussure 5, `xhigh` e non è così `max`
>   richiedono che il pensiero rimanga attivo; `thinking: disabled` con questi livelli restituisce un errore 400.
> - **Flussi di lavoro dinamiche** rimane rilevante per il parallelismo su scala codebase; in dotazione Claude Code, completalo ora esatta
>   **Agent Teams** rimane sperimentale e **Ultrareview** in anteprima di ricerca: don't trasformarli normalmente
>   e ancora nelle dipendenze obbligatorie del flusso di lavoro.

> **Nota Claude Managed Agents :** (piattaforma ospitata, beta pubblica dal mese di aprile) 2026, header urgentemente
> `managed-agents-2026-04-01`) : dal Codice con Claude (articolo6 Maggio 2026), la piattaforma aggiunge precedenti **Risultati in corso** (grading)
> indipendente all'ingresso, loop di revisione se l'uscita non passa), **orchestrazione multi-agent frequenza** (fino a tre)
> 20 un sub-agente specializzato parallelo su un filesystem condiviso, **webhooks** (beta)]
> **Sognare l'amore** (anteprima di ricerca: la cura della memoria tra le sessioni).
> tasso API + $0.08 all'ora di sessione attiva. Per questa guida, questa è la terza opzione sulle missioni lunghe,
> accanto a Fable mono-agent e Opus + Dynamic Workflows — rilevanti soprattutto se si desidera un'imbracatura ospitata con frequenza
> Criteri di successo eseguibili (Outcomes è la versione della piattaforma della "gate of review" nella sezione Garanzia 15A).

> **OpenAI Agenti API** è il ciondolo lato ospitato OpenAI: utilizza il metodo
> imbragatura gestita da Codex con ** sessioni sostenibili[**], compattazione e recupero gestito, MCP e sub-agenti con contesto isolato.
> Due primitivi si materializzano direttamente il contesto ingegneristico della sezione 10: **tool search**] non fa pagare l'eliminazione
> definizioni degli strumenti che quando diventano rilevanti, e ** programmazione tool call** consente stringing, aggregazione
> parallelizzare e filtrare le chiamate prima di reiniettare solo risultati utili.
> OpenAI a Anthropic: confronto **]Agents API**, Claude Managed Agents and Local imbracature a costo di autorizzazione
> cambiamento accettato, mantenendo le stesse specifiche, test e regole di arresto.
>
> **L'uso del computer** può anche funzionare in un browser ospitato da OpenAI].
> crea la sessione, approva esplicitamente ogni nuova origine e gestisce l'autenticazione sensibile stessa.
> Un'approvazione originale non è una conferma per azione: per l'acquisto, la cancellazione o altre transazioni
> mantenere un runtime controllato o un gate applicativo separato.


Caratteristiche operative complementari:

| Modello:         | Relativamente la latenza | Prompt nascondiglio     | Batch (–):–50%) | Specifiche operative necessarie                                                                        |
|----------------|------------------|--------------------|--------------|---------------------------------------------------------------------------------------------------|
| **Fable 5.2** | Moderata | Sì; lettura $0.20/M | Sì | Adaptive thinking sempre attivo; predefinito `high`; sforzo per messaggio; fast mode $16/$80 |
| **Opus 5.6** | Moderata | Sì; lettura $0.20/M | Sì | Adaptive thinking sempre attivo; predefinito **`medium`**; Low→Max; conservazione di 30 giorni |
| **Sonnet 5.6** | Rapida | Sì; lettura $0.10/M | Sì | Adaptive thinking sempre attivo; predefinito **`medium`**; Low→Max |
| **Haiku 5.5**  | Più veloce   | Sì, leggere $ compensare$0.01/M | Sì.          | Il pensiero adattativo predefinito; lo sforzo predefinito `medium`; il livello di prezzo oltre 100K tokens assegnati |

<!-- section: s-4 -->
### OpenAI Codex]]

**GPT‑6.2 Sol** è il difetto raccomandato per la correzione **codifica complessa e ripetuti workflow agente** In un'altra Codex quando disponibile. OpenAI posizionarlo come più efficace dal compito di Sol casualità 6.1, allo stesso tasso accelera API. **GPT‑6 Luna** obiettivi focalizzati, ripetibili e ad alto volume attività; **GPT‑6.1 Terra** è il livello intermedio. **GPT‑6.3 Astra** rimane l'escalation di capacità per i compiti più esigenti.

| Modello:          | API significare        | Prezzo standard / prezzi 1 Token M (input / output) | Ruolo consigliato in questa guida |
|-----------------|---------------|---------------------------------------------|-------------------------------|
| **GPT‑6 Luna**  | `gpt-6-luna`  | **$0.10 / $0.50** | Micro-dev, modifiche meccaniche, test semplici, ordinamento e lavoratori a basso rischio |
| **GPT‑6.1 Terra** | `gpt-6.1-terra` | **$1 / $5** | patch locale e recensione mirata quando Luna manca giudizio casual |
| **GPT‑6.2 Sol** | `gpt-6.2-sol` | **$2 / $10** | **Default Codex Agent Medium**: Emissione end-to-end, funzionalità multi-file, test, PR, revisione e stewardship |
| **GPT‑6.3 Astra** | `gpt-6.3-astra` | **$8 / $40** | Frontier: problema molto ambiguo, contratto critico, escalation della capacità produttiva |
| **GPT‑6.1 Sol** | `gpt-6.1-sol` | **$2 / $10** | Alternativa se Sol 6.2 non è disponibile |

> **GPT‑6.1 Terra si colloca tra Luna e Sol.** Lanciato il 26 ottobre 2026 (`gpt-6.1-terra`), costa
> **$1/$5** ($0.05/M per l’input in cache), la metà di Sol 6.1, e offre la stessa finestra di contesto
> di circa 1,05M token. È disponibile in ChatGPT Work e Codex (piani Plus, Pro, Enterprise ed Edu, esclusa
> la scheda Chat) e richiede una versione recente di Codex CLI (0.159+ secondo le fonti). OpenAI lo
> propone per la correzione di bug comuni, l’uso del computer, l’analisi di immagini e la scrittura.
> Per i compiti di programmazione più impegnativi, questa guida consiglia **Sol 6.2 o Astra 6.3**. Il punteggio
> pubblicato su Terminal-Bench 4.0 è del 50,3 % con livello di sforzo max. In questa guida, Terra è il
> **candidato naturale per le patch circoscritte e la revisione di piccoli diff** quando Luna non
> basta e Sol costa troppo. Prima di modificare la matrice, confronta i modelli sulle stesse attività.

> **GPT‑6.2 Sol e GPT‑6.3 Astra**: finestra di contesto da 1,05M token, con massimo 922K in ingresso e 128K in uscita.
> Input in cache: $0.10/M per Sol e $0.40/M per Astra; scrivere cache per 30 min costa 1,25× l'input e per 12 h, 2,5×.
> Oltre 272K token in ingresso, input e cache costano il doppio e l'output costa 1,5× per l'intera richiesta.
> Batch costa 50 % di Standard; Flex non è disponibile per Sol 6.2 e Astra 6.3.
> Non equiparare i prezzi API alle quote dell'abbonamento. Il monitoraggio autonomo dipende dall'ambiente, non dal modello.
> Valuta entrambi i modelli nello stesso ambiente e repository prima di cambiare percorso.

> **Fast è un livello di servizio, non un modello né uno sforzo.** Per GPT‑6.3 Astra costa 2× Standard
> per una latenza ridotta, senza SLA. Ultrafast non è disponibile. Usa Standard per le missioni agenziali lunghe;
> misura il vantaggio di Fast quando l'interazione è davvero limitata dalla latenza.


In questo caso **Codex / Lavorare**, ragione con livelli visibili dovuti **La luce del sole → Medioriente → E' un'ottima idea. → Esclusivamente → La mia vita è un'altra**. L'impostazione predefinita di questa guida è **Soil Medio e Medio**, **Luna alta** per micro-loops e frequenza **Astra Lights** per un'escalation di capacità. `Ultra` è più di una singola corsa mono-agent ed è redditizio solo se il lavoro può effettivamente rompere in assi indipendenti. API, i nomi di livello rimangono evidenti `low/medium/high/xhigh/max` in base al modello: non confondere la formulazione prodotta con il valore portatile di correzione `reasoning.effort`.

Il mondo del lavoro GPT‑5.6 i modelli possono rimanere disponibili durante il rollout, ma non sono più il percorso attivo predefinito per questa guida.

<!-- section: s-5 -->
#### Cinque dimensioni da non confondere

| Lever:                            | Cosa cambia?                                                                                     | Pratiche regole                                                                                                           |
|-----------------------------------|-----------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------|
| **Model**] significa                        | Capacità, velocità e prezzo: Luna, Terra, Sol urgente 6.2 o Astra uguale 6.3.                                 | Luna per il limite; Sol 6.2 per agentici ripetuti; Astra solo quando la capacità superiore riduce le coperture. |
| **Effort**]]] significare                        | Bilancio motivante: formulazione Codex Luce→Ultra; API `low/medium/high/xhigh/max` Secondo il modello. | Terreno: Media predefinita; Luna: Alto; Astra: Luce; aumentare solo se la pianificazione/verificazione garantisce.   |
| **`reasoning.mode: "pro"`** (API) | Modalità per i modelli compatibili. | Non disponibile su GPT‑6.3 Astra; rimuovi l’impostazione durante la migrazione. |
| **`ultra` come uno sforzo Codex**    | Alcuni SDK/harness riescono Codex ora esplodere `ultra` come un livello di ragionamento superiore a quello `max`. | Trattala come una capacità di imbracatura, non come valore portatile di Responses probabili API.                             |
| **Ultra / Multi-Agent**]           | Orchestrazione di diversi agenti o sessioni a seconda della superficie prodotta/aggiustaAPI.                         | Utilizzare solo se il lavoro effettivamente si separa in parti indipendenti.                                          |

In questo caso **Risposta API**, il valore massimo documentato dell'esecuzione `reasoning.effort` rimane invariato `max` e non è così **Multi-agent aggiunto** rimane una funzionalità beta distinta. In qualche imbragaturaCodex, casuale `ultra` può invece designare uno sforzo di ragionamento. Pertanto, non dedurre mai la semantica dalla parola "ultra" da sola: log la superficie, il modello, lo sforzo e il numero effettivo di agenti. OpenAI non pubblica un moltiplicatore di costi fissi; la misurazione totale dei costi, la latenza e il tasso di successo sul tuo repository prima della standardizzazione.

<!-- section: s-6 -->
#### Astra: Controllo delle missioni lunghe

Astra aggiunge tre funzionalità particolarmente utili per gli agenti:

```text
chiamate asincrone agli strumenti
→ continuare a ragionare o chiamare altri strumenti mentre uno strumento lento è in esecuzione

cambio di direzione durante il turno
→ aggiungere un vincolo o cambiare direzione senza riavviare l'intero incarico

aggiornamenti della configurazione
→ cambiare lo sforzo durante l'esecuzione senza invalidare inutilmente il prefisso della cache
```

Per un agente backend, preferisce l'autorizzazione **Risposta API** : lo strumento che chiama Astra è la superficie di riferimento. Astra non accetta limiti `reasoning.effort = none`né le impostazioni personalizzate di casualità `temperature` / `top_p` Documentato come incompatibile. 

**GPT‑6.3 Astra** accetta audio nativo e lo strumento `video_read` nella Responses API. Può riesaminare
passaggi precisi di una registrazione e collegare suono e immagini. Il **ragionamento persistente**, disponibile in
Codex e in beta nella Responses API, può lavorare fino a 24 h per turno con strumenti e verifiche. Sostituisce lo
sforzo fisso per quella esecuzione: ometti `reasoning.effort`. Definisci ambito, budget e regole di arresto; controlla
le azioni esterne, perché OpenAI ha osservato casi di prosecuzione oltre gli avvisi o l'ambito richiesto.

Per adottare il nuovo ID `gpt-6.3-astra` in Responses o Agents, mantieni strumenti e sforzi compatibili, rimuovi
`reasoning.mode: "pro"` e sostituisci `service_tier: "ultrafast"` con `"fast"` o il livello predefinito. In Agents,
cambia il livello nella stessa richiesta del modello per agenti o sessioni salvati. Verifica su attività Scala rappresentative.

<!-- section: s-7 -->
#### Disponibilità e superfici disponibili ChatGPT / Codex

| Informazioni generali                  | Accesso al modello e modalità accelerata                                                                                                               |
|--------------------------|------------------------------------------------------------------------------------------------------------------------------------|
| **ChatGPT Lavorare / lavorare Codex** | GPT‑6.2 Sol e GPT‑6.3 Astra, GPT‑6.1 Terra, Luna e fallback secondo piano, cliente, spazio di lavoro e rollout.                                              |
| **Sol 6.2 / Astra 6.3 sbagliato**  | Inoltre, Pro, Business, Enterprise ed Edu in Codex/Work secondo i diritti; Light→Ultra controlli di sforzo secondo i parametri disponibili. |
| **GPT‑6 Luna**           | Modello economico per compiti focalizzati e ripetibili in Work/attrazioneCodex.                                                            |
| **Ultra / multi-agent**  | Da riservare agli assi indipendenti; non assimilarlo a "più riflessione" su una catena sequenziale.                    |
| **API**                  | `gpt-6.2-sol`, `gpt-6.3-astra`, `gpt-6.1-terra`, `gpt-6-luna` tramite superfici supportate; controllare gli strumenti e lo sforzo per modello.                |

I diritti effettivi dipendono sempre dal piano, dalla regione, dallo spazio di lavoro e dal rollout. Mai codificare una regola di prodotto durevole dal nome di un abbonamento.

<!-- section: s-8 -->
#### Caching, sicurezza e salvaguardie

GPT‑6.2 Sol fatturare la cache in ingresso **$0.10/M** contro $2/M in input standard; le scritture della cache rimangono a vuoto 1,25× input. GPT‑6 Luna per il tempo libero **$0.01/M** in ingresso cache. Stabilizza la parte superiore del prompt (attiva`AGENTS.md`convenzioni Scala, contratti, regole di prova) e lascia diffs, logs ed errori di seguito.

> **Due leve di costo per volume.** Suggerimenti GPT‑6.1 Sol e non è così GPT‑6 Luna, Batch e Flex costi aggiuntivi 50 % in meno rispetto a
> Standard; su richiesta GPT‑6.2 Sol et GPT‑6.3 Astra, Batch mantiene questa riduzione, ma Flex non è offerto.
> Utilizzarli per la tolleranza di latenza: audit pianificati, riassunti di PR raggruppati, generazione di set-up e smistamento
> massa. Non trasporre automaticamente queste tariffe API quota ChatGPT/Codex]: l'indicatore giusto rimane il costo per autorizzazione
> compito completato nella superficie effettivamente utilizzata.

**GPT‑6.3 Astra è classificato Critical per la sicurezza informatica** nelle valutazioni di preparazione di OpenAI. Le misure di sicurezza possono ritardare o interrompere attività legittime. Le prove di allineamento hanno rilevato casi in cui il modello ha proseguito oltre gli avvisi o l’ambito richiesto: verifica i limiti delle azioni e i punti di approvazione umana.

Con Astra, rendere ancora più esplicita: filescope, rete, operazioni esterne, scrittura distruttiva, bilancio, durata, condizioni di chiusura e validazione umana. Punto utile per il codice sensibile: **Astra supporta la conservazione dei dati zero per i clienti API idonei**, mentre Fable 5.2 impone 30 giorni per impostazione predefinita, a meno che non espressamente autorizzato daAnthropic.

<!-- section: s-9 -->
#### Benchmark e cautela

Il confronto pubblicato da OpenAI per GPT‑6.3 Astra riporta **67,3 % a $4,40/attività** su Terminal-Bench 4.1
(Fable 5.2: 65,8 % a $49,98) e **48,4 % a $7,78/attività** su FrontierCode-AA 2.0
(Fable 5.2: 48,8 % a $43,37). Ambiente di esecuzione, budget e attività incidono sia sul punteggio
sia sul costo; questi risultati non garantiscono modifiche accettate migliori nel repository Scala.

Per questa guida, la conclusione operativa è:

```text
GPT‑6 Luna High = micro-sviluppo e worker Codex sotto stretto controllo umano.
GPT‑6.2 Sol Medium = scelta predefinita di Codex per la programmazione agentica end-to-end.
GPT‑6.2 Sol High = funzionalità complessa, migrazione e recupero difficile.
GPT‑6.3 Astra Light = aumento di capacità prima di portare meccanicamente Sol allo sforzo estremo.
Sonnet 5.6 Medium = micro-sviluppo con Claude e attività agentiche ben specificate.
Opus 5.6 Medium = scelta predefinita di Claude per la programmazione agentica autonoma.
Opus 5.6 High = architettura, debugging e refactoring complessi.
Opus 5.6 Extra, poi Fable 5.2 High = passaggio successivo quando Opus High resta insufficiente.
Astra o Fable = scegliere in base al costo per modifica accettata, non al prezzo per token.
```

<!-- section: s-10 -->
### GPT‑6.3 Astra e Claude Fable 5.2

Confronta i modelli nei rispettivi ambienti reali, con la stessa specifica e gli stessi test, misurando il costo per modifica accettata.
Entrambi costano **$8/$40 per milione di token** in Standard con contesto breve; Astra addebita $0.40/M per l'input in cache.
Su Terminal-Bench 4.1 OpenAI riporta 67,3 % a $4,40/attività per Astra contro 65,8 % a $49,98 per Fable.
Su FrontierCode-AA 2.0 i punteggi sono 48,4 % e 48,8 %. Questi dati non determinano da soli la qualità su Scala.

Regola pratica per la scelta:

```text
Piccole modifiche interattive → GPT‑6 Luna High o Sonnet 5.6 Medium
Issue standard dall’inizio alla fine → GPT‑6.2 Sol Medium con Opus 5.6 Medium per la revisione
Architettura, analisi della causa principale o refactoring complessi → Opus 5.6 High con Sol 6.2 per mettere in discussione l’approccio
Sol High raggiunge il limite delle sue capacità → GPT‑6.3 Astra Light, poi Medium se necessario
Opus High raggiunge il limite delle sue capacità → Opus 5.6 Extra, poi Fable 5.2 High se necessario
Stessa attività al limite delle capacità dei modelli → Usa due worktree e gli stessi test per confrontare costi e qualità
```

Scegli l'agente che scrive in base all'attività; l'altra famiglia può fornire una revisione indipendente. Eseguire entrambi i percorsi completi in parallelo ha senso per una prova comparativa o una decisione ad alto impatto.

<!-- section: s-11 -->
### Modelli open-weight cinesi (Kimi, GLM e il resto del cluster)

Da metà strada2026una terza famiglia è stata fondata accanto adAntropic andOpenAI: i modelli precedenti **Apritori di livello anteriore cinesi**, che raggiunge un codice agentec vicino a Sonnet/Opus ad un costo molto più basso per token. Scala chi è già pilotando Claude Code e non è così Codex, non sono sostituzioni per il driver giornaliero, ma **una leva di costo su una specifica classe di subtask** e un altro **opzione sovranità** (self-host) per il codice sensibile.

**Trappola di categoria da chiarire subito**: questi modelli **non** sono nella stessa categoria di Qwen4-35B-A3B. Qwen in locale (35B/3B attivi, 57B memorizzati) è davvero utilizzabile sul tuo portatile da 128 GB: UD-Q4_K_XL lascia un margine molto ampio, UD-Q5_K_M è il miglior default e UD-Q6_K resta praticabile. UD-Q8_K_XL si può caricare, ma va validato con il contesto, IntelliJ e sbt realmente aperti. GLM‑5.3 (753B) e soprattutto Kimi K3.1 Pro (2.8T) **non** entrano in locale in 128 GB: sono modelli **API** (Z.ai, Moonshot, OpenRouter) o **self-host su server multi-GPU**. Prevedi un nodo da 8 GPU H200 in FP8 per GLM‑5.3, e almeno 8 GPU di classe B300 per i circa 1,56 TB di pesi di Kimi K3.1 Pro. Non metterli mai nella casella «Qwen locale»: appartengono alla casella «API di terze parti» o «server di team».

| Modello:      | Editore / accesso                                                                                                    | Architettura                                                                                             | Backgroundgrounds                 | Prezzo: API (in / out /M) corrente                | Perf benchmark (misure indipendenti / editor) :                                                                                             |
|-------------|--------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------|--------------------------|---------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------|
| **Kimi K3.1 Pro** | Moonshot — API, OpenRouter (`moonshotai/kimi-k3.1-pro`), Kimi Code CLI ; **pesi completi pubblicati** con licenza Kimi K3.1 Pro | MoE 2.8T total, **104B attivi** ; 896 experts, 16 attivi ; KDA + Gated DeepSeek Sparse Attention, visione nativa | 1M | **$2 / $10** (cache-hit input $0.20) ; Highspeed $4 / $20 | Vals Terminal-Bench 4.0: 63,64 % per $4,57/attività; fornitore: Terminal-Bench 4.0 65,7 con Claude Code, DeepSWE v1.1 75,5 |
| **GLM‑5.3** | Zhipu/Z.ai — API OpenAI- **e Anthropic-compatible**, GLM Coding Plan ; pesi pubblicati con licenza GLM‑5.3 (non MIT) | MoE **753B** total ; numero attivo non documentato ufficialmente | 1M (output 128K) | **$1.40 / $4.40** (cache input $0.26) | Punteggi del fornitore: Terminal-Bench 2.1 88.2 e Terminal-Bench 3.0 28.3; da confrontare con un protocollo identico |

**GLM‑5.4** è offerto solo nel GLM Coding Plan, con la visione. Finché non ha un'API a consumo, GLM‑5.3 resta il riferimento per l'API, OpenRouter e il self-host. Prima di un bake-off, verifica quale versione serve davvero ciascun accesso e fissala nel protocollo.

**Effort di ragionamento.** GLM‑5.3 e Kimi K3.1 Pro espongono gli stessi livelli, `low`, `high` e `max` (`reasoning_effort` in Moonshot), con **`max` come default** nell'API, e il loro thinking non si può disattivare. Kimi Code può impostare un default diverso secondo versione e piano: fissa quindi sempre l'effort in modo esplicito in un benchmark o in un'automazione. Per un'attività interattiva breve, parti da `low` o `high`; riserva `max` alle missioni lunghe in cui il suo costo di output è giustificato.

<!-- section: s-12 -->
#### Dove entrano in cerca *tonnellata* routing sessuale

```text
✅ Review di volume e triage a basso rischio        → GLM‑5.3 (high): prezzo per token molto inferiore a Opus, ma il costo per attività va misurato
✅ Estrazione, classificazione, PR summary massivi → GLM‑5.3 o Kimi K3.1 Pro, in batch, quando il volume rende costosi Sonnet/Terra
✅ Generazione frontend / mockup web               → Kimi K3.1 Pro (buoni segnali frontend, da misurare) se esci dal perimetro Scala puro
✅ Secondo parere indipendente con pesi aperti → un modello di una 3e scuola di addestramento riduce i punti ciechi comuni a Claude/GPT
✅ Codice sensibile / air-gapped / sovranità       → GLM‑5.3 in self-host (rileggi la licenza GLM‑5.3): nulla esce dalla tua infrastruttura
```

```text
❌ Modello principale per Scala ogni giorno al posto di Sonnet 5.6: è capace, ma perdi l'ecosistema (Claude Code, subagenti, Metals MCP maturi)
❌ Attività interattiva breve su Kimi K3.1 Pro con effort max: latenza e verbosità, cattivo acquisto; usa low/high
❌ Decisione architetturale critica in autonomia: mantenere Opus/Fable o chiedere un vero secondo parere a Sol; il modello con pesi aperti resta un'alternativa, non l'arbitro
❌ «Sostituire» Qwen locale: categoria sbagliata (vedi l'errore sopra)
```

<!-- section: s-13 -->
#### Accesso occasionale a GLM via OpenRouter

Per questo flusso di lavoro, non aggiungere un abbonamento GLM dedicato per impostazione predefinita. **GLM rimane un modello di backup**, per chiamare via [OpenRouter quando Claude Code, Codex e Qwen locale non ha risolto il problema. Questo preserva la diversità dei modelli senza aggiungere un nuovo account, chiave e piano da seguire.

Se GLM diventa uno strumento usato ogni settimana o porta un guadagno misurabile su una classe di attività, allora rivaluta il valore dell'accesso diretto Z.ai. Finché questa soglia non è raggiunta, la semplicità prevale.

<!-- section: s-14 -->
#### Il resto del cluster (per individuare, non adottare tutto)

`MiniMax M3` resta il modello frontier di MiniMax: combina coding di livello frontier, contesto di 1M *e* multimodalità nativa, con pesi pubblicati (428B in totale, 23B attivi). Il successore M3.1 è stato annunciato ma non è ancora disponibile; la versione utilizzabile più recente è `MiniMax M3.1 Flash` (`minimax/minimax-m3.1-flash` su OpenRouter): stessa architettura, contesto di 1M, input di testo, immagini e video, $0.15/$0.60 /M, con licenza MiniMax Community, non commerciale per default. `DeepSeek` offre V4 Pro e V4.1 Flash (`deepseek-flash`, $0.15/$0.60 /M nelle ore di minor traffico, $0.30/$1.20 nelle ore di punta), imbattibili nel rapporto costo/contesto lungo per il triage massivo. Nessuno è «il migliore ovunque»: la scena open-weight è un cluster serrato in cui la scelta giusta dipende dal compito e dal prezzo, non da una classifica globale.

<!-- section: s-15 -->
#### Due riserve da tenere a mente

1. **Provenza e distillazione.**Kimi si identifica come "Claude" in almeno uno scambio segnalato. **non è la prova della distillazione dovuta** e non consente alcuna conclusione scientifica o contrattuale sui dati di formazione. Se la provenienza conta per un cliente, richiede la documentazione dell'editore e tratta le informazioni come sconosciuto fino a quando non è pubblicato.
2. **Metodologia del Benchmark.** Le tabelle dell'editor mescolano diversi imbracature (KimiCode, apparent Claude Code, Codex, mini-SWE agent) e Kimi è sensibile alla conservazione della cronologia del *thinking*. Le deviazioni visualizzate sono spesso meno di un punto: non sempre sopravvivono a un cambio di imbracatura. **panificio controllato sui vostri compiti reali** (versione fissa, autorizzazioni fisse, test di accettazione deterministica, costo per cambiamento accettato), non adottato sulla base di una classifica.

<!-- section: s-16 -->
#### Protocollo di bake-off Scala: Kimi contro GLM

Non solo confronta le risposte finali. **15 attività private**, mai pubblicato, diviso tra:

```text
3 bug sottili di Scala 3: givens, implicits, varianza, tipi opachi
3 evoluzioni Play / Tapir / Pekko su un numero di file compreso tra 3 e 8
3 attività su Spark / concorrenza / prestazioni
3 revisioni di PR con difetti noti introdotti di proposito
3 attività di test: ScalaTest, ScalaCheck, mutation testing
```

Protocollo: stesso commit, stesso worktree iniziale, stessi strumenti, stesso limite di tempo, stessa rete, stesso pacchetto di contesto, stessi criteri di arresto e **tre ripetizioni per attività**. Testa Kimi e GLM separatamente in `high` e in `max`. Se gli harness non possono essere identici, pubblica due matrici e non attribuire lo scarto al solo modello.

Misure obbligatorie:

```text
- attività accettata dai test e dalla revisione umana;
- compilazione, test mirati e punteggio di mutazione;
- difetti di sicurezza o di contratto rilevati;
- righe aggiunte / rimosse e file interessati;
- numero di rilavorazioni, chiamate agli strumenti e cicli identici;
- token di input, cache, ragionamento e output;
- costo API totale, latenza e minuti di lavoro umano fino al merge;
- tasso di successo pass@1 e stabilità su tre esecuzioni.
```

Adotta GLM o Kimi su un flusso solo se riduce il costo per cambiamento accettato[** senza** degradare le salvaguardie. Un punteggio di editor più alto ma più correzioni umane è una regressione, non un guadagno.

<!-- section: s-17 -->
## Regola decisionale per compito :

<!-- section: s-18 -->
### Quando usare **Fable 5.2** (Mythos-class)

Fable 5.2 costa il doppio di Opus 5.6 per token ($8/$40 contro $4/$20). Anthropic consiglia di iniziare con **Opus 5.6
`medium`**, salire a `high` e poi a `xhigh`, e riservare Fable 5.2 alle eval ancora insufficienti. Fable `low` non è
più una scorciatoia predefinita: l'indice di Artificial Analysis gli assegna 48 per $2.49 per attività, contro 58 per
$1.64 a Opus 5.6 Medium. Casi in cui vale la pena provarlo:

```text
✅ Migrazione completa di un framework (Play 2 → 3, Pekko, aggiornamento Spark)
✅ Sessione autonoma di più ore / più giorni senza supervisione
✅ Refactoring tra moduli su > 10 file interdipendenti
✅ Debugging di un bug di dominio con una causa molto lontana dal sintomo
✅ Decisione architetturale senza una «risposta corretta ovvia» dopo aver provato Opus 5.6 Extra
✅ Attività per cui altrimenti pagheresti mezza giornata di un ingegnere senior
```

```text
❌ Attività con perimetro chiaro e circoscritto: Sonnet 5.6 o Opus 5.6 sono scelte più convenienti
❌ Revisione del diff o riepilogo di PR: eccessivo, costo inutile
❌ Generazione di boilerplate o fixture: bastano Qwen o Haiku
❌ Modifica di una sola riga o patch mirata: Luna High, Sonnet 5.6 Medium o Aider
❌ Attività difficile ma interattiva con la tua partecipazione: Opus 5.6 Medium/High in genere basta
```

> **Posizionamento di 5.2.** Anthropic consiglia di mantenere **Opus 5.6 come punto di partenza** per la
> maggior parte dei carichi. Prova Fable 5.2 dopo un fallimento misurato di Opus 5.6 Extra, in un contesto
> pulito, e inizia da `high`: a `low` e `medium` i turni che terminano troppo presto sono più frequenti.
> Misura il **costo per modifica accettata** sul benchmark Scala privato, invece di generalizzare i risultati
> del fornitore. La lettura della cache a $0.20/M, identica a quella di Opus 5.6, migliora l'economia dei
> prefissi lunghi e stabili. Quando il verificatore è affidabile, prova anche lo schema **Opus Medium → Opus
> High → Opus Extra → Fable High in caso di errore**, includendo ripetizioni, latenza, revisione e validazione umana.

<!-- section: s-19 -->
### Prompting per la ricerca Fable 5.2: Struttura a lunga missione :

Fable 5.2 (in inglese) 1M, uscita fino a esaurimento 128K) non è solo un Opus più forte, ma mira ad esigere il ragionamento e l'horizon a lungo termine quando le valutazioni Opus rimangono insufficienti. La continuità dei blocchi di pensiero e la stabilità delle definizioni degli strumenti diventano vincoli di imbracatura, oltre allo sforzo configurabile dal messaggio. `https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2`. Le leve sottostanti rimangono valide per arrivare 5.2 ; punti specifici per evitare 5.2 (proprietà del codice, over-delegation, prematura svolta termina, storica append-only, istruzioni ereditate da purificare) sono dettagliati nella nota Fable 5.2 della sezione su "Coastenziale Anthropic ».

Cinque leve specifiche:

1. **Carta della missione alla testa del contesto, nascosta.** Il blocco iniziale (oggettivo, non oggettivo, invariante, regole di arresto) non deve mai cambiare tra le torri: beneficia della punzonatura rapida e funge da ancora anti-guida su lunghe sessioni. Tutto ciò che evolve (stato, errori, diffs) va dopo.
2. ** Explicit persistent state. frequenza** In una missione multi-ora, richiede un file di stato`MIGRATION_STATE.md` in the worktree) che il modello aggiorna ad ogni pietra miliare: moduli elaborati, moduli rimanenti, decisioni prese, blocchi. Si tratta di questo file — non la conversazione — che è la base per la compattazione contestuale o il recupero.
3. **Checkpoint con criteri di uscita.** Taglia la missione in pietre miliari verificabili da comandi deterministici (classifica`compile`, test mirati, scalafmtCheckAll). Nessuna transizione al prossimo milestone senza attuale pietra miliare verde.
4. **Percorre lo sforzo a turno senza cambiare il modello.** Utilizzare`medium/high` per l'esplorazione, `xhigh/max` per una decisione davvero difficile, poi bisogna `low/medium` per un'edizione meccanica. Lo sforzo per messaggio conserva la cache ed evita di pagare il massimo livello durante la traiettoria.
5. **Se è necessaria una compattazione, impongono il suo contratto sommario.** Richiesta di preservare esplicitamente i problemi e le risoluzioni, le tracce provate o scartate, le decisioni e i vincoli, lo stato attuale, i punti aperti e i dettagli difficili da ricostruire. La compattazione del server gestisce già questa necessità; per una compattazione lato client, mai sommare in prosa gratuita senza questi campi.

Modelli di missione Fable 5.2:

```text
# MISSIONE (statica — non modificare durante la sessione)
Obiettivo: [migrazione / refactoring preciso]
Fuori perimetro: [cosa è esplicitamente escluso]
Invarianti: API pubbliche, contratti JSON, comportamenti elencati in AGENTS.md
Durata max: [N ore] — Costo max: [N USD] — Diff max per traguardo: [N righe]

# CONDIZIONI DI ARRESTO (statiche)
Fermati e riferisci subito se:
- occorre violare un’invariante per procedere;
- lo stesso traguardo fallisce 2 volte per cause diverse;
- occorre modificare build.sbt, una migrazione del database o un contratto pubblico;
- il tempo residuo stimato supera 2x la stima iniziale.

# PROTOCOLLO (statico)
1. Leggi AGENTS.md e MIGRATION_STATE.md.
2. Affronta UN traguardo: piano breve → diff → compilazione → test mirati.
3. Aggiorna MIGRATION_STATE.md e fai il commit del traguardo.
4. Riporta il traguardo completato, quelli rimanenti, i nuovi rischi e gli scostamenti dal piano.
5. Riprendi dal passaggio 2.

# STATO (dinamico — allega la versione corrente di MIGRATION_STATE.md)
[stato]
```

> **Continuità di Fable 5.2.** Non declassare una sessione in silenzio: Fable 5.1 e Opus 5.5 non rileggono
> i thinking blocks di Fable 5.2. Opus 5.6 li rilegge, ma non vale il contrario: passare da Opus 5.6 a
> Fable 5.2 fa perdere il ragionamento, da cui l'utilità di un handoff scritto. Non modificare nemmeno i
> vecchi messaggi, il prefisso di sistema o l'elenco degli strumenti riutilizzando quei blocchi: il
> controllo di coerenza può produrre un errore 400. Se è indispensabile cambiare strumenti o modello, salva
> lo stato utile in `MIGRATION_STATE.md`, poi riparti con un contesto pulito. `tool_choice: any/tool` è
> vietato su Fable 5.2; usa `auto` e valida il risultato con uno schema rigoroso.

> **Nota Operativa**: Un interruttore di sicurezza può cambiare il modello effettivamente eseguito.
> codice crittografico a basso livello o sicurezza, registra questo modello, controlla che mantiene il livello di capacità prevista e anticipata
> questo caso nella regola di arresto piuttosto che scoprirlo durante la sessione.

<!-- section: s-20 -->
### Quando usare **Opus 5.6**

È la **scelta predefinita di Claude Code per la programmazione agentica autonoma** su Pro, Max, Ultra, Team e API.
Inizia da `medium`, il suo sforzo predefinito. Sali a `high` quando la difficoltà sta nel ragionamento e usa `Extra`
(`xhigh`) o `Max` solo se le tue eval mostrano un vantaggio. Quando l'attività è circoscritta e basta un test mirato
per verificarla, Sonnet 5.6 `medium` costa meno.

```text
✅ Issue completa quando Claude gestisce il percorso esplorazione → patch → test
✅ Architettura, migrazione e piano tra più moduli
✅ Causa primaria lontana dal sintomo, implicits/givens/effetti difficili
✅ Refactoring ampio in cui la coerenza globale conta più della singola modifica
✅ Revisione indipendente di una PR scritta da Codex
✅ Orchestrazione di subagenti dedicati alla lettura con contesto isolato
```

```text
low    → risparmio ridotto rispetto a medium; da misurare prima dell'uso
medium → scelta agentica predefinita
high   → debugging, architettura, concorrenza o attività lunga difficile
Extra  → High insufficiente in un contesto pulito; non per un'attività soltanto «importante»
Max    → eccezionale, vantaggio misurato obbligatorio: stesso punteggio di Extra sull'indice citato, a 3,5 volte il costo
```

<!-- section: s-21 -->
### Quando usare **Sonnet 5.6**

La scelta Claude migliore quando **il senior mantiene un controllo stretto** o quando l'attività agentica è ben
specificata. Il suo sforzo predefinito è `medium`, anche sull'API. A `low`, Anthropic segnala che verifica meno il
proprio lavoro: imponi allora il test mirato.

```text
✅ Piccolo bug riproducibile
✅ Refactoring locale ben circoscritto
✅ Test di dominio e test basati su proprietà mirati
✅ Stack trace → diagnosi → correzione
✅ Funzionalità chiara con architettura già decisa
✅ Worker di implementazione che segue un piano umano o di Opus
```

```text
low    → trasformazione semplice / priorità alla latenza
medium → predefinito per micro-sviluppo e programmazione agentica ben specificata
high   → attività più lunga o più difficile
Extra / Max → da evitare salvo vantaggio misurato; passare a Opus 5.6 Medium
```

La regola economica non è quindi «Sonnet allo sforzo massimo prima di Opus». Sull'indice citato, Sonnet 5.6 Extra
ottiene 57 per $1.68 e 24,1 min per attività; **Opus 5.6 Medium** ottiene 58 per $1.64 e 14,9 min. Se Sonnet High
fallisce per un limite di capacità, passa a Opus invece di forzare Sonnet.

<!-- section: s-22 -->
### Quando usare l'immagine **Haiku 5.5**

Sistematicamente per le mansioni *ad alta frequenza e basso rischio*:

```text
✅ Subagenti di lettura o estrazione a basso rischio (output verificabile)
✅ Riepiloghi rapidi di log e PR
✅ Classificazione e instradamento
✅ Modifiche mirate < 20 righe
✅ Generazione di messaggi di commit
✅ Chiamate ripetitive a basso rischio, se il benchmark conferma il vantaggio
```

> **Haiku 5.5 sostituire Haiku 4.5 come operaio Claude.** Costi per l'uso **$0.10/$0.50** fino a che il prompt voglia arrivare
> rimane sotto controllo 100 000 tokens (cache read $ casual$0.01/M), i.e. ** dieci volte inferiore a quello dell'ordine Haiku 4.5** e lo stesso prezzo ordine come sommato
> GPT‑6 Luna ; al di là di 100Token K di entrata, cache inclusa, tasso aumenta a $ salta$0.50/$2.50Backgroundgrounds 1M, uscita corrente 128K,
> Il pensiero adattivo attivo per impostazione predefinita e ** parametro `effort` supportato (`medium` per impostazione predefinita)**.
> la prefill ora restituisce l'ordine 400, `temperature`/`top_p`/`top_k` sono da omettere, forza `budget_tokens` Responsabilità 400, il segreto
> pensiero conta in aumento `max_tokens`, e una forzata `tool_choice` rimane accettata ma rimuove la riflessione prima della chiamata.
> Il tokenizer ha circa 30% più gettoni di Haiku 4.5. Regola pratica: mantenere i contratti subagent
> **100K tokens[**]] per rimanere nell'atterraggio inferiore, che unisce la disciplina di isolamento della sezione 3.
> Haiku 4.5 rimane attivo, ma il ritiro è ora possibile in qualsiasi momento con il solito 60 avviso di giorni.

<!-- section: s-23 -->
### Quando usare l'immagine **GPT‑6 Luna**

```text
✅ Micro-sviluppo: modifica locale della quale controlli la direzione
✅ Test semplici, fixture, boilerplate, rinominazioni e trasformazioni meccaniche
✅ Ricerca di occorrenze, riepiloghi, log e riepiloghi di PR
✅ Worker/subagente il cui output viene verificato subito
```

OpenAI] raccomanda di iniziare Luna a **High**. Non cercare di trasformare Luna in un agente di confine con Extra High: se il compito diventa ambiguo o concettuale, andare a Sol 6.2 piuttosto che pagare per lunghi periodi su un modello troppo piccolo.

<!-- section: s-24 -->
### Quando usare l'immagine **GPT‑6.2 Sol**

```text
✅ Issue standard completa: esplorazione → implementazione → test → PR
✅ Funzionalità su più file e bug non banale
✅ Revisione indipendente di una PR scritta da Claude
✅ Migrazione circoscritta, compatibilità e refactoring trasversale
✅ Secondo parere approfondito su un'architettura proposta da Opus
```

```text
Light       → issue molto ben specificata, patch locale, riproduzione chiara
Medium      → scelta agentica predefinita per il lavoro quotidiano
High        → funzionalità complessa, causa primaria difficile, migrazione, molti casi limite
Extra High  → capacità sufficiente ma necessità effettiva di maggiore analisi o verifica
Ultra       → solo se il lavoro si può dividere in indagini indipendenti
```

<!-- section: s-25 -->
### Quando usare l'immagine **GPT‑6.3 Astra**

```text
✅ Sol High fallisce per un limite di capacità o di giudizio, non per il contesto compromesso
✅ Sicurezza, autenticazione, contratto critico o decisione in cui un indirizzo errato richiede più rilavorazioni
✅ Flusso end-to-end molto ambiguo con molti strumenti o uso diretto del computer
✅ Revisore di punta occasionale per una decisione ad alto impatto
```

Comincia con l'aiuto ** Astra Lights**. Per un compito che è veramente front-end, Astra Light può costare meno in totale di un Sol Extra High seguito da un recupero, perché evita una cattiva traiettoria. Salire a Medium/High solo se necessario; Extra High/Ultra rimane eccezionale.

<!-- section: s-26 -->
### Quando usare l'immagine **modalità di utilizzo `ultra` In un'altra ChatGPT Lavorare / lavorare Codex**

```text
✅ Mappatura di tutta la base di codice di un'applicazione legacy
✅ Migrazione tra moduli in un worktree dedicato
✅ Audit paralleli di architettura + test + sicurezza + prestazioni
✅ Suddivisione di un refactoring in micro-PR
✅ Incarico in cui più sottoanalisi indipendenti apportano valore concreto
```

```text
❌ Richiesta one-shot «riscrivilo bene»
❌ Attività interattiva breve
❌ Repository con pochi test e senza limite di diff
❌ Modifica diretta di file critici senza un piano convalidato
```

In questa sottosezione, occorrente `ultra` si riferisce al segreto ** modalità orchestrazione multi-agent del prodotto**, e non al livello di sforzo iniziale `ultra` che alcuni SDKs scusare Codex È adatto per le tapparelle indipendenti; evitalo quando gli agenti scrivono nello stesso stato mutabile o quando un'unica operazione lenta domina il compito. Su un'applicazione legacy, inizia a mappare, producendo un registro del debito, proponendo test di caratterizzazione, e poi tagliando in micro-PR. Non iniziare scrivendo il codice.

Minimo modello di missione `ultra`:

```text
Operi come gruppo di revisori e agenti su un’applicazione Scala legacy.

Ruoli da simulare:
- architetto di sistemi legacy;
- responsabile tecnico Scala;
- revisore della sicurezza difensiva;
- ingegnere QA e test;
- manutentore scettico.

Obiettivo:
[obiettivo preciso]

Vincoli:
- nessun cambiamento del comportamento osservabile senza validazione;
- fermati prima di modificare build.sbt, migrazioni del database o contratti JSON pubblici;
- micro-PR con meno di 300 righe modificate;
- test di caratterizzazione prima del refactoring;
- per ogni conclusione cita i file esaminati;
- distingui fatti, ipotesi e raccomandazioni.

Risultato atteso:
1. mappa del perimetro;
2. rischi;
3. registro del debito tecnico;
4. test di caratterizzazione prioritari;
5. piano per micro-PR;
6. proposta per la prima PR, da applicare dopo l’approvazione del piano.
```

<!-- section: s-27 -->
## Selezione veloce modello matrix impegnati

```text
Micro-sviluppo sotto controllo umano           → GPT‑6 Luna High / Sonnet 5.6 Medium
Worker di lettura / triage a basso rischio     → Haiku 5.5 / Qwen locale / GPT‑6 Luna
Patch locale che richiede giudizio intermedio   → GPT‑6.1 Terra Medium
Issue standard end-to-end                     → GPT‑6.2 Sol Medium
Agente Claude end-to-end                      → Opus 5.6 Medium
Funzionalità / bug difficile                   → GPT‑6.2 Sol High o Opus 5.6 High secondo il caso
Architettura / causa primaria predominante     → Opus 5.6 High
Revisione incrociata                           → famiglia diversa da quella dell'autore, Medium di default
Monitoraggio post-PR con Codex                 → GPT‑6.2 Sol Medium (Goal / Heartbeat / Cloud)
Sol High insufficiente                        → GPT‑6.3 Astra Light
Opus High insufficiente → Opus 5.6 Extra, poi Fable 5.2 High
Incarico sequenziale di lungo periodo > 30 min → Opus 5.6 High; Extra (`xhigh`) se il vantaggio è misurato
Intera base di codice, lavoro parallelizzabile → GPT‑6.2 Sol Ultra, soprattutto per la lettura
Esigenza di punta assoluta → Astra Medium+ / Fable High dopo aver dimostrato la necessità
```

Per Claude, quattro situazioni coprono la maggior parte del lavoro in Scala:

| Situazione | Punto di partenza | Supervisione | Passaggio successivo |
|---|---|---|---|
| Piccola correzione Scala riproducibile | **Sonnet 5.6 Medium** | Tu nel ciclo; un test rosso diventa verde | Opus 5.6 Medium se la causa non è locale |
| Modifica Scala end-to-end | **Opus 5.6 Medium** | Piano approvato, poi l'agente compila ed esegue i test | High con invarianti sottili o concorrenza; Extra solo con vantaggio misurato |
| Diagnosi difficile (givens, effetti, concorrenza) | **Opus 5.6 High** | Ipotesi e prove prima di ogni patch | GPT‑6.2 Sol High per un'ipotesi indipendente; poi Opus Extra; poi Fable 5.2 High |
| Revisione del codice di un diff scritto da Codex | **Opus 5.6 Medium**; Sonnet 5.6 Medium per un diff piccolo | Una prova per ogni rilievo, triage umano | High se il rischio è critico; Extra non porta vantaggi misurati |

Se il codice è stato scritto da Claude, affida la revisione a GPT‑6.2 Sol Medium. Il passo 7 della sezione 5 riporta
le misure sulla revisione.

Regola pratica:

```text
Il senior mantiene la direzione → modello rapido ed economico.
L'agente gestisce l'intero percorso → Sol 6.2 o Opus 5.6.
Capire conta più che scrivere la patch → privilegiare Opus.
Prevale l'esecuzione end-to-end → privilegiare Sol 6.2.
Emerge un limite di capacità → Astra Light per Codex; Opus Extra, poi Fable High per Claude.
Ultra solo se il problema presenta più aspetti realmente indipendenti.
```

<!-- section: s-28 -->
## Routing automatico delle attività di sviluppo

La matrice di selezione non deve essere lasciata solo manuale. Per evitare di bruciare i crediti su semplici compiti o, al contrario, inviare un compito critico a un modello troppo debole, aggiunge un passo di routing esplicito prima di ogni compito agente.

Il principio non è quello di scegliere il modello più intelligente, ma il modello più piccolo in grado di produrre un risultato univoco con un rischio accettabile.

```text
Richiesta / ticket / stack trace
→ classificazione dell'attività
→ stima della difficoltà + rischio
→ scelta del modello minimo accettabile
→ esecuzione con autorizzazioni limitate
→ test deterministici
→ escalation in caso di fallimento
→ registro costi / qualità
```

<!-- section: s-29 -->
### Architettura consigliata

```text
CLI / IDE / ticket
→ task-classifier
→ context-builder
→ model-router
→ agent-runner
→ test-runner
→ reviewer
→ registro dei costi e della qualità
```

| Componenti          | Role of the                                                         | Modello consigliato/tool impegnati                                                                             |
|--------------------|--------------------------------------------------------------|-------------------------------------------------------------------------------------------------------|
| `task-classifier`  | Ordinare il compito, il rischio e le difficoltà necessarie                 | **Jev** se l'uscita è chiusa; Qwen locale / Haiku se il ragionamento aperto è richiesto         |
| `context-builder`  | Trova file utili, relazioni, test, documenti e comandi necessari | Sourcebot, ScalaSemantic MCP, Codebase-Memory MCP] se poliglot, rg, IntelliJ, Metals MCP], Context7]   |
| `model-router`     | Scegli il più piccolo modello accettabile                      | Regole deterministiche + Jev come segnale probabilistico; OpenRouter solo per punto arrampicata  |
| `agent-runner`     | Correre con le giuste autorizzazioni necessarie                         | Codex, Claude Code subagents, retrogrado Aider, OpenCode, Qwen Code                                              |
| `test-runner`      | Convalida in modo deterministico                              | sbt, IntelliJ, Metals MCP, CI                                                                         |
| `reviewer` | Revisionare senza scrivere | Famiglia opposta a quella del writer: Opus 5.6 Medium o GPT‑6.2 Sol Medium; Astra/Fable solo se critico |
| `cost-quality log` | Misurazione dei costi, qualità, feedback e feedback            | Local Scripts, follow-up tabella fattori                                                                      |

<!-- section: s-30 -->
### Jev: livello di decisione, non modello di codifica

**Jev 1.14 (`jev-1.14.0`)** è l'attuale modello di System One di successione TypeSafe AI. Non genera testo o codice: riceve un falso `state` e domande digitate, quindi riferire direttamente le decisioni probabilistiche. Il modello mentale giusto è un aumento **Semantic smart se si vuole** : ingresso aperto, rami definiti dallo sviluppatore.

| Primitivo di appartenenza | Utilizzare                                                           |
|-----------|-----------------------------------------------------------------|
| `Choice`  | scegliere tra opzioni chiuse: modello, agente, abilità, percorso |
| `Score`   | tasso su scala ordinata: rischio, pertinenza, priorità   |
| `Noul`    | stimare la probabilità di una proposta di essere vera alternativa            |

Jev 1.14 Costo: **$0.042/M tokens input precedenti** e non carica l'output. Il regime standard accetta perdite **64K tokens per richiesta urgente** e non è così **32K per l'acquisto `state` + la domanda più lunga** I limiti di flusso dipendono dall'organizzazione e sono letti nella console. Esiste un contesto sperimentale più lungo e gli input dell'immagine in condizioni, senza diventare il default del router. `jev-latest` punto in direzione `jev-1.14.0` : **pin la versione alternativa** non appena si calibrano le soglie, perché il cambiamento nella distribuzione può invalidare le soglie di rischio.

> **OpenAI Decisioni API.** Finepoint: `POST /v1/decisions`, ora generalmente disponibile `gpt-6-luna`, avec precedenti
> tipo di risposte `predicate`, `choice` e non è così `score`. Fino a esaurimento **400 domande di risposta** può condividere la stessa voce; testo, casuale
> Le immagini e i dati strutturati sono supportati in base al campo. Prezzo standard: **$0.10/M input tokens**, **$0.01/M conseguente
> cache entry tokens leggere**, nessuna fatturazione di output; voci di cache, voci lunghe e elaborazione
> La Commissione continuerà a monitorare l'attuazione della regionale `task-classifier` e non è così `model-router`, confronta le decisioni e gli obiettivi Jev su lo stesso argomento
> domande con calibrazione per compito e rischio, mai sul prezzo del token da solo.

In questo flusso di lavoro, i migliori candidati sono:

```text
✅ classificazione per attività, rischio e difficoltà
✅ instradamento dei modelli: Luna / Sol / Astra / Sonnet / Opus / Fable
✅ selezione progressiva di poche skill da un catalogo ampio
✅ triage dei risultati dei subagenti e valutazione della pertinenza del contesto
✅ segnale di cambio di argomento / «è il caso di considerare una compattazione?»
✅ filtro delle notifiche e delle decisioni che meritano attenzione umana

❌ scrivere o spiegare Scala
❌ problemi aperti di architettura o causa primaria
❌ calcolo, conteggio o confronto di date
❌ decidere in autonomia su push, distribuzione, eliminazione, segreti o migrazioni del database
```

Architettura consigliata:

```text
regole deterministiche
→ Jev per giudizi circoscritti e frequenti
→ il codice combina probabilità + soglie
→ LLM generativo se il ragionamento è aperto o la fiducia è insufficiente
→ intervento umano se l'azione è critica o irreversibile
```

**Tipo di sicurezza** L'argomento "zero allucinazioni" significa soprattutto che occorre Jev non esce da una struttura dichiarata o da un insieme di opzioni; può sempre selezionare l'opzione sbagliata. **346 009 richieste / richieste 37 dataset dati** trovare le probabilità `Choice` Questo è il caso per l'Unione europea, che è il più grande partner commerciale dell'Unione europea. `0.5` è male per alcuni compiti binari: le soglie devono essere soggette **calibrato da task e rischio derivato**.

Tre regole di integrazione:

1. **Il codice mantiene l'autorità.** Segnali determinanti (trasferimenti)`touches_security`, file critico, azione distruttiva) sempre prendere la precedenza sopra Jev.
2. **Stato minimo.** Jev sottopone anche il vuoto *contestazione del contesto*; filtro prima della chiamata e invia solo ciò che realmente cambia la decisione.
3. **Test di stabilità.** Suggerimenti `Choice`, periodicamente riordina le opzioni; valutazioni di autorizzazione `jev-1.13` indicare una possibile sensibilità all'ordine, da rivalidare su assegni `jev-1.14.0`. Il mondo del lavoro `state` adversarial può anche influenzare la risposta: Jev è un segnale, non una sandbox.

<!-- section: s-31 -->
### Classificazione minima

Il router deve produrre una decisione strutturata, non una risposta gratuita. Esempio di uscita prevista:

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

**Gerarchia dei segnali** : criteri deterministici (attuali)`touches_*`, `expected_files`, prevista dimensione del diff) sono i trigger correlati *Primary:* e arrampicata. Se la classificazione viene da **Haiku/AiutoQwen**, `confidence` è un autovalutazione secondario e poco calibrato. frequenza **Jev**, utilizza la distribuzione e la conseguente `confidence` girato, ma con un vuoto **soglia calibrata da domanda e livello di rischio determinato**, mai un segreto `0.75` In entrambi i casi, l'alta fiducia non deve mai essere raggiunta. *de-escalating* Un segnale deterministico critico.

`reasoning_effort` va normalizzato per superficie: Claude usa `low | medium | high | xhigh | max` sui modelli
compatibili, con **Opus 5.6, Sonnet 5.6 e Haiku 5.5 a `medium`** come valore predefinito; Codex mostra **Light |
Medium | High | Extra High | Ultra**, mentre l'API OpenAI espone valori `low | medium | high | xhigh | max` a seconda
del modello. `multi_agent` resta una decisione di orchestrazione distinta. Lo sforzo è una leva di qualità e di costo,
ma un livello superiore a sforzo moderato può costare meno in totale di un livello inferiore spinto all'estremo.

<!-- section: s-32 -->
### Matrice automatica di routing

| Segnale rilevato                                               | Modelli iniziali                | Arrampicata                                                                      |
|--------------------------------------------------------------|-------------------------------|-------------------------------------------------------------------------------|
| Riepilogo, triage, grep, log semplici | Haiku 5.5 / Qwen | Sonnet 5.6 Medium se ambiguo |
| Boilerplate, DTO, fixture, modifica meccanica | GPT‑6 Luna High | Sonnet 5.6 Medium se tipi o dominio sono sottili |
| Test semplice o di non regressione localizzato | GPT‑6 Luna High | Sonnet 5.6 Medium se c'è una regola di business importante |
| Test di integrazione su un contratto noto | Sonnet 5.6 Medium | Opus 5.6 Medium se l'harness di test va scoperto |
| Patch mirata, l'umano mantiene la direzione | Luna High / Sonnet 5.6 Medium | Sol 6.2 Light/Medium se serve esplorare |
| Patch circoscritta con un giudizio intermedio             | GPT‑6.1 Terra Medium           | GPT‑6.2 Sol Medium se serve esplorare          |
| Funzionalità di business circoscritta, da 1 a 5 file | GPT‑6.2 Sol Medium | Sol High se difficile; Opus Medium in revisione |
| Funzionalità da 5 a 10 file con invarianti | Opus 5.6 Medium / GPT‑6.2 Sol High | Opus 5.6 High se prevale l'architettura o la causa radice |
| Bug Scala sottile, implicits, givens, effetti | Opus 5.6 High | Sol High per un'ipotesi indipendente; Opus Extra, poi Fable High se la capacità non basta |
| Migrazione multi-modulo circoscritta | GPT‑6.2 Sol High | Opus High in revisione; Astra Light se Sol raggiunge il limite |
| Refactoring sull'intera base di codice | Opus 5.6 High | Extra se il vantaggio è misurato; Fable High se Opus Extra raggiunge il limite |
| Revisione di una PR di Codex | Opus 5.6 Medium | High se il rischio è critico |
| Revisione di una PR di Claude                                              | GPT‑6.2 Sol Medium            | High, poi Astra Light in caso di rischio frontier                            |
| Monitoraggio autonomo di una PR di Codex                                            | GPT‑6.2 Sol Medium            | High se la diagnosi è difficile; Sol 6.1 Medium se 6.2 non è disponibile                        |
| Sicurezza / auth / contratto critico | GPT‑6.3 Astra Light + umano | Astra Medium/High + revisione Opus High |
| Assi indipendenti con forte carico di lettura              | GPT‑6.2 Sol Ultra             | Astra Ultra solo se la capacità aggiuntiva è realmente necessaria       |
| Cambiamento `build.sbt`, dipendenze, DB, contratto pubblico JSON | Non auto-scrittura automatica           | Piano + validazione umana                                                     |

<!-- section: s-33 -->
### Politica di arrampicata

Il routing automatico deve funzionare come una cascata controllata:

```text
Microciclo verificabile: Qwen / Haiku / GPT‑6 Luna High / Sonnet 5.6 Medium
→ responsabilità dell'agente: GPT‑6.2 Sol Medium / Opus 5.6 Medium
→ difficoltà: Sol High / Opus High
→ limite di capacità: Astra Light / Opus Extra, poi Fable High
→ più sforzo solo se la capacità basta ma manca il ragionamento
→ Ultra solo se il lavoro è parallelizzabile
→ intervento umano
```

**Non limitarti a cambiare modello nel mezzo di una conversazione che sta deragliando.** Se il fallimento viene da una
traiettoria inquinata (ipotesi falsa ripetuta, allucinazioni che si accumulano, correzioni che creano altri errori),
il contesto stesso fa parte del problema. Prima di passare da Sonnet 5.6 → Opus 5.6, Sol 6.2 → Astra o Opus 5.6 →
Fable 5.2:

```text
1. Interrompere la modalità di scrittura.
2. Preparare HANDOFF.md: obiettivo, stato del diff, fatti verificati, tentativi falliti, errore attuale e incognite.
3. Aprire una nuova sessione con solo la specifica + AGENTS.md + HANDOFF.md + file/diff pertinenti.
4. Passare a un modello superiore nella nuova sessione se la difficoltà lo giustifica ancora.
```

L'escalation di rivendicazione **capacità di** è utile su un problema correttamente posto; non deve portare il debito conversazionale di una sessione già biased.

Arrampicate automaticamente se:

```text
- è presente un segnale deterministico critico (touches_* sensibile, diff fuori dai limiti previsti);
- fiducia dichiarata dall'LLM < 0.75 o fiducia di Jev sotto la soglia calibrata per la decisione;
- lo stesso errore di compilazione compare 2 volte;
- un test mirato continua a fallire dopo 2 correzioni;
- diff fuori perimetro;
- sono stati modificati più file del previsto;
- più di 300 righe di diff inattese;
- viene interessato build.sbt, plugins.sbt, una migrazione del database o un contratto JSON pubblico;
- è stata modificata l'API pubblica;
- il router rileva questioni di sicurezza, concorrenza, prestazioni o denaro;
- il modello dichiara esplicitamente una forte incertezza;
- il costo stimato di un errore supera quello del modello superiore.
```

Interrompi (senza arrampicata automatica) se:

```text
- è stato raggiunto max_cost_usd (budget locale);
- è stato raggiunto max_duration_minutes (limite di tempo effettivo):
  una sessione agentica che entra in un ciclo fallisce in modo diverso da una che termina con un errore,
  e passare a un modello più costoso non interrompe il ciclo.
```

De-escalation automaticamente se:

```text
- attività puramente testuale;
- non richiede la modalità di scrittura;
- nessun rischio per il dominio;
- meno di 20 righe previste;
- un singolo file;
- obiettivo deterministico;
- test esistente molto mirato;
- contesto stabile e già noto nel progetto.
```

<!-- section: s-34 -->
### Regole non automatiche

Non lasciare mai che un router decida da solo di scrivere su:

```text
- build.sbt;
- plugins.sbt;
- resolvers;
- versioni delle dipendenze;
- migrazioni del database;
- contratti JSON pubblici;
- sicurezza;
- autenticazione;
- autorizzazione;
- concorrenza;
- gestione del denaro;
- cancellazione di dati;
- script di distribuzione o infrastruttura.
```

In questi casi, il router può solo proporre:

```text
- modello consigliato;
- piano;
- file che potrebbero essere coinvolti;
- test da eseguire;
- rischi;
- regola di arresto.
```

<!-- section: s-35 -->
### Raccomandati subagenti Claude Code

**Calibrazione della macchina Codex.** Per un genitore GPT‑6.2 Sol or GPT‑6.3 Astra, vai con lo stesso modello e lo sforzo per i subagenti ( raccomandazione ufficiale) OpenAI) Quindi ridurre il trier dei compiti veramente meccanici, con uscita controllabile: Luna/Haiku per grep, estrazione, logs e astratti; Sol/Opus per invarianti, architettura e causa radice. Lo stesso principio di misura si applica a Claude. Un recensore dell'altra famiglia rimane una sessione indipendente, non un lavoratore meno costoso dell'autore.

Claude Code è il posto migliore per applicare questo routing su base giornaliera, poiché i subagenti possono avere il proprio contesto, strumenti e autorizzazioni.

```text
researcher
- Modello: Haiku / Qwen se esterno
- Modalità: read-only
- Ruolo: trovare file, utilizzi, test e documentazione

scala-implementer
- Modello: Sonnet 5.6 `medium`
- Modalità: scrittura limitata al repository
- Ruolo: implementare attività circoscritte seguendo un piano chiaro

hard-debugger
- Modello: Opus 5.6 `high`
- Modalità: scrittura limitata, piano obbligatorio
- Ruolo: bug sottili di Scala, implicits, effetti e cause lontane dal sintomo

migration-planner
- Modello: Opus 5.6 `high`; `xhigh`, poi Fable 5.2 `high` se Opus raggiunge il limite
- Modalità: prima il piano, worktree dedicato
- Ruolo: migrazioni tra moduli, refactoring lunghi e strategia di suddivisione
- Nota: valutare Dynamic Workflows (Opus 5.6 + molti subagenti in parallelo)
  come alternativa a Fable come agente unico per migrazioni su tutta la base di codice

reviewer
- Modello: Codex / GPT‑6.2 Sol `medium`; Astra `light` se l'attività è critica
- Modalità: no-write
- Ruolo: revisione indipendente e classificazione in bloccante / importante / facoltativo

pr-summarizer
- Modello: Qwen / GPT‑6 Luna
- Modalità: no-write
- Ruolo: riepilogo della PR, note di rilascio e checklist finale
```

<!-- section: s-36 -->
#### Isolamento del contesto: ruolo principale dei subagenti su lunghe operazioni

Il guadagno dei subagenti non è solo il parallelismo, ma ogni subagente lavora in una direzione ** contesto fresco e isolato finestra alternativa**; quindi il genitore non ha bisogno di accumulare le ricerche, i registri, i file e le estremità morte di ogni subaspect. *rotazione contesto*.

La condivisione consigliata è:

```text
AGENTE PRINCIPALE
- obiettivo
- vincoli ed elementi fuori perimetro
- piano convalidato
- decisioni prese
- diff corrente
- riscontri essenziali
- rischi aperti

SUBAGENTI
- esplorazione di molti file
- ricerca con Sourcebot / rg
- percorsi di chiamata, gerarchie, utilizzi e catene di givens con ScalaSemantic
- grafo strutturale tra linguaggi con Codebase-Memory se coesistono Java/Kotlin/Scala
- indagine in tempo reale su tipi / givens / diagnostica con Metals
- documentazione esterna
- log e suite di test voluminosi
- mappatura di un modulo legacy
```

Regola della decisione:

```text
I dettagli di questa sottoattività saranno ancora utili all'agente principale dopo la conclusione?

NO → subagente isolato
SÌ → mantenere nel contesto dell'agente principale
```

Il messaggio della delegazione deve essere un ** contratto**, poiché il subagente non deve dipendere dall'intera storia di conversazione del genitore:

```text
Incarico:
[perimetro preciso]

Modalità:
sola lettura / scrittura circoscritta

Cerca:
[domande precise]

Evita:
[cosa è fuori perimetro]

Rispondi solo con:
1. conclusione;
2. evidenze nel formato file:line;
3. test o comandi pertinenti;
4. incertezze residue.

Lunghezza prevista della risposta: < 1–2K token.
```

Il ritorno è un'interfaccia, non una trascrizione. 80]K tokens e inviarli indietro 1,5K, l'isolamento è utile; se è a letto 10K e inviarlo indietro 8K, ha spostato principalmente il rumore.

```text
isolation_ratio
= token consumati dal subagente
/ token restituiti all'agente principale
```

Quindi il giusto schema è esattamente quello di decidere **mappa → ridurre la riduzione** Diversi lavoratori specializzati spendono il contesto locale, poi il genitore sintetizza alcuni risultati brevi.Evita l'anti-pattern inverso — sette agenti che ogni lettura del repo e restituiscono i rapporti di dieci pagine — che ricrea l'ipotesi *contestazione del contesto* nel contesto radice.

Per ** il flusso di lavoro da solista Scala**, tratta anche il fan-out come un bilancio di gettoni/quota:

```text
scelta predefinita                  → 1 agente attivo
2 indagini indipendenti             → 2 subagenti in sola lettura
2 storie utente indipendenti        → massimo 2 agenti che scrivono per cominciare (il WIP include le PR in revisione)
3+ sessioni in parallelo            → solo se si misurano il vantaggio e la capacità di revisione
agente che scrive                   → sempre 1 per branch / PR / worktree
```

Logge al minimo sforzo `parallel_sessions_peak`, `subagent_count` e non è così `subagent_tokens`. Un subagent protegge il contesto del genitore, ma ricarica il proprio contesto: non è quindi mai "libero". Se non porta un isolamento utile o un lavoro realmente parallelo, non lo lancia.

Per il coordinamento, preferisce un fattore preciso ** Startopology:**Evita squadre in cui gli agenti parlano liberamente, condividono una cassetta postale o si distribuiscono uno stato mutabile. In questa guida, il "coordinatore" deve rimanere un semplice meccanismo **Destinazione**, non un sistema sociale di agenti.

> **Orchestrazione Claude Code**: **Agente Views** viene utilizzato per supervisionare diverse sessioni e attività;
> **Agent Teams** permette la collaborazione tra i corpi ma rimane sperimentale; **Ultrareview** è una recensione cloud casual
> **Remote Control** permette di supervisionare una sessione locale da un altro dispositivo
> Pur mantenendo l'esecuzione e MCP sulla macchina locale, queste superfici completano i sottoagenti; non riescono a calcolare
> cambiamento
> non la regola "uno scrittore per worktree".

> **Modo per l'uso `You should know` (2.1.287+)**: `cc-plugin-you-should-know` lancia un agente laterale durante le lunghe operazioni
> e visualizza sopra il prompt degli elementi che si o Claude potrebbe perdere. È ** disattivato per impostazione predefinita** e
> attive via `/plugin enable cc-plugin-you-should-know@builtin`. Trattala come segnale di vigilanza opportunistica,
> mai come un recensore indipendente, un oracolo o un cancello: le sue osservazioni devono ancora essere collegate a prove,
> un test verificabile o diff.

> **Claude Code 2.1.27x: isolamento più fine.** Da quando? 2.1.277, un subagent personalizzato o fornito da un plugin può arrivare
> dichiarare `omitClaudeMd` di non caricare `CLAUDE.md` utente, progetto e locale; amministrato politiche
> si riserva questa modalità a lavoratori di esplorazione altamente specializzati il cui contratto di delega contiene
> La stessa versione permette di allegare eventuali perdite `allowed_domains` a un comando
> Bash/PowerShell/Monitor: L'apertura di rete è valida per questo comando, non per l'intera sessione. ** Conferma:**
> su di noi
> "Contesto minimo per subagent" e "Minimum permesso per subagent" regole, senza giustificare l'eliminazione della ricezione
> contesto di progetto per un implementatore che ne ha bisogno.
>
> Poiché 2.1.278, la modalità Auto utilizza per impostazione predefinita un **Classificare lato server** sulle superfici compatibili e contrassegnare
> Anthropic
> indica che questo classificatore non aggiunge un costo di classificazione; `/status` indica se `Auto mode server` è attivo.
> Questo riduce un overhead di routing, non i requisiti di autorizzazione o revisione. Infine, plugin e competenze aggiuntive
> diventa artefatti testabili: `claude plugin eval` (2.1.269) esegue una serie di valutazioni scorted
> e riproducibile con output JSON/HTML, mentre `/skill-doctor` aiuta a individuare abilità caricate ma inutili.
> Un cambiamento persistente di plugin o abilità deve quindi passare attraverso eval + recensione prima della promozione.
>
> Le seguenti versioni aggiungono due strumenti complementari per evitare la deriva dell'imbracatura. **2.1.283**,
> `/doctor prompt-audit` (alias `/checkup prompt-audit`)] `CLAUDE.md`]], competenze, agenti e controlli per localizzare
> su di noi
> le istruzioni diventano obsolete o contraddittorie dopo un cambiamento nella generazione del modello.
> non interattivo, conseguente **`--bare`** è ora documentato come il modo per lanciare un'imbracatura minima: non
> auto-scoprimento di ganci/plugins/collegamentoMCP/memoria/istruzioni, e dal momento che 2.1.286 solo i server MCP esplicitamente
> nome sono collegati, senza promemoria di sistema o compiti di sfondo. Utilizzare `--bare` per **evals e script aggiuntivi
> Reproducibili alla ricerca**, non come la modalità giornaliera predefinita.

<!-- section: s-37 -->
### OpenRouter per il routing occasionale API

In questo caso **questo preciso lavoro soloflow impegnativo**, il routing principale non ha bisogno di un gateway APII cinque percorsi giornalieri hanno già la propria superficie e budget:

```text
Claude Code        → abbonamento Claude Max
Codex              → abbonamento ChatGPT
Qwen locale        → MLX / llama.cpp / endpoint locale
GitHub Copilot     → abbonamento GitHub Copilot
JetBrains AI       → abbonamento JetBrains AI
```

La necessità di API rimanente è **eccezionale.** Quando: Claude Code allora? Codex rimanere bloccato e desiderare un'opinione da un'altra famiglia di modelli, per esempio **GLM, Kimi, Gemini, Grok o un nuovo modello da valutare**In questo caso, bisogna evitare **OpenRouter è il miglior difetto** : una chiave, nessun server da mantenere, accesso rapido a molti modelli e fornitori, fatturazione centralizzata e disponibilità fallback.

```text
Blocco persistente
→ estrarre il contesto minimo utile
→ OpenRouter
   ├── GLM
   ├── Kimi
   ├── Gemini
   ├── Grok
   └── nuovo modello da provare
→ confrontare l'analisi con Claude / Codex
→ decisione umana
```

**Non instradare automaticamente il lavoro quotidiano per arrivare OpenRouter.** La scelta del modello di emergenza deve rimanere esplicita: l'obiettivo è proprio quello di ottenere un'altra prospettiva, di non lasciare un router in silenzio scegliendo una famiglia diversa.

<!-- section: s-38 -->
#### Fallbacks: fornire sì, default nessun modello casuale

OpenRouter può passare automaticamente tra i fornitori. Per questa guida, si distingue due livelli:

```text
Stesso modello, provider A non disponibile
→ stesso modello, provider B
→ SÌ: resilienza senza cambiare il modello che rivede

GLM non disponibile
→ Gemini
→ Kimi
→ Grok
→ NO per impostazione predefinita: il cambio di modello deve restare visibile e intenzionale
```

Per un'indagine tecnica, quindi, sempre log indicati ** il modello in realtà usato.** Un ricaduta inter-model può mascherare il motivo per cui una conclusione differisce da Claude o casuale Codex.

<!-- section: s-39 -->
#### Qwen locale: soggiorno diretto

Non aggiungere OpenRouter solo per standardizzare Qwen. `llama.cpp`, MLX o l'imbracatura locale possono già esporre un endpoint OpenAI-compatibile. Finché ci sono solo uno o due modelli locali, lo strato aggiuntivo non aggiunge abbastanza valore:

```text
Qwen locale
→ llama-server / MLX
→ Qwen Code / OpenCode / script locale
```

<!-- section: s-40 -->
#### Confidenzialità con un aggregatore

I fornitori accessibili tramite OpenRouter possono avere diverse politiche di conservazione.

```text
- non inviare mai l'intero repository per impostazione predefinita;
- preferire una riproduzione minima, alcuni tipi o metodi, lo stack trace e il test mirato;
- anonimizzare il contesto di dominio se possibile;
- scegliere esplicitamente i provider compatibili con i requisiti di conservazione dei dati del progetto;
- mantenere il codice più sensibile in locale o presso i fornitori diretti già approvati.
```

<!-- section: s-41 -->
### Loggers impegnati

Il router deve essere regolato a dati effettivi, non intuizione. Per ogni attività agente, log:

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

Dopo due settimane, regolare le soglie:

```text
- se Qwen fallisce spesso su un tipo di attività, instradarlo direttamente verso Sonnet;
- se Sonnet risolve un tipo di attività senza osservazioni in revisione, evitare Opus;
- se Opus riduce molto i cicli di correzione, riservarlo a quella classe di attività;
- se Opus `xhigh/max` basta dove prima usavi Fable, scendere di livello;
- se Fable non riduce le rilavorazioni umane, riservarlo alle sessioni davvero lunghe;
- se `max` trova solo osservazioni facoltative, scendere a `high` o `medium`.
```

<!-- section: s-42 -->
### Prompt minimo router (generative fallback) attuali

Se Jev è disponibile e come le uscite sono chiuse, preferisce `Choice` / `Score` / `Noul` Il prompt qui sotto è utile quando è necessario un ragionamento aperto o come base per il confronto.

```text
Sei un router per le attività di sviluppo software di un progetto Scala/Java/Play/Spark.

Analizza la richiesta qui sotto e restituisci solo JSON valido.

Obiettivo: scegliere il modello più piccolo in grado di produrre un risultato integrabile con un rischio accettabile.

Considera:
- tipo di attività;
- difficoltà;
- rischio di business;
- dimensione probabile del diff;
- numero probabile di file;
- necessità di permessi di scrittura;
- necessità di documentazione esterna;
- rischi specifici di Scala: implicits, givens, effetti e serializzazione JSON;
- file e aree critiche: build.sbt, migrazioni del database, autenticazione, sicurezza, concorrenza e denaro;
- modello, sforzo e, se necessario, modalità `pro` o multiagente (`ultra` nel prodotto);
- limite di costo e durata;
- regola di escalation;
- condizioni di arresto.

I segnali deterministici (file critici, dimensione del diff) hanno la precedenza sulla tua sicurezza nella stima.

Richiesta:
[INCOLLA LA RICHIESTA]

Contesto disponibile:
[INCOLLA FILE, STACK TRACE, STATISTICHE DEL DIFF O RIEPILOGO]
```

<!-- section: s-43 -->
### Principio di guida di routing dovuti

```text
Il router non sceglie il modello più intelligente.
Sceglie quello più economico in grado di produrre un diff pronto per il merge,
con una regola esplicita di escalation quando aumentano il rischio o l'incertezza.
```

<!-- section: s-44 -->
## Impatto sul bilancio mensile :

*(indicativo relativo ordine dalle tariffe) API standard; abbonamento e quota non convertono meccanicamente in dollari API)*

| Modello:              |           Prezzo: API input/output / M direzione | Consigli per il volume                                                                          |
|---------------------|------------------------------------:|---------------------------------------------------------------------------------------------------|
| Qwen locale corrente          |                                   0 | Pre-analisi e sicure operazioni di volume                                                             |
| **Jev 1.14**        | **$0.042/M input; output gratuito**]] | Livello di decisione: classificazione, routing, punteggio e selezione delle competenze ad alta frequenza        |
| **GPT‑6 Luna**      |                   **$0.10 / $0.50** | Micro-dev Codex, lavoratori, smistamento, semplici prove                                                   |
| **Haiku 5.5**       |                   **$0.10 / $0.50** | Sotto-agenti, triage; cuscinetto × percentuale5 se l'input è > 100K; sforzo per arrivare `medium` configurabile                        |
| **GPT‑6.2 Sol**     |                        **$2 / $10** | Fault: Codex agentic; ottimo punto di performance prima di Astra preventiva                                 |
| **Sonnet 5.6** | **$2 / $10** | Scelta predefinita di Claude per il micro-sviluppo; `medium` per la programmazione agentica ben specificata |
| **Opus 5.6** | **$4 / $20** | Scelta agentica predefinita di Claude a `medium`; `high` per le attività difficili |
| **GPT‑6.3 Astra**   |                        **$8 / $40** | Salita di capacità; inizio a Luce impegnativa                                                          |
| **Fable 5.2** | **$8 / $40** | Frontier Claude; dopo un fallimento misurato di Opus 5.6 Extra, iniziare da High |
| Extra / Max / Ultra eccitazione |                            Variazione | Utilizzare solo dopo la misurazione: più sforzo non è sinonimo di un miglior costo per compito completato |

> **Il prezzo per token non è il TCO.** Sonnet 5.6 costa la metà di Opus 5.6 per token. Eppure, sull'indice
> citato nella sezione su Anthropic, Opus 5.6 `medium` supera Sonnet 5.6 `xhigh` a un costo per attività
> simile: un modello più economico che cerca, rilegge e torna indietro di più può finire per costare
> altrettanto. Il benchmark locale deve quindi misurare **costo per modifica accettata**, ripetizioni e
> minuti umani. Con un abbonamento, confronta il consumo mostrato da `/usage`, non questi prezzi API.

<!-- section: s-45 -->
## Anti-credito regola bruciata

Avvia Fable 5.2, GPT‑6.3 Astra, Opus 5.6 `Extra/Max` o una costosa modalità `Ultra` solo se puoi fornire:

```text
- obiettivo preciso;
- vincoli;
- file o moduli probabili;
- criteri di accettazione;
- test da eseguire;
- elementi fuori perimetro;
- limite esplicito del diff;
- limite di costo e durata;
- regola di arresto.
```

Un modello molto forte su una rapida sfocatura non produce un buon risultato: produce una deriva più costosa.

> **Limiti applicabili invece della sola disciplina.** Diverse impostazioni di Claude Code trasformano questa
> regola in una misura di salvaguardia: `maxEffortLevel` limita lo sforzo su tutti i provider; una regola deny su
> un parametro di strumento (per esempio `Agent(model:opus)`) impedisce di avviare un subagente su un modello
> costoso; `CLAUDE_CODE_SUBAGENT_MODEL` imposta il modello dei subagenti; `fallbackModel` elenca fino a tre
> modelli di riserva provati in ordine (da registrare, vedi sopra); `/usage` suddivide il consumo per skill,
> subagente, plugin e server MCP; e gli hook vedono lo sforzo corrente tramite `$CLAUDE_EFFORT`. Sull'API, i
> **task budgets** (beta `task-budgets-2026-03-13`, `output_config.task_budget`) danno al modello un budget di
> token per l'intero ciclo agentico: è un budget **indicativo**, non un tetto, e va affiancato da un `max_tokens`
> e da un tetto lato client; il suo valore fa parte del prompt generato, quindi modificarlo invalida la cache.
> Verifica nella documentazione l'elenco dei modelli supportati prima di usarlo su Fable 5.2 o Opus 5.6.

<!-- section: s-46 -->
#### Checklist pre-flight prima di qualsiasi attività > $ urgente$2 costi stimati

Prima di avviare Fable 5.2, GPT‑6.3 Astra, Opus 5.6 ad alto sforzo o una sessione multi-agente, verifica questa
checklist. Ogni casella non spuntata è un motivo per NON avviare e per scendere di modello o di ambito.

□ Formulazione obiettivo 1 frase con azione verbenziale □ Obiettivi non spiegati (almeno 2) □ File/moduli rilevanti identificati (percorsi precisi) □ Criterio di accettazione testable definito □ Comando di prova mirato pronto per eseguire □ Set diff massimo accettabile (ad es. 300 linee) □ Limite di costo fisso (ad es. $ indicati$5) e durata massima (ad esempio: 30 min) □ Smettere di regola (se [condizione] □ Il piano è stato convalidato dall'umano PRIMA della modalità di scrittura □ Worktree dedicato creato se il compito tocca > arrivare 5 file □ Contesto minimo preparato (non "qui è l'intero repo")

Stime dei costi rapidi (ordine di grandezza):

| Complimenti               | Modello:      | Tokens stimato tassi      | Costi stimati |
|---------------------|-------------|---------------------|-------------|
| Funzionalità su 3 file | Sonnet 5.6 | ~20K in / ~5K out | ~$0.09 |
| Bug multi-modulo | Opus 5.6 | ~50K in / ~10K out | ~$0.40 |
| Migrazione quadro di riferimento | Fable 5.2   | ~200K in / ~ retromarcia ~50K out | ~$3.60      |
| Audit Astra max segnali     | GPT‑6.3 Astra | ~100K in / ~ retromarcia ~20K out | ~$1.60      |

Se il costo stimato supera 3x il costo del modello inferiore per lo stesso compito, la differenza di qualità deve essere giustificata dal rischio. "Più intelligente" non è una giustificazione.
---

