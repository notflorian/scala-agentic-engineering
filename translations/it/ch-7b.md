<!-- section: chapter -->
# 7B. Tipizzazione forte degli input e degli output degli LLMs

L'output di un LLM è un inaffidabile `String`. Il confine tra "testo modello" e "valore dominante" deve essere un decodificatore digitato che fallisce esplicitamente - mai un'analisi ottimistica.

<!-- section: s-1 -->
## Il modello di addestramento ADT + Circe

Prendere la classificazione della gravità della recensione Codex (sezione 5, passo 6) :

```scala
import io.circe.*
import io.circe.generic.semiauto.*

enum Severity:
  case Blocking, RegressionRisk, Style, OutOfScope

object Severity:
  given Decoder[Severity] = Decoder.decodeString.emap {
    case "BLOCKING"        => Right(Severity.Blocking)
    case "REGRESSION_RISK" => Right(Severity.RegressionRisk)
    case "STYLE"           => Right(Severity.Style)
    case "OUT_OF_SCOPE"    => Right(Severity.OutOfScope)
    case other             => Left(s"Sévérité inconnue : $other") // échec explicite, pas de fallback silencieux
  }

final case class Finding(severity: Severity, file: String, message: String)
final case class ReviewResult(findings: List[Finding], summary: String)

object ReviewResult:
  given Decoder[Finding]      = deriveDecoder
  given Decoder[ReviewResult] = deriveDecoder
```

Tre regole non negoziabili, echoing sezione carrello 7:

* Mai. `Map[String, Any]` a "andare più veloce": se lo schema cambia, si desidera un errore di decodifica, non un determinato `NullPointerException` tre strati più avanti;
* il [`enum` + `emap` piuttosto che un `String`: il compilatore costringe la completezza `match` a valle;
* il decoder non ha valore sconosciuto — un LLM] che invents `"CRITICAL"` deve causare il fallimento della pipeline, non essere silenziosamente classificato opzionale.

<!-- section: s-2 -->
## Schema del modello della forza: tool_use e output strutturati

La decodifica tipod cattura le uscite malformate; ancora meglio è renderle rare forzando il diagramma lato interferenza API:

* **Anthropic**. Dichiara uno strumento con `input_schema` (JSON Schema). Sui modelli che supportano la scelta
  forzata dello strumento, `tool_choice: {"type": "any"}` impone una chiamata a uno strumento e
  `tool_choice: {"type": "tool", "name": "report_review"}` impone una chiamata a `report_review`. Su **Fable 5.2,
  Opus 5.6/5.5 e Sonnet 5.6/5.5**, entrambe le forme restituiscono un errore HTTP 400. Usa
  `tool_choice: {"type": "auto"}`, un'istruzione esplicita («chiama `report_review` prima di concludere») e uno
  schema rigoroso. Anche con questa istruzione, il modello può rispondere senza chiamare lo strumento. Su
  Opus 5.6 e Sonnet 5.6, evita `nullable` nello schema e gestisci prima gli errori di schema, segnalati da
  `stop_reason: "schema_enforcement_failed"` in una risposta HTTP 200 o, su Bedrock, da un errore HTTP 400
  nelle richieste senza streaming o da un evento `error` durante lo streaming. In tutti i casi, decodifica
  gli argomenti in `ReviewResult` solo se la risposta si conclude correttamente con `stop_reason: "tool_use"`
  e contiene un blocco `tool_use` completo chiamato `report_review`. Se manca la chiamata, viene chiamato un
  altro strumento, la risposta è incompleta o lo schema non è rispettato, scarta il risultato senza
  decodificare gli argomenti né eseguire la chiamata.
* **OpenAI** : nel vuoto **Risposta API**, il formato strutturato è dichiarato via casuale `text.format` con la forza `type: "json_schema"` e non è così `strict: true` ; `response_format` Lo schema forza una risposta completa normalmente, ma il cliente deve ancora trattare esplicitamente con rifiuto, risposta incompleta, errore verifica API e invarianti nelle compravendite non espressi in JSON Schema.
* **Jev** Per una decisione chiusa, le opzioni fanno parte dell'interfaccia del modello e la risposta fornisce una risposta diretta al problema. **distribuzione delle probabilità** Per produrre testo, una spiegazione o una struttura aperta, tenere un vuoto LLM generative + decodifica digitata.

```scala
import io.circe.Json
import io.circe.syntax.*

// Le schéma est dérivable automatiquement (zio-schema, ou tapir SchemaType → JSON Schema),
// mais le maintenir à la main reste lisible pour un petit contrat :
val reviewToolSchema: Json = Json.obj(
  "type" -> "object".asJson,
  "properties" -> Json.obj(
    "findings" -> Json.obj(
      "type"  -> "array".asJson,
      "items" -> Json.obj(
        "type" -> "object".asJson,
        "properties" -> Json.obj(
          "severity" -> Json.obj(
            "type" -> "string".asJson,
            "enum" -> List("BLOCKING", "REGRESSION_RISK", "STYLE", "OUT_OF_SCOPE").asJson
          ),
          "file"    -> Json.obj("type" -> "string".asJson),
          "message" -> Json.obj("type" -> "string".asJson)
        ),
        "required" -> List("severity", "file", "message").asJson
      )
    ),
    "summary" -> Json.obj("type" -> "string".asJson)
  ),
  "required" -> List("findings", "summary").asJson
)
```

> **Validazione aggiuntiva** : per i contratti più ricchi, `zio-schema` (o) `io.circe.schema`) permette di intervenire
> derivare dal JSON Schema della situazione Scala tipo — un'unica fonte di verità, l'unico `case class`, invece di uno schema elettrico
> Mano tenuto dal codice.

