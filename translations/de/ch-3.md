<!-- section: chapter -->
# 3. Modellauswahl und Routing

<!-- section: s-1 -->
## Einfache Regel

```text
Qwen / Haiku bereiten vor und filtern.
Kleine Entwicklungsaufgaben unter enger menschlicher Kontrolle → GPT‑6 Luna High oder Sonnet 5.6 Medium.
Durchgängige agentenbasierte Entwicklung → GPT‑6.2 Sol Medium oder Opus 5.6 Medium.
Schwieriges Debugging / anspruchsvolle Architektur → Opus 5.6 High oder GPT‑6.2 Sol High.
Nachgewiesene Leistungsgrenze → GPT‑6.3 Astra Light bei Codex; Opus 5.6 Extra bei Claude, danach Fable 5.2 High, wenn die Evals weiterhin scheitern.
Nur ein implementierender Agent pro Worktree.
Die andere Modellfamilie prüft oder hinterfragt das Ergebnis, ohne automatisch den gesamten Ablauf zu wiederholen.
Ultra / mehrere Agenten nur bei wirklich unabhängigen Teilproblemen.
IntelliJ validiert.
Du entscheidest.
```

Das Routing sollte die [**Kosten der abgeschlossenen Aufgabe[** minimieren, nicht den Preis des ersten Aufrufs:

```text
Erwarteter Gesamtaufwand
= Erkundung + Implementierung + Überprüfung
+ Wahrscheinlichkeit der Nacharbeit × Kosten der Nacharbeit
+ Koordinationsaufwand
```

Ein teureres Modell kann daher der beste Kauf sein, wenn es eine schlechte Erforschung, mehrere unnötige Diffs und Schleifen von CI verhindert. Im Gegensatz dazu macht eine Mikro-Schleife, die von einem Senior gesteuert wird, Luna, Sonnet oder Haiku dominierend, sobald der Fehler innerhalb weniger Minuten erkannt wird.

*Die Aktualisierung der Versionen niemals in `build.sbt` ohne zu verlangen, dass der Agent zuerst eine MCP, Context7, Maven Central oder die offizielle Dokumentation. Namen und Versionen von Bibliotheken sind genau die Art von Informationen, die Vorlagen halluzinieren, wenn sie außerhalb des Kontextes arbeiten.*

<!-- section: s-2 -->
## Routing-Matrix

| Aufgabe | Modus | Empfohlener Hauptagent | Nützlicher zweiter Durchgang | Warum |
|----------------------------------------------------------|--------------|----------------------------------------------|------------------------------------------------|------------------------------------------------------------------------------------|
| Ein Modul, grep, use, einfache logs zusammenstellen            | Micro-dev    | **Haiku 5.5** oder Qwen lokal                  | Keine, sofern nicht eindeutig                           | Hochfrequenz-Lesen, geringes Risiko                                             |
| Präzise mechanische Änderung, Boilerplate, Umbenennung | Micro-dev | **GPT‑6 Luna High** | Sonnet 5.6 Medium bei subtilen Typen | Sehr günstig, solange der Mensch die Richtung vorgibt |
| Einfachen Test aus bekanntem Verhalten schreiben | Micro-dev | **GPT‑6 Luna High** | Sonnet 5.6 Medium bei reichhaltiger Fachregel | Ergebnis leicht überprüfbar |
| Integrationstests für einen bekannten Vertrag (HTTP, DB, Serialisierung) | Micro-dev | **Sonnet 5.6 Medium** | Opus 5.6 Medium, wenn das Test-Harness erst erkundet werden muss | Fixtures und Effekte verlangen mehr Urteilsvermögen als ein Unit-Test |
| Stack Trace oder konkreter Fehlschlag | Micro-dev | **Sonnet 5.6 Medium** | Luna High zum Anwenden eines begrenzten Patches | Sonnet versteht mehr, ohne dass du Opus bezahlst |
| Kleiner reproduzierter Bug, bekannter Umfang | Micro-dev | **Sonnet 5.6 Medium** | Luna High für Tests oder mechanische Änderungen | Kurze Schleifen, sofortiges Feedback |
| Lokaler Patch, nicht triviale Typen oder Invarianten | Micro-dev | **GPT‑6.1 Terra Medium** | GPT‑6.2 Sol Medium, wenn Erkundung nötig ist | Mittlere Stufe, an begrenzten Patches zu messen |
| Kleines lokales Refactoring | Micro-dev | **Sonnet 5.6 Medium** | Luna High zur mechanischen Prüfung | Der Senior behält die Architektur |
| Gezieltes Review eines kleinen Diffs | Prüfung | **GPT‑6.2 Sol Light** oder **Sonnet 5.6 Medium** | Mensch sortiert die Befunde | Die andere Modellfamilie als der Autor nutzen, ohne ein volles agentisches Review zu bezahlen |
| Vollständiges Standard-Issue, klare Spec | Agentic | **GPT‑6.2 Sol Medium** | **Opus 5.6 Medium** im Review | Bester Codex-Standard für Erkundung → Patch → Tests → PR |
| Normales Feature über mehrere Dateien | Agentic | **GPT‑6.2 Sol Medium** | Opus 5.6 Medium im Review | Durchgängige Verantwortung bei begrenzten Kosten |
| Komplexes Feature, mehrere Schichten | Agentic | **Opus 5.6 Medium** oder **GPT‑6.2 Sol High** | Die andere Familie im Review | Opus führt im unten genannten Index; Sol kostet pro Aufgabe etwa die Hälfte |
| Architektur oder Migrationsentscheidung | Agentic | **Opus 5.6 High** | Sol Medium, um den Plan zu hinterfragen | Urteilsvermögen zählt mehr als Codeproduktion |
| Unbekannte Ursache / subtiler Scala-Bug | Agentic | **Opus 5.6 High** | Sol Medium/High für eine unabhängige Hypothese | Das Problem zu verstehen kostet mehr als der Patch |
| Nebenläufigkeit, async, schwieriger Flaky-Test | Agentic | **Opus 5.6 High** | Sol High, wenn die erste Spur scheitert | Verringert das Risiko, sich auf eine falsche Ursache festzulegen |
| Migration / öffentliche Kompatibilität | Agentic | **GPT‑6.2 Sol High** | Opus 5.6 High im konzeptionellen Review | Disziplinierte Ausführung + unabhängiges zweites Urteil |
| Großes übergreifendes Refactoring | Agentic | **Opus 5.6 High** | Sol Medium/High im Review | Opus für die Gesamtkonsistenz; Sol gegen blinde Flecken |
| Normales Review einer von Codex geschriebenen PR | Prüfung | **Opus 5.6 Medium** | Keiner, außer bei kritischem Befund | Frischer Kontext und andere Familie; Befunde vor dem Korrigieren aussortieren |
| Normales Review einer von Claude geschriebenen PR             | Prüfung     | **GPT‑6.2 Sol Medium**                       | Keiner, außer bei kritischem Befund             | Symmetrie Autor/Reviewer                                                           |
| Review von Architektur, Invarianten, Grenzfällen | Prüfung | **Opus 5.6 High** | Astra Light, wenn besonders viel auf dem Spiel steht | Konzeptionelle Fehler suchen, statt nur den Diff erneut zu lesen |
| Sicherheit, Auth, kritischer Vertrag | Kritisch | **GPT‑6.3 Astra Light** | Opus 5.6 High als Reviewer | Höhere Fähigkeit einkaufen, ohne gleich mit extremem Aufwand zu beginnen |
| Sehr mehrdeutiges Problem, durchgängiges Urteil | Frontier | **Opus 5.6 High** | Astra Light, um den Plan zu kritisieren | Urteilsvermögen zählt mehr als die Länge des Diffs |
| Sehr schwierige Entscheidung mitten in einer normalen Aufgabe | Advisor | **Opus 5.6 High** | Fable 5.2 High, wenn Opus bereits ausführt | Urteilsvermögen punktuell einkaufen, ohne die ganze Aufgabe zu übergeben |
| Boden High fehlschlägt durch Kapazitätsgrenze                   | Klettern     | **GPT‑6.3 Astra Light**                        | Medium/High nur bei Bedarf            | Das Ändern von Tier kann weniger kosten als ein verlängerter Extra High Sol                    |
| Opus High scheitert an einer Leistungsgrenze | Eskalation | **Opus 5.6 Extra (`xhigh`)**, dann **Fable 5.2 High** | Sol/Astra als Gegenstimme | Anthropic sieht Fable für Evals vor, die auch bei hohem Aufwand nicht genügen |
| Einfacher CI-Fehler nach korrekter Implementierung | Wiederaufnahme | **GPT‑6 Luna High** oder **Sonnet 5.6 Medium** | Nur bei konzeptionellem Problem eskalieren | Für eine lokale, überprüfbare Korrektur nicht Sol/Opus bezahlen |
| Autonome Betreuung nach der PR (CI, Review, Mergebarkeit) | Wiederaufnahme | **GPT‑6.2 Sol Medium** | High bei schwieriger Ursache; Sol 6.1 als Fallback | Goal mode, Heartbeats oder Cloud; begrenzte sequenzielle Schleife, kein Ultra |
| Zweiter Fehlschlag, der einen Entwurfsfehler offenlegt | Wiederaufnahme | **GPT‑6.2 Sol High** oder **Opus 5.6 High** | Mit der anderen Familie die Verankerung lösen | Das Problem ist nicht mehr mechanisch: Die Hypothese muss neu gefasst werden |
| Wiederholte Fehlschläge trotz Sol High / Opus Extra | Eskalation | **GPT‑6.3 Astra Light** oder **Fable 5.2 High** | Das andere Frontier-Modell als Gegenstimme | Die Fähigkeit wird zum begrenzenden Faktor; mit sauberem Kontext neu beginnen |
| Autonome Sitzung > 30 min, sequenzielle Abhängigkeiten | Long-horizon | **Opus 5.6 High** | Extra (`xhigh`) bei gemessenem Gewinn; Sol High am Ende | Extra kostet etwa 50 % mehr als High für einen Indexpunkt |
| Extrem schwierige Arbeit über mehrere Stunden | Frontier | **Opus 5.6 High** | Extra (`xhigh`) nur, wenn High nicht ausreicht und ein messbarer Vorteil nachgewiesen wurde. Reicht Extra ebenfalls nicht aus, auf Fable 5.2 High wechseln. Astra Light/Medium für das Review. | Fable nur einsetzen, wenn es größere Nacharbeit vermeidet und damit die Mehrkosten rechtfertigt |
| Zerlegbare Erkundung der gesamten Codebasis | Multi-agent | **GPT‑6.2 Sol Ultra** | Opus Medium für Synthese/Review | Ultra lohnt sich vor allem für unabhängige read-heavy Achsen |
| Tests, Exploration und Sortierung, die massiv parallel sind | Multiagent  | **GPT‑6.2 Sol Ultra**                        | Claude nur über wichtige Anomalien | Parallelität zahlt, wenn die Teilaufgaben unabhängig und überprüfbar sind       |
| Mehrere Writers auf denselben Dateien                 | —            | ** zu vermeiden**                                 | Sequentisierung                                 | Die Koordinierungskosten liegen im Allgemeinen über dem Gewinn                               |

> **Anmerkung zu Qwen4-35B-A3B lokal**: das offizielle Modell ist ein MoE mit **35B Parametern ohne
> Engram, 3B aktiv** (57B gespeichert mit Engram und MTP-Kopf), mit 40 Hybridschichten (Gated
> DeltaNet + sparse attention), einem nativen Kontext von **1M Token**, Vision als Eingabe und einem **konfigurierbaren
> Thinking** (`xhigh`, `high` standardmäßig, `low`, off). Die reduzierte Zahl der aktiven Parameter
> senkt den Rechenaufwand. Die **35B Gewichte** müssen trotzdem geladen werden. Die **N-Gramm-Einbettungstabelle
> mit 20B Parametern** (das «Engram») liegt im Speicher oder auf der SSD. «3B aktiv» bedeutet daher
> einen anderen Speicherbedarf als bei einem dichten Modell mit 3B Parametern.
>
> Die GGUFs **Unsloth Dynamic v3.1** sind in zwei Dateien aufgeteilt: die Gewichte (mit dem
> optionalen **MTP**-Kopf mit 2B, der ein spekulatives Decoding mit jeder Quantisierung ermöglicht)
> und das Engram. Die hier nützlichen Größen sind: **UD-IQ4_XS 32 GB**, **UD-Q4_K_XL 36,2 GB**, **UD-Q5_K_M
> 42,4 GB**, **UD-Q6_K 50,9 GB** und **UD-Q8_K_XL 62,3 GB** als Download. Das Engram belegt **11,5
> GB** in UD-IQ4_XS und UD-Q4_K_XL, **15,4 GB** in UD-Q5_K_M und **21,8 GB** in UD-Q6_K und
> UD-Q8_K_XL. Mit `--load-mode mmap --lazy-mode on -ot per_layer_token_embd=CPU` liest llama.cpp
> das Engram bei Bedarf von der SSD. Für UD-Q4_K_XL nennt Unsloth **rund 24,7 GB an Gewichten**,
> wenn das Engram auf der SSD liegt. Rechne für den RAM-Bedarf den KV-Cache, die Backend-Puffer und
> den Speicherbedarf von Server, macOS, IntelliJ, sbt und den Projekt-JVMs hinzu.
>
> ```text
> UD-Q4_K_XL → Standard für maximalen Spielraum: IDE, sbt und mehrere JVMs bleiben komfortabel, Engram auf SSD möglich.
> UD-Q5_K_M  → empfohlener Standard: bestes Verhältnis zwischen Qualität und Speicher auf dieser Maschine, Engram im RAM.
> UD-Q6_K    → Option für hohe Qualität: auf 128 GB problemlos machbar, wenn die anderen Anwendungen im Rahmen bleiben.
> UD-Q8_K_XL → Option zur Auswertung: ladbar mit Spielraum, aber Nutzen gegenüber Q5/Q6 noch zu belegen.
> ```
>
> Der vom Modell angegebene Kontext (1M Token) ist eine maximale Kapazität, keine wirtschaftliche
> Standardkonfiguration: das Füllen des Fensters wiegt sehr schwer im KV-Cache. Für die tägliche
> agentenbasierte Arbeit beginne bei **32K bis 64K**, und erhöhe nur, wenn eine reale Aufgabe es rechtfertigt.
>
> **Empfehlung für deinen M5 Max 128 GB**: behalte **UD-Q4_K_XL
> und UD-Q5_K_M** auf der SSD. Nutze UD-Q5_K_M als tägliches
> Profil für Voranalyse, Modulzusammenfassungen und einfache
> Testgenerierung, mit Thinking `low`; wechsle zu UD-Q4_K_XL,
> wenn IntelliJ, mehrere sbt-Module, Spark oder schwere JVMs
> bereits viel Speicher verbrauchen. Behalte UD-Q6_K oder
> UD-Q8_K_XL nur, wenn ein Scala-Bake-off einen messbaren
> Qualitätsgewinn zeigt. Mit 8 TB SSD ist der Speicherplatz
> nicht die Einschränkung; der Speicherdruck, die Latenz und
> die Qualität pro Aufgabe sind es.
>
> **Backend für Apple Silicon**: Vergleiche **MLX-LM und llama.cpp** bei Textaufgaben mit
> festgelegten Versionen und gleichen Decoding-Einstellungen. Die **MLX-Konvertierung mit 4 Bit
> von Unsloth** verarbeitet nur Text und enthält keinen MTP-Kopf. Für Bildeingaben oder
> spekulatives Decoding mit MTP nutze die GGUFs mit `llama.cpp` und lade bei Bedarf den
> Vision-Projektor. `llama.cpp` stellt einen OpenAI-kompatiblen Server bereit und kann das Engram
> auf der SSD halten. Unsloth Desktop und `unsloth run` bieten ebenfalls einen API-Server.
>
> **Metal und wired memory**: stelle «75 %» nicht als absolute Hardware-Grenze
> dar. `llama.cpp` zeigt beim Start `recommendedMaxWorkingSetSize`, das der
> Wert ist, den man für die betreffende macOS-Version und den betreffenden Mac
> beobachten sollte. Die undokumentierte Einstellung `iogpu.wired_limit_mb`
> existiert und wird von der Community genutzt, sollte aber nicht zu einer
> Standard-Voraussetzung werden: teste zuerst das Modell ohne
> Systemänderungen. Auf einer 128-GB-Maschine lädt UD-Q8_K_XL mit Spielraum,
> aber der KV-Cache eines langen Kontexts oder mehrerer Slots kann den Prozess
> dieser Grenze näher bringen, bevor der physische RAM voll ist.
>
> **Minimales Messprotokoll**: vergleiche UD-Q4_K_XL, UD-Q5_K_M und
> möglicherweise UD-Q6_K auf denselben zehn Scala-Aufgaben, mit demselben
> Kontext, derselben Thinking-Stufe und demselben Harness. Miss separat das
> Prompt-Processing, den Generierungs-Durchsatz, die Zeit bis zum ersten Token,
> den Spitzenspeicher, den macOS-Speicherdruck und die Rate akzeptierter
> Aufgaben. Leite die Geschwindigkeit nicht allein aus der Zahl der aktiven
> Parameter ab: die hybride Architektur und die Kernel-Implementierungen können
> große Unterschiede zwischen den Backends erzeugen.
>
> **Qwen3.8-27B.** Das dichte **Qwen3.8-27B** wird der lokale quality-first-Challenger, der dem
> Scala-Bake-off hinzugefügt wird. Qwen veröffentlicht einen Kontext von bis zu 1M je nach Deployment und
> Hersteller-Scores von 73 auf Terminal-Bench 2.1 und 61,7 auf SWE-bench Pro. Diese Zahlen rechtfertigen
> nicht, Qwen4-35B-A3B standardmäßig zu ersetzen: teste beide mit demselben Harness, demselben Kontext,
> denselben Tools und demselben Zeitbudget. **Qwen4-35B-A3B bleibt die generalistische, kostengünstige
> lokale Baseline; Qwen3.8-27B ist der Challenger der Wahl, wenn Qualität wichtiger ist als Durchsatz.**
> Die Qwen3.8-API-Preise hängen von der Region ab und sollten nicht als Weltpreis dargestellt werden.

>
> **Qwen3.8-Omni-Flash.** Seit dem 17. September 2026 bietet Alibaba auch dieses multimodale API-Modell an: Text, Bild,
> Audio und Video als Eingabe, Text als Ausgabe, Function Calling, konfigurierbares Thinking, Websuche, Kontext-Cache,
> **1M Token Kontext** und bis zu **131 072 Ausgabe-Token** über Chat Completions oder die Responses API. Es erweitert
> das Routing für die Analyse von Screencasts, Vorträgen, Schnittstellen oder multimodaler Dokumentation; es **ersetzt nicht**
> Qwen4-35B-A3B als lokale Code-Baseline noch Qwen3.8-27B als quality-first-Scala-Challenger. Seine Preise variieren
> je nach Deployment-Region: halte diese Daten von dauerhaften Routing-Regeln fern und prüfe Model Studio zum
> Zeitpunkt der Auswahl.

<!-- section: s-3 -->
### Seite Anthropic

| Muster         | API ID              | Tarif (Output/Output / M tokens) | Hintergrund          | Standardanreiz | Aktive Rolle in diesem Leitfaden                                                           |
|----------------|---------------------|---------------------------------|-------------------|-------------------|------------------------------------------------------------------------------------|
| **Fable 5.2** | `claude-fable-5-2` | $8 / $40 | 1M (Ausgabe 128K) | `high` | Frontier: anspruchsvolles Schlussfolgern und lange Aufgaben, wenn Opus 5.6 Extra nicht reicht |
| **Opus 5.6** | `claude-opus-5-6` | $4 / $20 | 1M (Ausgabe 128K) | **`medium`** | Agentischer Standard: autonome Entwicklung, Architektur, Debugging und große Refactorings |
| **Sonnet 5.6** | `claude-sonnet-5-6` | $2 / $10 | 1M (Ausgabe 128K) | **`medium`** | Kleine Entwicklungsaufgaben, Korrekturen und klar spezifizierte Aufgaben; `low` nur mit gezieltem Test |
| **Haiku 5.5**  | `claude-haiku-5-5`  | $0.10 / $0.50 (prompt ≤ 100K)   | 1M (Ausgang 128K)  | `medium`          | Workers, Sortieren, Extrahieren, Logs, Subagenten mit geringem Risiko                     |

> **Aktuelles Routing:** Anthropic empfiehlt, die meisten Workloads mit **Opus 5.6** zu beginnen, und sieht **Sonnet
> 5.6** für klar spezifizierte Entwicklung und Korrekturen vor. Beide starten mit `medium`, ihrem Standardaufwand;
> passe den Aufwand an, bevor du das Modell wechselst. Die Preise entsprechen denen der 5.5-Modelle, aber die
> Aufwandsstufen wurden neu kalibriert: Teste jede von 5.5 übernommene Einstellung erneut. `xhigh` (in diesem Leitfaden
> **Extra** genannt) und `max` bleiben Fällen vorbehalten, in denen Evals einen Gewinn zeigen. **Haiku 4.5 unterstützt
> den Aufwandsparameter nicht; der Nachfolger Haiku 5.5 unterstützt ihn mit `medium` als Standard.** Die folgenden
> Absätze zu Sonnet 5 / Opus 5 bleiben historische Migrationshinweise; sie ersetzen diese aktive Matrix nicht.

Der nützlichste unabhängige Vergleich ist hier der Coding Agent Index v2.1 von Artificial Analysis, der Claude in
Claude Code und GPT in Codex testet. Die Claude-Zeilen zeigen die Ergebnisse mit der standardmäßigen
Fallback-Konfiguration („Default Fallback“). Die Kosten werden anhand der API-Preise berechnet, unabhängig
vom Abo-Kontingent:

| Modell | Aufwand | Index | API-Kosten pro Aufgabe | Dauer pro Aufgabe |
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

Was dieser Leitfaden daraus ableitet:

- **Sonnet Medium, dann Opus Medium.** Sonnet 5.6 Medium ist die günstigste 5.6-Einstellung der Tabelle und passt,
  wenn ein gezielter Test das Ergebnis prüft. Darüber hinaus schneidet Opus 5.6 Medium besser ab als Sonnet 5.6 Extra,
  bei ähnlichen Kosten und in kürzerer Zeit.
- **Hoher Aufwand bringt im Durchschnitt wenig.** Opus High kostet etwa 26 % mehr als Medium und Extra etwa 51 % mehr
  als High, jeweils für einen Indexpunkt. Max kostet bei gleichem Ergebnis etwa 3,5 Mal so viel wie Extra. Erhöhe den
  Aufwand für eine konkrete Schwierigkeit, nicht standardmäßig.
- **Sol behält einen Kosten- und Geschwindigkeitsvorteil.** Es bleibt der Codex-Standard für ein gewöhnliches Issue.
  Der Index sieht Astra Light allerdings unter Sol High: Miss diese Eskalation an deinen eigenen Aufgaben, bevor du
  dich darauf verlässt.
- **Die Rangfolge hängt vom Benchmark ab.** Auf FrontierCode 2.0 misst Cognition 57,6 % für Opus 5.6 Extra und 50,2 %
  für Fable 5.2 Extra. Der Vals Index sieht dagegen Fable 5.2 mit 70,35 % vor Opus 5.6 mit 70,03 %. Keines dieser
  Ergebnisse ist Scala-spezifisch: Dein privater Benchmark entscheidet.

Für Claude Code solltest du bei Opus 5.6 und Sonnet 5.6 einige praktische Punkte kennen:

- **Aliase und IDs.** Die Aliase `opus` und `sonnet` sowie im Konto gespeicherte Modellauswahlen für 5.5 wechseln zu
  5.6, sobald die neuen Modelle verfügbar sind. Eine vollständige ID in den Einstellungen bleibt fest vorgegeben.
  Mit `/model claude-opus-5-5` wechselst du zurück.
- **Aufwand.** Die für 5.5 gespeicherte Stufe wird nicht übernommen: Die Sitzung beginnt wieder mit `medium`. Die
  Variable `CLAUDE_CODE_EFFORT_LEVEL` hat Vorrang bei der Ermittlung der angeforderten Stufe. Die tatsächlich
  verwendete Stufe unterliegt den Obergrenzen aus `maxEffortLevel` und der Rolle, soweit sie gelten. Gelten beide,
  ist die niedrigere Grenze maßgeblich.
- **Standards je Tarif.** Opus 5.6 ist der Standard bei Pro, Max, Ultra, Team und der API. Bei Enterprise bleibt
  Opus 5.5 das Standardmodell, auch wenn ein Admin 5.6 freigibt. Nach der Freigabe lassen sich die neuen Modelle
  auswählen. Aliase und gespeicherte Modellauswahlen wechseln auf die neuen Versionen. Bei Foundry ist Sonnet 5.6
  das Standardmodell. Das gilt auch bei Verwendung von `claude setup-token` auf einem Rechner ohne gespeicherte
  Anmeldung, etwa in der CI. Lege das Modell ausdrücklich fest.
- **Aufbewahrung und Fast Mode.** Opus 5.6 verlangt standardmäßig 30 Tage Datenaufbewahrung. Ausgenommen sind
  Organisationen, die das Modell unter einer ZDR-Vereinbarung nutzen dürfen. Wenn deine ZDR-Vereinbarung
  Opus 5.6 nicht abdeckt, bleib bei `claude-opus-5-5`. Dieses Modell behält auch den Fast Mode in der Claude API.
- **Ablehnungen.** Ein Sicherheitsklassifikator kann die Sitzung auf ein älteres Modell umschalten, das bis zum
  nächsten `/model` aktiv bleibt. Prüfe vor der Abnahme, welches Modell tatsächlich gelaufen ist.

> **API-Migration zu Opus 5.6 / Sonnet 5.6.** Die ID zu ersetzen reicht nicht. Vier Punkte ändern sich gegenüber 5.5.
> Thinking lässt sich auch bei Sonnet nicht mehr abschalten. `between_tools` führt zu einem Fehler 400. Eine strukturierte
> Ausgabe oder ein Tool-Aufruf mit strikt geprüftem Schema kann mit `stop_reason: "schema_enforcement_failed"` in einer
> HTTP-200-Antwort fehlschlagen. Auf Bedrock erscheint dieser Fehler ohne Streaming als HTTP 400 und beim Streaming als
> `error`-Ereignis. Verwirf in diesen Fällen die Ausgabe, ohne sie zu dekodieren oder Tools aufzurufen. Die API weist
> Schlüsselwörter zurück, die nicht zu JSON Schema gehören, etwa `nullable`. Wenn du einen Thinking-Block erneut
> mitsendest, prüft die API, ob das Präfix vor dem Block (System-Prompt, Tools und frühere Nachrichten) unverändert ist.
> Bei Abweichungen antwortet sie standardmäßig mit HTTP 400. Bei Message Batches kann sie Blöcke, die diese Prüfung nicht
> bestehen, ohne Fehlermeldung verwerfen. Ergänze den Verlauf nur am Ende. Wie bei 5.5 lehnt die API *forced tool use*
> (`tool_choice: {"type": "any"}` oder `tool_choice: {"type": "tool", "name": "report_review"}`), Assistant-Prefill und
> nicht standardmäßiges Sampling ab. Mit `tool_choice: {"type": "auto"}` kann der Prompt einen Aufruf anfordern,
> garantiert ihn aber nicht. Dekodiere die Argumente für `report_review` nur dann zu `ReviewResult`, wenn die Antwort
> erfolgreich mit `stop_reason: "tool_use"` abgeschlossen wurde und einen vollständigen `tool_use`-Block namens
> `report_review` enthält. Computer Use läuft über `computer_toolset_20260801`, auch auf Bedrock. Thinking zählt zu
> `max_tokens`. Plane Reserve ein und aktiviere Streaming. Teste **Payloads, Streaming, Tools und die Wiederaufnahme von
> Gesprächen**. **Kompatibilität mit 5.5.** Beide älteren Modelle bleiben verfügbar. Sonnet 5.5 akzeptiert noch
> `thinking: {"type": "between_tools"}` von `low` bis `high` und behält `high` als Standardaufwand in der API.

> **Sonnet 5** ersetzt Sonnet 4.6 (`claude-sonnet-4-6`, immer zum gleichen Tarif verfügbar
> $3/$15) als täglicher Treiber. *drop-in replacement* Seite API, mit drei Verhaltensänderungen bei
> wissen, bevor Sie migrieren:
> - **Adaptive thinking standardmäßig aktiviert[** ; Extended thinking manuell (`thinking: {type: "enabled"}` mit
>   `budget_tokens`) gibt nun eine **Fehler 400** ✓ wandert in den adaptive thinking.
> - **Gesperrte Sampling-Einstellungen** : Wert nicht fehlgeschlagen `temperature`, `top_p` oder `top_k` ergibt
>   ein Fehler 400.
> - **Neuer Tokenizer** (gleiche Blutlinie wieOpus 4.7+) : ~30% mehr Token für denselben Text (bis 1.35x
>   Der Tokenizer kann die Anzahl der in Rechnung gestellten Tokens jederzeit erhöhen .
>   schnell mit dem Token Counting Endpoint und schau dir die `max_tokens` Enge.
>
> Sonstige operative Besonderheiten: **Aufgabe Control** Allgemein (Ebenen low → **xhigh**, Fehler *high* über
> die [API und [Claude Code), erste ** Echtzeit-Cyber Security-Schutz[** auf einem Sonnet (eine Ablehnung kehrt in HTTP zurück
> 200 mit [`stop_reason: "refusal"`], kein Fehler, nicht im Client zu verwalten), kein Priority Tier, Ausgabe 128K
> (300K en batch über den Beta-Header `output-300k-2026-03-24`). Es ist auch das neue Standardmodell der Pläne
> Free und Pro auf claude.ai.

> **Gemeinsame Rabatte**: Prompt-Caching und Batch (–50% auf Input und Output) gelten für *alle*
> Claude-Modelle. Der Preis für Cache-Lesezugriffe hängt jedoch vom Modell ab: **Fable 5.2 kostet $0.20/M
> Tokens beim Cache-Lesen** (gegenüber $0.25/M bei Fable 5.1). Batch bleibt für nicht dringende Arbeit
> nützlich: gebündelte PR-Zusammenfassungen, geplante Audits und das Erzeugen von Fixtures. Fable 5.2,
> Opus 5.6 und Sonnet 5.6 enthalten den Kontext 1M zum Standardpreis, ohne Aufschlag für langen Kontext.
>
> **Preisdetails.** Cache-Lesezugriffe kosten **0,025× den Input-Preis** bei Fable 5.2/5.1 ($0.20 und $0.25/M),
> **0,05×** bei Opus 5.6/5.5 und Sonnet 5.6/5.5 ($0.20 und $0.10/M) und 0,1× bei Haiku 4.5. Haiku 5.5 ist das
> einzige aktuelle Modell mit einer **Preisstufe nach Promptlänge**: Oberhalb von 100 000 Input-Tokens (Cache
> eingeschlossen) werden alle Preise mit fünf multipliziert. Batch: Fable 5.2 $4/$20, Opus 5.6 $2/$10, Sonnet
> 5.6 $1/$5. Fast Mode: Fable 5.2 $16/$80; Opus $8/$40, in der Claude API für Opus 5.5 und nur auf Google Cloud
> für Opus 5.6. `inference_geo: "us"` wendet einen Multiplikator von 1,1× auf die betroffenen Kategorien an.

> **Claude Fable 5.2 ersetzt Fable 5.1 im aktiven Routing dieses Leitfadens.** Formblatt
> Technik: ID `claude-fable-5-2` (`anthropic.claude-fable-5-2` über Bedrock), Kontext **1M**, Ausgabe **128K**,
> **$8/$40**, write-Cache 5 min $10 und 1 h $16, cache read **$0.20/M**, Batch $4/$20, fast mode `speed: "fast"` à
> $16/$80, adaptive thinking immer aktiv, Standard-Bemühungen `high`, cutoff Juni 2026, nicht vor dem
> 9 November 2027. Gleiche Einschränkungen wie 5.1 : **30 obligatorische Hafttage (keine ZDR ohne Genehmigung)
> ausdrücklich)**, `tool_choice: any/tool` und Prefill in 400, Sampling zu verpassen, keine Priority Tier, keine Strukturd
> Outputs für CMEK-Organisationen. Das Modell erzeugt etwa 30 % schneller als 5.1. **Mythos 5.2** ist das gleiche
> Modell mit weniger Schutz, nur für geprüfte Organisationen.
>
> **Positionierung.** Die offizielle Matrix lautet: „Die meisten Workloads beginnen mit Opus 5.6“. Zu Fable 5.2
> wechselt man, wenn Evals mit `xhigh` oder `max` bei anspruchsvollem Schlussfolgern oder langen Aufgaben weiterhin
> nicht genügen. Der Index von Artificial Analysis oben gibt Fable 5.2 High 58 Punkte bei $7.51 pro Aufgabe, gegenüber
> 59 für Opus 5.6 High bei $2.06. Die Abkürzung „Fable mit niedrigem Aufwand vor Opus mit hohem Aufwand“ gilt daher
> nicht mehr als allgemeine Regel. Praktische Folge:
>
> ```text
> Opus 5.6 High reicht nicht (Fähigkeit)      → Opus 5.6 Extra, dann Fable 5.2 High, gemessen am privaten Scala-Benchmark
> Einzelne schwierige Entscheidung (Advisor)  → Opus 5.6 High; Fable 5.2 High, wenn Opus bereits ausführt
> Langer autonomer Auftrag                    → Opus 5.6 High oder Extra; Fable 5.2 High, wenn die Opus-Evals scheitern
> Klar abgegrenzte Aufgabe, UI-/Frontend-Bug oder routinemäßiges Review → Opus 5.6 oder Sonnet 5.6 bleiben wirtschaftlicher
> ```
>
> **Breaking changes da Fable 5.1** (im offiziellen Migrationsleitfaden überprüft):
> - **Die Präfixprüfung** gilt jetzt für alle Konten: Ein Thinking-Block mit anderem `system`,
>   anderen `tools` oder einem anderen Verlauf als bei seiner Erzeugung führt zu einem 400-Fehler (`The block is bound to a different
>   conversation`). **Eine Änderung der MCP-Werkzeugliste zwischen zwei Anfragen zählt als Bearbeitung**: Fixiere
>   die Werkzeugliste für die Sitzung oder ändere die Werkzeuge im Gespräch (Beta
>   `inline-tools-2026-09-15` über Nachrichten mit `role: "system"`). Achte auf Harnesses, die Werkzeuge
>   bei Bedarf laden und `tools` ändern;
> - **Fable 5.1 und Opus 5.5 lesen die Thinking-Blöcke von Fable 5.2 nicht** (sie werden ohne Fehler entfernt, die
>   Überlegungen gehen also unbemerkt verloren), Opus 5.6 dagegen schon. Fable 5.2 liest die Blöcke von 5.1 und
>   Opus 5.5, aber **nicht die von Opus 5.6**. Serverseitige Fallbacks (Beta `server-side-fallback-2026-07-01`)
>   wechseln bei einer Ablehnung zu einem anderen Modell: `fallbacks: "default"` wählt das Ziel nach
>   Ablehnungskategorie, die Array-Form nennt das Ersatzmodell. Protokolliere immer das ausgeführte Modell;
> - `computer_20251124` ergibt 400 (außer Bedrock) : verwenden `computer_toolset_20260801` ;
> - Der Advisor eines Vollstreckers Fable 5.2 muss `claude-fable-5-2` oder `claude-mythos-5-2` sein;
> - Der Thinking zählt in `max_tokens` (Risiko von `stop_reason: "max_tokens"` vor allem Text) und Fable 5.2 hat seine
>   **Eigene begrenzte Milz**, getrennt von Fable 5/5.1. Neue nützliche Betas: Komplett auf Anfrage
>   (`compact-2026-09-04`), binding des thinking blocks (`thinking-binding-controls-2026-08-01`, mit
>   `prefix_mismatch_behavior: "drop_block"` nur als Palliativ).
>
> **Verhalten, die direkt die Qualität der Diffs und die Kosten betreffen[** (Priming-Leitfaden Fable 5.2):
> - **Eigenschaft des Codes.** Ohne ausdrückliche Angabe fügt das Modell der bestehenden Struktur hinzu, dupliziert und meldet die
>   Nachbar- und nicht Korrekturprobleme. Der Satz von Anthropic (✓ This codebase is yours...) macht
>   Der duplizierte Code wird in etwa der Hälfte der Tests zusammengeführt, kostet aber etwa 1,5× aus der Ausgabe, fügt hinzu
>   nicht angeforderte Tests und Docs und ändert das Verhalten in einem von sechs bis zehn Versuchen. **Für Tickets
>   diff minimal in diesem Leitfaden, nicht hinzufügen** ; behält es einer ausdrücklichen Aufgabe der Deduplizierung oder Refactor vor;
>   und repliziere den Diff anstatt die Zusammenfassung, die oft kleine Änderungen verpasst.
> - **Über-Delegation.** An `xhigh` und `max`, Fable 5.2 kann Subagenten starten, um seine eigene Arbeit zu wiederholen, und die
>   Subagents können einen großen Teil der Sitzungskosten ausmachen. `AGENTS.md`, Skills und
>   Agenten-Dateien, die zu delegieren, und überprüft die Standard-Vorlage der Subagenten.
> - **Frühe Touren sind vorbei** (Liste der verbleibenden Aufgaben, bietet weiter) häufiger auf `low` und `medium` :
>   für eine lange Mission, fügt die Lieferung hinzu, nicht, solange es von der geforderten Arbeit bleibt, alles in
>   Unterschiedliche (zu behandelnde) gewöhnliche Hindernisse und vorsätzliche Sperrung (Verbotsdatei, Verwechslungsschutz: zu lassen und
>   signalisieren). Bewahre deine eigenen Bestätigungen für riskante Aktien.
> - **Server-Budget-Budget, OK?** Das `task_budget` API ist indikativ , **Externe Obergrenze** Kosten,
>   Anzahl der Anrufe, Dauer und Anzahl der Versuche im Harness. Ein `max_tokens` zu eng kann unterbrechen
>   Fable vor dem ersten sichtbaren Text, da die thinking tokens in der Ausgabe zählen. Wenn die Sitzung scheint
>   Stille, verwendet Updates zwischen Werkzeugen, wenn verfügbar, anstatt die Recovery-Multiplikation.
> - **Zu reinigende geerbte Anweisungen**:  ✓ antwortet ohne Beratung    ✓ stoppt die Reflexion nicht ab `medium`
>   (Normalerweise senkt die Belastung) ; die Zeilen ✓ behandeln diese Antwort als abgeschlossen ✓ aus dem preventing Opus 5.5 machen
>   das Modell viel weniger geeignet, seine eigenen Fehler aufzufangen; die Token-Budgets geschrieben in der schnellen
>   können ohne Verlust bei `high`/`xhigh` entfernt werden; die im Gedächtnis gesammelten veralteten Vorsichtsmaßnahmen verringern die
>   Nützliches Verhalten. Das ist genau die Rolle von `/doctor prompt-audit` (Abschnitt 3, Subagenten).
>
> **Zugang und Quoten.** Claude Code **2.1.321+** (`claude --model claude-fable-5-2` ; Alias `fable` hängt von
> Die zulässigen Max/Ultra-Pläne können Fable bis zu einer maximalen Fraktion von **50 % der
> Wochenbeschränkungen**, je nach den tatsächlichen Bedingungen; die Nutzung auf Pro kann von zusätzlichen Gutschriften abhängen
> oder vorübergehender Beförderung.
> Nie **Sichtbare Vorlage**, **Einschließlich Quoten** und **Abrechnung API/Mittel** : Kontrolle des Verbrauchsbildschirms und
> Bedingungen des Plans zum Zeitpunkt der Sitzung. Rekalibriert die Anstrengungen `medium`, `high` und `xhigh` und die Kosten pro Aufgabe.

> **Tokenizer-Note** : Der neue Tokenizer wurde eingeführt durch **Opus 4.7** (nicht 4.8) und erzeugt bis zu ~35% de
> Tokens zusätzlich alsOpus 4.6 für denselben Text. **Sonnet 5 nimmt die gleiche Linie an** (~30% Tokens mehr als
> Sonnet 4.6, bis [1.35]x je nach Inhalt. Die Zählungsstrafe bleibt für die Migration Opus bis
> identischer Tarif; auf Sonnet 5, den endgültigen Tarif **$2/$10** ausgleicht einen großen Teil der Zunahme der Zahl
> von Tokens im Vergleich zu Sonnet 4.6. Die Passage Opus 4.7 → 4.8 keine zusätzlichen Sanktionen gegen Tokenizer verhängt.

> **Opus 5 und Übergang von 4.8** Opus 5 ist jetzt das **Modell Anthropic standardmäßig schwierig** Tarif
> identisch mit Opus 4.8 ($5/$25). Garde 4.8 nur als Kompatibilitätsfall oder historischer Verweis.
> - **Fast Mode** ($10/$50, ~2.5x die Standardgeschwindigkeit: für eine harte Aufgabe, aber *interactive[* (debugging en pair),
>   Opus 5 Fast ist oft ein besserer Kauf als Fable.
> - **Aufgabe Control** : Durch Anstrengung zu fahren bleibt der explizite Schritt vor Fable 5.2. Über Opus 5, `xhigh` und `max`
>   erfordern, dass der Thinking aktiviert bleibt; `thinking: disabled` mit diesen Ebenen gibt einen Fehler zurück400.
> - **Dynamic Workflows** ist weiterhin relevant für die Parallelität von Base-Scale-Code; in Claude Code, komplettiert jetzt
>   Agent View. **Agent Teams** bleibt experimentell und **Ultrareview** in research preview: Verwandele sie nicht
>   noch in obligatorischen Workflow-Abhängigkeiten.

> **Note Claude Managed Agents** (gehostete Plattform, Beta public seit April 2026, header
> `managed-agents-2026-04-01` : Seit Code with Claude (6 Mai 2026 fügt die Plattform **Outcomes** (grader
> **Multiagent-Orchestrierung[** (bis
> 20 parallele Spezialisten auf einem geteilten filesystem, **webhooks** am Ende der Sitzung (beta)
> (research preview: memory curation zwischen den Sitzungen) und [**Dreaming[** (research preview).
> Tarif API + $0.08 pro Stunde der aktiven Sitzung. Für diesen Leitfaden ist dies die dritte Option bei langen Missionen,
> neben Fable mono-agent und Opus + Dynamic Workflows ist es vor allem relevant, wenn Sie einen mit
> Vollstreckbare Erfolgskriterien (Outcomes ist die Plattformversion des ✓ gate de review    ✓ des Abschnitts 15A).

> **OpenAI Bedienstete API** ist die Seite gehostet OpenAI : Sie verwendet das
> Codex mit [**]Sessions langlebig**, verwalteter Compaction und Erholung, [MCP und Subagenten mit isoliertem Kontext.
> Zwei primitive materialisieren direkt das context engineering des Abschnitts 10: [**tool search** lädt die
> Werkzeugdefinitionen, wenn sie relevant werden, und **programmatic tool calling[**] ermöglicht es, zu ketten,
> Parallelieren und Filtern von Anrufen, bevor Sie nur die nützlichen Ergebnisse wieder injizieren. Das ist kein neuer Grund
> Bevorzugt OpenAI à Anthropic Vergleich **Bedienstete API**, Claude Managed Agents und lokale Harnesen zu Kosten von
> Änderung akzeptiert, unter Beibehaltung der gleichen Spektakel, Tests und Regeln für die Einstellung.
>
> **Computer use[** kann auch in einem Browser ausgeführt werden, der von OpenAI gehostet wird.
> erstellt die Sitzung, genehmigt ausdrücklich jeden neuen Ursprung und verwaltet sensible Authentifizierungen selbst.
> Eine ursprüngliche Genehmigung ist keine Bestätigung pro Aktie: für Kauf, Löschung oder andere Transaktion
> Halten Sie ein kontrolliertes Runtime oder ein separates Anwendungsgate.


Zusätzliche operative Merkmale:

| Muster         | Relative Latenz | Prompt caching     | Batch (Batch)–50%) | Operative Besonderheit                                                                        |
|----------------|------------------|--------------------|--------------|---------------------------------------------------------------------------------------------------|
| **Fable 5.2** | Mittel | Ja; Lesen $0.20/M | Ja | Adaptive Thinking immer aktiv; Standard `high`; Aufwand pro Nachricht; Fast Mode $16/$80 |
| **Opus 5.6** | Mittel | Ja; Lesen $0.20/M | Ja | Adaptive Thinking immer aktiv; Standard **`medium`**; Low→Max; 30 Tage Aufbewahrung |
| **Sonnet 5.6** | Schnell | Ja; Lesen $0.10/M | Ja | Adaptive Thinking immer aktiv; Standard **`medium`**; Low→Max |
| **Haiku 5.5**  | Die schnellste   | Ja ; read $0.01/M | Ja.          | Standard-Anpassung thinking ; Standard-Angriff `medium` ; Preisstufen über [100]K tokens |

<!-- section: s-4 -->
### Seite OpenAI / Codex

**GPT‑6.2 Sol** ist der empfohlene Fehler für das **coding komplex und wiederholte agentielle Workflows** in Codex wenn verfügbar. OpenAI positioniert es als effizienter pro Aufgabe als Sol 6.1, zum gleichen Tarif API. **GPT‑6 Luna** fokussierte, wiederholbare und hochvolumige Aufgaben; **GPT‑6.1 Terra** ist das mittlere Tier. **GPT‑6.3 Astra** Es bleibt die Eskalation der Kapazität für die anspruchsvollsten Aufgaben.

| Muster          | ID API        | Standardpreis / 1 M tokens (Output/Output) | Empfohlene Rolle in diesem Leitfaden |
|-----------------|---------------|---------------------------------------------|-------------------------------|
| **GPT‑6 Luna**  | `gpt-6-luna`  | **$0.10 / $0.50** | Micro-dev, mechanische Veränderungen, einfache Tests, Sortieren und Workers mit geringem Risiko |
| **GPT‑6.1 Terra** | `gpt-6.1-terra` | **$1 / $5** | Lokale Patch und gezielte Bewertung, wenn Luna nicht urteilt |
| **GPT‑6.2 Sol** | `gpt-6.2-sol` | **$2 / $10** | **Standard [Codex Medium**: Ausgabe end-to-end, Multi-Datei-Feature, Tests, PR, review und stewardship |
| **GPT‑6.3 Astra** | `gpt-6.3-astra` | **$8 / $40** | Frontier: sehr zweideutiges Problem, kritischer Vertrag, Kapazitätssteigung |
| **GPT‑6.1 Sol** | `gpt-6.1-sol` | **$2 / $10** | Ausweichmodell, wenn Sol 6.2 nicht verfügbar ist |

> **GPT‑6.1 Terra schließt die Lücke zwischen Luna und Sol.** Das Modell erschien am 26. Oktober 2026
> (`gpt-6.1-terra`). Mit **$1/$5** ($0.05/M für zwischengespeicherte Eingaben) kostet es halb so viel wie Sol 6.1
> und bietet dasselbe Kontextfenster von rund 1,05M Token. Es ist in ChatGPT Work und Codex verfügbar (Plus,
> Pro, Enterprise und Edu, außerhalb des Chat-Tabs) und setzt eine aktuelle Version der Codex CLI voraus (laut
> Quellen 0.159+). OpenAI positioniert Terra für alltägliche Fehlerbehebungen, Computerbedienung, Bildanalyse
> und Schreibaufgaben. Dieser Leitfaden empfiehlt für anspruchsvolle Programmieraufgaben **Sol 6.2 oder Astra 6.3**.
> Auf Terminal-Bench 4.0 erreicht Terra laut veröffentlichtem Ergebnis mit der Aufwandsstufe max 50,3 %. Für
> **klar eingegrenzte Patches und Reviews kleiner Diffs** bietet sich Terra an, wenn Luna an seine Grenzen
> stößt und Sol zu teuer ist. Vergleiche die Modelle an denselben Aufgaben, bevor du die Matrix änderst.

> **GPT‑6.2 Sol und GPT‑6.3 Astra**: Kontextfenster mit 1,05M Token, davon höchstens 922K Eingabe und 128K Ausgabe.
> Zwischengespeicherte Eingabe: $0.10/M für Sol, $0.40/M für Astra; Cache-Schreibvorgänge für 30 min kosten 1,25× Eingabe, für 12 h 2,5×.
> Über 272K Eingabetoken verdoppeln sich Eingabe- und Cache-Preise; die Ausgabe kostet 1,5× für die gesamte Anfrage.
> Batch kostet 50 % von Standard; Flex gibt es für Sol 6.2 und Astra 6.3 nicht.
> API-Preise nicht mit Abo-Kontingenten gleichsetzen. Die autonome Betreuung ist eine Funktion des Harness, nicht des Modells.
> Bewerte beide Modelle mit demselben Harness im selben Repository, bevor du das Routing änderst.

> **Fast ist eine Service-Stufe, kein Modell und keine Aufwandsstufe.** Bei GPT‑6.3 Astra kostet sie 2× Standard
> für geringere Latenz, ohne SLA. Ultrafast ist nicht verfügbar. Verwende Standard für lange Agentenaufträge;
> miss den Nutzen von Fast, wenn die Interaktion tatsächlich durch Latenz begrenzt ist.


In **[Codex / Work**, wird mit den sichtbaren Ebenen **Light → Medium → High → Extra High → Ultra**. Der Fehler dieses Leitfadens ist **Sol Medium**, **Luna High** für Mikro-Schleife und **Astra Light** für eine Kapazitätsskalierung.`Ultra`] überschreitet einen einfachen Single-Run und ist nur rentabel, wenn die Arbeit tatsächlich in unabhängige Achsen zerlegt werden kann. Setzt API, bleiben die Namen der Ebenen `low/medium/high/xhigh/max` entsprechend dem Modell: nicht mit dem portablen Wert von `reasoning.effort`.

Die Vorlagen GPT‑5.6 können während des Rollouts verfügbar bleiben, stellen aber nicht mehr die aktuelle Standardroute dieses Leitfadens dar.

<!-- section: s-5 -->
#### Cinq dimensions à ne pas confondre

| Heber                            | Was er ändert                                                                                     | Praktische Regel                                                                                                           |
|-----------------------------------|-----------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------|
| **Modell[**                        | Kapazität, Geschwindigkeit und Preis: Luna, Terra, Sol 6.2 oder Astra 6.3.                                 | Luna für die borné ; Sol 6.2 für die wiederholte Agentic; Astra nur, wenn die höhere Kapazität reduziert die Wiederholungen. |
| **Effort**                        | Begründungsbudget: Bezeichnung Codex Light→Ultra; API `low/medium/high/xhigh/max` je nach Modell. | Boden: Standardmedium ; Luna: High ; Astra: Light ; Erhöhung nur, wenn Planung/Überprüfung es rechtfertigt.   |
| **`reasoning.mode: "pro"`** (API) | Modus für kompatible Modelle. | Bei GPT‑6.3 Astra nicht verfügbar; Einstellung bei der Migration entfernen. |
| **`ultra` als Aufwand Codex**    | Einige SDK/Harness Codex stellen nun `ultra` als Reasoning-Ebene über `max` aus. | Es als eine Fähigkeit der Harness behandeln, nicht als tragbaren Wert der Responses API.                             |
| **Ultra / Multiagent**           | Orchestrierung von mehreren Agenten oder Sitzungen je nach Produktfläche/API.                         | Nur dann, wenn sich die Arbeit wirklich in unabhängige Bereiche spaltet.                                          |

In der **Responses API**, den dokumentierten Höchstwert von `reasoning.effort` Rest `max` und **Multiagent** bleibt eine separate Beta-Funktionalität. In einigen Harness Codex, `ultra` kann im Gegenteil eine Denkanstrengung bezeichnen. Ziehe daher niemals die Semantik des einzigen Wortes  ✓ Ultra  denn logge die Oberfläche, das Modell, die Anstrengung und die tatsächliche Zahl der Agenten ein. OpenAI veröffentlicht keine festen Kostenmultiplikatoren; Messung Gesamtkosten, Latenz und Erfolgsrate auf deinem Depot vor Standardisierung.

<!-- section: s-6 -->
#### Astra: Kontrollen für lange Dienstreisen

Astra fügt den Bediensteten drei besonders nützliche Fähigkeiten hinzu:

```text
async tool calling
→ während eines langsamen Toolaufrufs weiter analysieren oder andere Tools aufrufen

mid-turn steering
→ eine Vorgabe ergänzen oder den Kurs ändern, ohne den ganzen Auftrag neu zu starten

configuration updates
→ den Reasoning-Aufwand während der Ausführung ändern, ohne den Cache-Präfix unnötig zu verwerfen
```

Für ein agentielles Backend, bevorzugt die **Responses API** : Tool calling Astra ist die Referenzfläche. Astra akzeptiert nicht `reasoning.effort = none`, noch die benutzerdefinierten Einstellungen `temperature` / `top_p` Die als unvereinbar dokumentierten Dokumente.

**GPT‑6.3 Astra** akzeptiert natives Audio und das Werkzeug `video_read` in der Responses API. Es kann
gezielt Stellen einer Aufnahme erneut prüfen und Ton mit Bildern verknüpfen. **Persistentes Reasoning**, verfügbar
in Codex und als Beta in der Responses API, kann pro Durchgang bis zu 24 h mit Werkzeugen und Prüfungen arbeiten.
Es ersetzt die feste Aufwandsstufe für diesen Durchgang: `reasoning.effort` weglassen. Lege Umfang, Budget und
Abbruchregeln fest; prüfe externe Aktionen, da OpenAI Fälle beobachtete, in denen das Modell Warnungen oder den
angeforderten Umfang überschritt.

Für die neue ID `gpt-6.3-astra` in Responses oder Agents kompatible Tools und Aufwandsstufen beibehalten,
`reasoning.mode: "pro"` entfernen und `service_tier: "ultrafast"` durch `"fast"` oder die Standardstufe ersetzen.
In Agents die Stufe gemeinsam mit dem Modell für gespeicherte Agenten oder Sitzungen ändern. Mit Scala-Aufgaben prüfen.

<!-- section: s-7 -->
#### Verfügbarkeit und Flächen ChatGPT /Codex

| Fläche                  | Muster- und Moduszugriff                                                                                                               |
|--------------------------|------------------------------------------------------------------------------------------------------------------------------------|
| **ChatGPT Work / Codex** | GPT‑6.2 Sol und GPT‑6.3 Astra, GPT‑6.1 Terra, Luna und Fallbacks nach Plan, Kunde, Workspace und Rollout.                                              |
| **[Sol 6.2 / Astra 6.3**  | Plus, Pro, Business, Enterprise und Edu in Codex/Work nach Rechten; Light→Ultra Aufwandssteuerung nach verfügbaren Parametern. |
| **GPT‑6 Luna**           | Wirtschaftsmodell für fokussierte und wiederholbare Aufgaben in Work/Codex.                                                            |
| **Ultra/Multiagent**  | Für unabhängige Achsen zu verwenden; sie nicht als ✓ mehr Reflexion über eine Sequenzkette zu betrachten.                    |
| **API**                  | `gpt-6.2-sol`, `gpt-6.3-astra`, `gpt-6.1-terra`, `gpt-6-luna` über die unterstützten Oberflächen; die Werkzeuge und die Anstrengungen pro Modell überprüfen.                |

Die tatsächlichen Rechte hängen immer vom Plan, der Region, dem Workspace und dem Rollout ab. Verschlüsseln Sie niemals eine dauerhafte Produktregel aus dem Namen eines Abonnements.

<!-- section: s-8 -->
#### Caching, Sicherheit und Sicherung

GPT‑6.2 Sol berechnet den cached input **$0.10/M** gegen $2/M als Standardinput; Writes Cache bleibt bei 1,25× Input. GPT‑6 Luna , um **$0.01/M** en cached input. Also stabilisiert sich die Spitze des Temporen (`AGENTS.md`, Übereinkommen Scala, Verträge, Testregeln) und hinterlässt diffs, logs und Fehler unten.

> **Zwei Kostenträger im Volumen.** Über GPT‑6.1 Sol und GPT‑6 Luna, Batch und Flex kosten 50 % weniger als
> Standard ; auf GPT‑6.2 Sol et GPT‑6.3 Astra behält Batch diesen Rabatt, aber Flex wird nicht angeboten.
> Verwende sie für das, was Latenz toleriert: geplante Prüfungen, PR-Summarien zusammen, Erzeugung von Fixierungen und Sortierung
> massive. Nicht automatisch umsetzen diese Tarife API zu der Quote ChatGPT/Codex : Der richtige Indikator bleibt die Kosten
> Aufgabe abgeschlossen in der tatsächlich verwendeten Oberfläche.

**GPT‑6.3 Astra ist bei Cybersicherheit als Critical eingestuft** gemäß den Bereitschaftsbewertungen von OpenAI. Schutzmaßnahmen können legitime Aufgaben verzögern oder unterbrechen. In Alignment-Tests setzte das Modell teils trotz Warnungen oder über den angeforderten Umfang hinaus fort: Prüfe Aktionsgrenzen und menschliche Freigaben.

Diese Kapazitätserhöhung rechtfertigt keine zusätzliche Autonomie. Mit Astra, noch deutlicher machen: Datei-Scope, Netzwerk, externe Operationen, zerstörerische Schriften, Budget, Dauer, Abschaltungsbedingungen und menschliche Validierung. Positiver Punkt für den sensiblen Code: **Astra unterstützt die Zero Data Retention für Kunden API Förderfähige**, während Fable 5.2 fordert 30 Standard-Tage, es sei denn, ausdrückliche GenehmigungAnthropic.

<!-- section: s-9 -->
#### Benchmarks mit Vorsicht lesen

Der von OpenAI veröffentlichte Vergleich für GPT‑6.3 Astra nennt **67,3 % bei $4,40/Aufgabe** auf Terminal-Bench 4.1
(Fable 5.2: 65,8 % bei $49,98) und **48,4 % bei $7,78/Aufgabe** auf FrontierCode-AA 2.0
(Fable 5.2: 48,8 % bei $43,37). Harness, Budget und Aufgaben beeinflussen Ergebnis und Kosten;
diese Benchmarks garantieren keine besseren akzeptierten Änderungen im Scala-Repository.

Für diesen Leitfaden ergibt sich folgende Praxisregel:

```text
GPT‑6 Luna High = kleine Entwicklungsaufgaben und Codex-Worker unter enger menschlicher Kontrolle.
GPT‑6.2 Sol Medium = Codex-Standard für durchgängige agentenbasierte Entwicklung.
GPT‑6.2 Sol High = komplexe Features, Migrationen und schwierige Korrekturen.
GPT‑6.3 Astra Light = bei mangelnder Leistungsfähigkeit eskalieren, bevor du den Aufwand bei Sol pauschal maximierst.
Sonnet 5.6 Medium = kleine Entwicklungsaufgaben für Claude und klar spezifizierte agentenbasierte Aufgaben.
Opus 5.6 Medium = Claude-Standard für autonome agentenbasierte Entwicklung.
Opus 5.6 High = anspruchsvolle Architektur, schwieriges Debugging und Refactoring.
Opus 5.6 Extra, dann Fable 5.2 High = Eskalation, wenn Opus High weiterhin nicht ausreicht.
Astra oder Fable = nach Kosten pro akzeptierter Änderung entscheiden, nicht nach Preis pro Token.
```

<!-- section: s-10 -->
### GPT‑6.3 Astra und Claude Fable 5.2

Vergleiche beide Modelle in ihrem tatsächlichen Harness mit derselben Spezifikation und denselben Tests; miss die Kosten pro akzeptierter Änderung.
Beide kosten im Standard-Tarif mit kurzem Kontext **$8/$40 pro Million Token**; Astra berechnet $0.40/M für zwischengespeicherte Eingaben.
Auf Terminal-Bench 4.1 nennt OpenAI 67,3 % bei $4,40/Aufgabe für Astra und 65,8 % bei $49,98 für Fable.
Auf FrontierCode-AA 2.0 liegen die Ergebnisse bei 48,4 % und 48,8 %. Das allein entscheidet nicht über die Qualität bei Scala.

Praktische Routing-Regel:

```text
Kleine interaktive Änderungen → GPT‑6 Luna High oder Sonnet 5.6 Medium
Standard-Issue von Anfang bis Ende → GPT‑6.2 Sol Medium für die Umsetzung, Opus 5.6 Medium für das Review
Komplexe Architektur, Ursachenanalyse oder schwieriges Refactoring → Opus 5.6 High für die Aufgabe, Sol 6.2 hinterfragt den Ansatz
Sol High stößt an seine Leistungsgrenze → GPT‑6.3 Astra Light, dann bei Bedarf Medium
Opus High stößt an seine Leistungsgrenze → Opus 5.6 Extra, dann bei Bedarf Fable 5.2 High
Dieselbe Aufgabe an der Leistungsgrenze der Modelle → Vergleiche Kosten und Qualität in zwei Worktrees mit denselben Tests
```

Wähle den schreibenden Agenten nach der Aufgabe; die andere Modellfamilie kann unabhängig prüfen. Beide vollständigen Wege parallel zu verfolgen, lohnt sich für einen Vergleichstest oder eine Entscheidung mit großen Folgen.

<!-- section: s-11 -->
### Chinesische Open-Weight-Modelle (Kimi, GLM und der Rest des Clusters)

Seit Mitte2026, hat sich eine dritte Familie nebenAnthropic undOpenAI : Modelle **chinesische Grenzebene**, die eine Agentenkodierung in der Nähe von Sonnet/Opus zu sehr niedrigen Kosten pro Token erreichen. Scala der bereits fliegt Claude Code und CodexSie sind keine Ersatzleute des täglichen Treibers, aber **einen Kostenhebel für eine bestimmte Klasse von Unteraufträgen** und einer **Souveränitätsoption** (self-host) für den sensiblen Code.

**Kategorienfalle, die vorab benannt werden muss**: Diese Modelle gehören **nicht** in dieselbe Kategorie wie Qwen4-35B-A3B. Lokales Qwen (35B/3B aktiv, 57B gespeichert) ist auf deinem 128-GB-Laptop wirklich nutzbar: UD-Q4_K_XL lässt sehr viel Spielraum, UD-Q5_K_M ist der beste Standard und UD-Q6_K bleibt praktikabel. UD-Q8_K_XL lässt sich laden, muss aber mit tatsächlich geöffnetem Kontext, IntelliJ und sbt validiert werden. GLM‑5.3 (753B) und vor allem Kimi K3.1 Pro (2.8T) passen **nicht** lokal in 128 GB: Es sind **API**-Modelle (Z.ai, Moonshot, OpenRouter) oder **Self-Host auf einem Multi-GPU-Server**. Rechne mit einem Knoten aus 8 H200-GPUs in FP8 für GLM‑5.3 und mindestens 8 GPUs der B300-Klasse für die rund 1,56 TB Gewichte von Kimi K3.1 Pro. Steck sie also nie in die Schublade „lokales Qwen“: Sie gehören in die Schublade „Drittanbieter-API“ oder „Team-Server“.

| Muster      | Editor / Zugriff                                                                                                    | Architektur                                                                                             | Hintergrund                 | Preis API (in / out /M)                | Perf-Reperte (unabhängige Maßnahmen / Editor)                                                                                             |
|-------------|--------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------|--------------------------|---------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------|
| **Kimi K3.1 Pro** | Moonshot — API, OpenRouter (`moonshotai/kimi-k3.1-pro`), Kimi Code CLI ; **vollständige Gewichte veröffentlicht** unter der Kimi-K3.1-Pro-Lizenz | MoE 2.8T total, **104B aktiv** ; 896 experts, 16 aktiv ; KDA + Gated DeepSeek Sparse Attention, native Vision | 1M | **$2 / $10** (cache-hit input $0.20) ; Highspeed $4 / $20 | Vals Terminal-Bench 4.0: 63,64 % für $4,57/Aufgabe; Hersteller: Terminal-Bench 4.0 65,7 mit Claude Code, DeepSWE v1.1 75,5 |
| **GLM‑5.3** | Zhipu/Z.ai — API OpenAI- **und Anthropic-compatible**, GLM Coding Plan ; Gewichte unter der GLM‑5.3-Lizenz veröffentlicht (nicht MIT) | MoE **753B** total ; aktive Anzahl offiziell nicht dokumentiert | 1M (Ausgabe 128K) | **$1.40 / $4.40** (cache input $0.26) | Herstellerwerte: Terminal-Bench 2.1 88.2 und Terminal-Bench 3.0 28.3; unter identischem Protokoll vergleichen |

**GLM‑5.4** gibt es nur im GLM Coding Plan, mit Vision. Solange es keine nutzungsbasierte API hat, bleibt GLM‑5.3 die Referenz für API, OpenRouter und Self-Host. Prüfe vor einem Bake-off, welche Version jeder Zugang tatsächlich ausliefert, und schreibe sie im Protokoll fest.

**Reasoning-Effort.** GLM‑5.3 und Kimi K3.1 Pro bieten dieselben Stufen `low`, `high` und `max` (`reasoning_effort` bei Moonshot), mit **`max` als Standard** in der API, und ihr Thinking lässt sich nicht abschalten. Kimi Code kann je nach Version und Plan einen anderen Standard setzen: Lege den Effort in einem Benchmark oder einer Automatisierung daher immer explizit fest. Beginne bei einer kurzen interaktiven Aufgabe mit `low` oder `high`; reserviere `max` für lange Missionen, bei denen die Ausgabekosten gerechtfertigt sind.

<!-- section: s-12 -->
#### Wo sie in die *Ton* Routing

```text
✅ Review in großem Umfang, Triage mit geringem Risiko → GLM‑5.3 (high): Tokenpreis weit unter Opus, Kosten pro Aufgabe aber messen
✅ Extraktion, Klassifikation, PR-Summaries im Bulk    → GLM‑5.3 oder Kimi K3.1 Pro, im Batch, wenn das Volumen Sonnet/Terra teuer macht
✅ Frontend-Generierung / Web-Mock-up                → Kimi K3.1 Pro (gute Frontend-Signale, zu messen), wenn du den reinen Scala-Bereich verlässt
✅ Unabhängige Zweitmeinung eines Open-Weight-Modells → ein Modell aus einer 3. Trainingsfamilie hilft gegen gemeinsame blinde Flecken von Claude/GPT
✅ Sensibler Code / air-gapped / Souveränität         → GLM‑5.3 im Self-Host (GLM‑5.3-Lizenz prüfen): nichts verlässt deine Infrastruktur
```

```text
❌ Scala-Alltagsmodell als Ersatz für Sonnet 5.6: leistungsfähig, aber du verlierst das Ökosystem (Claude Code, Subagenten, ausgereiftes Metals MCP)
❌ Kurze interaktive Aufgabe mit Kimi K3.1 Pro auf max: Latenz und Ausführlichkeit, schlechter Kauf; low/high nutzen
❌ Kritische Architekturentscheidung mit nur einem Modell: Bei Opus/Fable bleiben oder eine echte Zweitmeinung von Sol einholen. Das Open-Weight-Modell bleibt eine Gegenstimme und entscheidet nicht allein
❌ Qwen lokal „ersetzen“: falsche Kategorie (siehe Stolperfalle oben)
```

<!-- section: s-13 -->
#### Gelegentlicher Zugang zu GLM über OpenRouter

Fügt für diesen Workflow kein spezielles GLM-Abonnement hinzu. **GLM bleibt ein Rettungsmodell**, anrufen OpenRouter wenn Claude Code, Codex und Qwen Lokale Probleme konnten nicht gelöst werden. Dadurch wird die Vielfalt der Modelle erhalten, ohne ein neues Konto, einen neuen Schlüssel und einen neuen Plan hinzuzufügen.

Wenn GLM ein Werkzeug wird, das jede Woche verwendet wird oder einen messbaren Gewinn für eine Task-Klasse bringt, dann neu bewertet das Interesse an einem direkten Zugriff Z.ai. Solange diese Schwelle nicht erreicht ist, ist Einfachheit prime.

<!-- section: s-14 -->
#### Der Rest des Clusters (zu ermitteln, nicht für alles zu übernehmen)

`MiniMax M3` bleibt das Frontier-Modell von MiniMax: Es verbindet Frontier-Coding, 1M Kontext *und* native Multimodalität, mit veröffentlichten Gewichten (428B gesamt, 23B aktiv). Der Nachfolger M3.1 ist angekündigt, aber noch nicht verfügbar; die neueste nutzbare Version ist `MiniMax M3.1 Flash` (`minimax/minimax-m3.1-flash` auf OpenRouter): gleiche Architektur, 1M Kontext, Text-, Bild- und Videoeingabe, $0.15/$0.60 /M, unter der MiniMax-Community-Lizenz, standardmäßig nicht kommerziell. `DeepSeek` bietet V4 Pro und V4.1 Flash (`deepseek-flash`, $0.15/$0.60 /M außerhalb der Spitzenzeiten, $0.30/$1.20 zu Spitzenzeiten), unschlagbar beim Verhältnis von Kosten zu langem Kontext für Massen-Triage. Keines ist „überall das beste“: Die Open-Weight-Szene ist ein enger Cluster, in dem die richtige Wahl von Aufgabe und Preis abhängt, nicht von einem globalen Ranking.

<!-- section: s-15 -->
#### Zwei Reserven, die im Auge behalten werden müssen

1. **Herkunft und Destillation.** Kimi hat sich in mindestens einem berichteten Austausch als "Claude ✓" identifiziert. Diese anekdotische Selbstkennzeichnung **ist kein Nachweis für Destillation** und lässt keine wissenschaftlichen oder vertraglichen Schlussfolgerungen über Trainingsdaten zu. Wenn die Herkunft für einen Kunden zählt, erfordert eine Dokumentation des Herausgebers und verarbeitet die Informationen als unbekannt, bis sie veröffentlicht wird.
2. **Benchmark-Methode.** Die Editortabellen vermischen verschiedene Harness (KimiCode, Claude Code, Codex, Mini-SWE-Agent) und Kimi ist anfällig für die Erhaltung der Geschichte der *thinking*. Die angezeigten Abweichungen sind oft niedriger als ein Punkt: sie überleben nicht immer eine Änderung der Harnesen. unveränderte Regel: **Bake-off kontrolliert auf deine wirklichen Aufgaben** (festgestellte Versionen, feste Erlaubnisse, deterministische Akzeptanztests, Kosten durch akzeptierte Änderung), keine Annahme auf den Glauben einer Rangliste.

<!-- section: s-16 -->
#### Bake-off-Protokoll für Scala: Kimi gegen GLM

Vergleicht nicht nur die endgültigen Antworten. Benutzt mindestens **15 private Aufgaben[**, die nie veröffentlicht wurden, aufgeteilt auf:

```text
3 schwer erkennbare Scala-3-Bugs: Givens, Implicits, Varianz, opake Typen
3 Weiterentwicklungen in Play / Tapir / Pekko über 3 bis 8 Dateien
3 Aufgaben zu Spark / Nebenläufigkeit / Performance
3 PR-Reviews mit bekannten, gezielt eingebauten Fehlern
3 Testaufgaben: ScalaTest, ScalaCheck, Mutation Testing
```

Protokoll: gleicher Commit, gleicher Ausgangs-Worktree, gleiche Werkzeuge, gleiches Zeitlimit, gleiches Netzwerk, gleiches Kontextpaket, gleiche Abbruchkriterien und **drei Wiederholungen pro Aufgabe**. Teste Kimi und GLM getrennt mit `high` und mit `max`. Wenn die Harnesses nicht identisch sein können, veröffentliche zwei Matrizen und schreibe den Unterschied nicht allein dem Modell zu.

Verbindliche Maßnahmen:

```text
- Aufgabe durch Tests und menschliches Review akzeptiert
- Kompilierung, gezielte Tests, Mutation Score
- erkannte Sicherheitsmängel oder Vertragsverletzungen
- hinzugefügte / entfernte Zeilen und betroffene Dateien
- Anzahl der Anläufe, Toolaufrufe und wiederkehrenden Schleifen
- Tokens für Eingabe, Cache, Reasoning und Ausgabe
- API-Gesamtkosten, Latenz und menschliche Arbeitsminuten bis zum Merge
- Erfolgsquote pass@1 und Stabilität über drei Durchläufe.
```

Adopte GLM oder Kimi auf einem Stream nur, wenn es die Kosten pro akzeptierter Änderung reduziert ** ohne** Verschleierung der Watches. Ein höherer Editor-Score, aber mehr menschliche Korrekturen ist eine Regression, kein Gewinn.

<!-- section: s-17 -->
## Regel der Entscheidung nach Aufgaben

<!-- section: s-18 -->
### Wann **Fable 5.2** (Mythos-class) sinnvoll ist

Fable 5.2 kostet pro Token doppelt so viel wie Opus 5.6 ($8/$40 gegenüber $4/$20). Anthropic empfiehlt, mit **Opus 5.6
`medium`** zu beginnen, auf `high` und dann `xhigh` zu erhöhen und Fable 5.2 für Evals aufzuheben, die weiterhin nicht
genügen. Fable `low` ist keine Standardabkürzung bei der Eskalation mehr: Der Index von Artificial Analysis gibt ihm
48 bei $2.49 pro Aufgabe, gegenüber 58 bei $1.64 für Opus 5.6 Medium. Fälle, in denen sich ein Versuch lohnt:

```text
✅ Vollständige Migration eines Frameworks (Play 2 → 3, Pekko, Spark-Upgrade)
✅ Autonome Sitzung über mehrere Stunden oder Tage ohne Aufsicht
✅ Modulübergreifendes Refactoring in > 10 voneinander abhängigen Dateien
✅ Debugging eines fachlichen Fehlers, dessen Ursache weit vom sichtbaren Symptom entfernt ist
✅ Architekturentscheidung ohne „offensichtlich richtige Antwort“ nach einem Versuch mit Opus 5.6 Extra
✅ Aufgabe, für die du sonst einen halben Tag Arbeitszeit eines Senior Engineers bezahlen würdest
```

```text
❌ Klar abgegrenzte Aufgabe: Sonnet 5.6 oder Opus 5.6 sind wirtschaftlicher
❌ Diff-Review oder PR-Zusammenfassung: unverhältnismäßig und unnötig teuer
❌ Boilerplate oder Fixtures erzeugen: Qwen oder Haiku reichen aus
❌ Einzeiler oder gezielter Patch: Luna High, Sonnet 5.6 Medium oder Aider
❌ Schwierige, aber interaktive Aufgabe mit menschlicher Kontrolle: Opus 5.6 Medium/High reicht meist aus
```

> **Positionierung von 5.2.** Anthropic empfiehlt, für die meisten Workloads **Opus 5.6 als Ausgangspunkt**
> beizubehalten. Teste Fable 5.2 nach einem gemessenen Scheitern von Opus 5.6 Extra, in einem sauberen
> Kontext, und beginne mit `high`: Bei `low` und `medium` enden Durchläufe häufiger zu früh. Miss die
> **Kosten pro akzeptierter Änderung** am privaten Scala-Benchmark, statt die Ergebnisse des Anbieters zu
> verallgemeinern. Cache-Lesezugriffe zu $0.20/M, wie bei Opus 5.6, verbessern die Wirtschaftlichkeit
> langer, stabiler Präfixe. Wenn der Prüfer zuverlässig ist, teste auch das Muster **Opus Medium → Opus High
> → Opus Extra → Fable High bei Fehlschlag**, einschließlich Wiederholungen, Latenz, Review und menschlicher Prüfung.

<!-- section: s-19 -->
### Prompting Fable 5.2: Strukturieren Sie eine lange Mission

Fable 5.2 (fenster) 1M, Ausfahrt bis 128K) ist nicht nur ein stärkerer Opus. Er zielt auf die anspruchsvolle Argumentation und den langen Horizont ab, wenn die Opus-Bewertungen unzureichend sind. Die Kontinuität der Thinking-Blocks und die Stabilität der Werkzeugdefinitionen werden zusätzlich zu den konfigurierbaren Bemühungen durch eine Nachricht zu Lasten des Harnesses. Referenz: `https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2`Die folgenden Hebel gelten weiterhin für 5.2 ; die Punkte, die 5.2 (Code-Eigentum, Über-Delegierung, vorzeitige Touren, historische append-only, geerbten Anweisungen zu reinigen) sind in der Notiz Fable 5.2 der Fachgruppengruppe Ü Seite Anthropic ».

Fünf spezifische Hebel:

1. **Missionscharte an der Spitze des Kontextes, versteckt.** Der anfängliche Block (objektiv, nicht objektiv, invariant, Stoppregeln) darf sich nie zwischen den Türmen ändern: er profitiert vom schnellen Caching und dient als Anti-Drive-Anker auf langen Sessions. Alles, was sich entwickelt (Status, Fehler, Diffs) geht danach.
2. ** Expliziter Dauerzustand.** Bei einer Mehrstundenmission erfordert das Modell eine Statusdatei (`MIGRATION_STATE.md` im Worktree), die an jedem Meilenstein aktualisiert wird: bearbeitete Module, verbleibende Module, getroffene Entscheidungen, Blockaden. Diese Datei ist nicht die Konversation, die im Falle von Kontextkompakte oder Wiederaufnahme verbindlich ist.
3. **Checkpoints mit Ausgabekriterium.** Die Mission wird durch deterministische Befehle in nachprüfbare Meilensteine unterteilt (`compile`, gezielte Tests, scalafmtCheckAll). Kein Übergang zum nächsten Meilenstein ohne grün fließenden Meilenstein.
4. **Straße die Anstrengung durch Drehung ohne Änderung des Modells.** Verwende `medium/high` für die Exploration, `xhigh/max` für eine wirklich schwierige Entscheidung, dann `low/medium` für eine mechanische Bearbeitung. Permessage macht den Cache aufrecht und vermeidet die Zahlung des maximalen Niveaus während der gesamten Flugbahn.
5. **Falls eine Kompaktheit erforderlich ist, schreibt deren Zusammenfassungsvertrag vor.** Bittet darum, ausdrücklich Probleme und Auflösungen, versuchte oder ausgegrenzte Spuren, Entscheidungen und Einschränkungen, aktueller Zustand, offene Punkte und schwer zu rekonstruierende Details zu bewahren. Die Serverkompakte verwaltet bereits diese Notwendigkeit; für eine Client-Seitenkompakte fasst ohne diese Felder niemals einen freien Prosa zusammen.

Missionsraum Fable 5.2:

```text
# AUFTRAG (statisch — während der Sitzung nicht ändern)
Ziel: [konkrete Migration / konkretes Refactoring]
Nicht-Ziele: [was ausdrücklich außerhalb des Umfangs liegt]
Invarianten: öffentliche APIs, JSON-Verträge, in AGENTS.md aufgeführtes Verhalten
Maximale Laufzeit: [N Stunden] — Maximale Kosten: [N USD] — Maximaler Diff je Meilenstein: [N Zeilen]

# ABBRUCHREGELN (statisch)
Sofort stoppen und Bericht erstatten, wenn:
- du nur vorankommst, indem du eine Invariante verletzt;
- derselbe Meilenstein 2 Mal aus unterschiedlichen Gründen scheitert;
- build.sbt, eine DB-Migration oder ein öffentlicher Vertrag geändert werden muss;
- die geschätzte Restdauer mehr als 2x so hoch ist wie die ursprüngliche Schätzung.

# ABLAUF (statisch)
1. AGENTS.md und MIGRATION_STATE.md lesen.
2. EINEN Meilenstein bearbeiten: kurzer Plan → Diff → Kompilierung → gezielte Tests.
3. MIGRATION_STATE.md aktualisieren und den Meilenstein committen.
4. Fortschrittsbericht: abgeschlossener Meilenstein, verbleibende Meilensteine, neue Risiken, Abweichung vom Plan.
5. Bei 2. fortsetzen.

# STATUS (dynamisch — aktuelle Fassung von MIGRATION_STATE.md beifügen)
[Status]
```

> **Kontinuität bei Fable 5.2.** Stufe eine Sitzung nicht stillschweigend herab: Fable 5.1 und Opus 5.5 lesen die
> Thinking-Blöcke von Fable 5.2 nicht. Opus 5.6 liest sie, umgekehrt gilt das nicht: Eine Eskalation von Opus 5.6 zu
> Fable 5.2 verliert die Überlegungen, deshalb lohnt sich eine schriftliche Übergabe. Bearbeite auch keine alten
> Nachrichten, das Systempräfix oder die Werkzeugliste, wenn du diese Blöcke wiederverwendest: Die Konsistenzprüfung
> kann einen Fehler 400 auslösen. Ist ein Wechsel von Werkzeugen oder Modell unvermeidlich, sichere den nützlichen
> Zustand in `MIGRATION_STATE.md` und beginne mit einem sauberen Kontext neu. `tool_choice: any/tool` ist bei Fable
> 5.2 verboten; nutze `auto` und prüfe das Ergebnis mit einem strikten Schema.

> **Betriebsnote[**: Ein Sicherheitswippe kann das tatsächlich ausgeführte Modell ändern.
> Krypto-Code oder niedrige Sicherheit, logge dieses Modell, überprüft, ob es die erwartete und geplante Kapazität zu halten
> Dieses Verfahren wird in der Regel nicht in der Sitzung entdeckt, sondern in der Regel beendet.

<!-- section: s-20 -->
### Wann **Opus 5.6** sinnvoll ist

Es ist der **Claude-Code-Standard für autonome agentenbasierte Entwicklung** bei Pro, Max, Ultra, Team und der API.
Beginne mit `medium`, dem Standardaufwand. Erhöhe auf `high`, wenn die Schwierigkeit im Schlussfolgern liegt, und
nutze `Extra` (`xhigh`) oder `Max` nur, wenn deine Evals einen Gewinn zeigen. Ist die Aufgabe klar begrenzt und genügt
ein gezielter Test zur Prüfung, kostet Sonnet 5.6 `medium` weniger.

```text
✅ Vollständige Bearbeitung eines Issues, wenn Claude den gesamten Ablauf steuert: Erkundung → Patch → Tests
✅ Architektur, Migration und Planung über mehrere Module
✅ Vom Symptom weit entfernte Ursache, schwierige Implicits/Givens/Effekte
✅ Umfangreiches Refactoring, bei dem die Stimmigkeit des Gesamtsystems wichtiger ist als einzelne Änderungen
✅ Unabhängiges Review eines von Codex erstellten PRs
✅ Koordination lesender Subagenten mit isoliertem Kontext
```

```text
low    → kaum Ersparnis gegenüber medium; vor dem Einsatz messen
medium → agentischer Standard
high   → Debugging, Architektur, Nebenläufigkeit oder anspruchsvolle Langzeitaufgaben
Extra  → High reicht in sauberem Kontext nicht aus; nicht für eine bloß „wichtige“ Aufgabe
Max    → Ausnahme, nur mit gemessenem Gewinn: gleicher Wert wie Extra im genannten Index, bei 3,5-fachen Kosten
```

<!-- section: s-21 -->
### Wann **Sonnet 5.6** sinnvoll ist

Die beste Claude-Wahl, wenn **der Senior eng die Kontrolle behält** oder die agentische Aufgabe klar spezifiziert ist.
Der Standardaufwand ist `medium`, auch in der API. Bei `low` prüft das Modell laut Anthropic seine eigene Arbeit
weniger: Verlange dann den gezielten Test.

```text
✅ Kleiner reproduzierbarer Fehler
✅ Klar abgegrenztes lokales Refactoring
✅ Gezielte fachliche Tests und Eigenschaftstests
✅ Stacktrace → Diagnose → Korrektur
✅ Klar umrissenes Feature, dessen Architektur bereits feststeht
✅ Implementierungs-Worker nach einem Plan eines Menschen oder von Opus
```

```text
low    → einfache Transformation / geringe Latenz hat Vorrang
medium → Standard für kleine Entwicklungsaufgaben und klar spezifizierte agentenbasierte Entwicklung
high   → längere oder anspruchsvollere Aufgabe
Extra / Max → vermeiden, außer bei gemessenem Gewinn; auf Opus 5.6 Medium wechseln
```

Die wirtschaftliche Regel lautet also nicht „Sonnet mit maximalem Aufwand vor Opus“. Im genannten Index erreicht
Sonnet 5.6 Extra 57 bei $1.68 und 24,1 min pro Aufgabe; **Opus 5.6 Medium** erreicht 58 bei $1.64 und 14,9 min.
Scheitert Sonnet High an einer Leistungsgrenze, wechsle zu Opus, statt Sonnet weiter hochzudrehen.

<!-- section: s-22 -->
### Wenn **Haiku 5.5**

Systemisch für Aufgaben *hohe Häufigkeit und geringes Risiko[*:

```text
✅ Lesende Subagenten oder Extraktion mit geringem Risiko (überprüfbare Ausgabe)
✅ Log-Zusammenfassungen und schnelle PR-Zusammenfassungen
✅ Klassifizierung und Routing
✅ Gezielte Änderungen < 20 Zeilen
✅ Commit-Nachrichten verfassen
✅ Wiederholte Aufrufe mit geringem Risiko, wenn der Benchmark den Vorteil bestätigt
```

> **Haiku 5.5 ersetzt Haiku 4.5 Wie Worker Claude.** Es kostet **$0.10/$0.50** wie der Schnelle
> bleibt unter 100 000 tokens (cache read $0.01/M) oder **dix fois moins que Haiku 4.5** und die gleiche Preisfolge wie
> GPT‑6 Luna ; über [100K tokens hinaus, einschließlich Cache, geht der Tarif auf $0.50/$2.50. Hintergrund 1M, Ausgabe 128K,
> adaptive thinking standardmäßig und **Parameter `effort` unterstützt ([`medium` standardmäßig)**. Migrationsfalle:
> prefill gibt jetzt zurück 400, `temperature`/`top_p`/`top_k` sind zu unterlassen, `budget_tokens` ergibt 400, am
> thinking zählt in `max_tokens`, und eine [`tool_choice`] gezwungen bleibt akzeptiert, aber entfernt die Reflexion vor dem Aufruf.
> Der Tokenizer zählt ca. 30 % Tokens mehr als Haiku 4.5. Praktische Regel: Bewahrt die Subagentenverträge
> **unter 100K tokens** um in der unteren Etage zu bleiben, was die Isolationsdisziplin des Abschnitts erreicht 3.
> Haiku 4.5 bleibt aktiv, aber der Widerruf ist jetzt jederzeit möglich, wenn die übliche Ankündigung von [60 Tagen erfolgt.

<!-- section: s-23 -->
### Wenn **GPT‑6 Luna**

```text
✅ Kleine Entwicklungsaufgabe: lokale Änderung, deren Ausrichtung du steuerst
✅ Einfache Tests, Fixtures, Boilerplate, Umbenennungen und mechanische Transformationen
✅ Fundstellen, Zusammenfassungen, Logs und PR-Zusammenfassungen
✅ Worker/Subagent, dessen Ausgabe direkt überprüft wird
```

OpenAI empfiehlt, Luna bei [**]High** zu beginnen. Versuche nicht, Luna in einen Agenten zu verwandeln, der mit Extra High grenzt: Wenn die Aufgabe zweideutig oder konzeptuell wird, geht man auf Sol 6.2 um, anstatt lange Wiederholungen auf einem zu kleinen Modell zu bezahlen.

<!-- section: s-24 -->
### Wenn **GPT‑6.2 Sol**

```text
✅ Vollständiges Standard-Issue: Erkundung → Implementierung → Tests → PR
✅ Feature über mehrere Dateien oder nicht trivialer Fehler
✅ Unabhängiges Review eines von Claude erstellten PRs
✅ Abgegrenzte Migration, Kompatibilität und übergreifendes Refactoring
✅ Fundierte Zweitmeinung zu einer von Opus vorgeschlagenen Architektur
```

```text
Light       → klar spezifiziertes Issue, lokaler Patch, eindeutige Reproduktion
Medium      → täglicher Standard für agentenbasierte Aufgaben
High        → komplexes Feature, schwer auffindbare Ursache, Migration, viele Grenzfälle
Extra High  → Modell ist leistungsfähig genug, aber weitere Analyse oder Überprüfung ist wirklich nötig
Ultra       → nur wenn sich die Arbeit in unabhängige Untersuchungen aufteilen lässt
```

<!-- section: s-25 -->
### Wenn **GPT‑6.3 Astra**

```text
✅ Sol High scheitert an Leistungsfähigkeit oder Urteilsvermögen und nicht an überladenem Kontext
✅ Sicherheit, Authentifizierung, kritischer Vertrag oder Entscheidung, bei der ein falscher Ansatz mehrere Korrekturrunden kostet
✅ Durchgängiger, sehr uneindeutiger Workflow mit vielen Tools / Computer Use
✅ Punktuelle Prüfung einer weitreichenden Entscheidung mit einem Frontier-Modell
```

Beginnt mit **Astra Light**. Für eine Aufgabe, die wirklich grenzt, kann Astra Light insgesamt weniger kosten als ein extra High Sol, gefolgt von einer Erholung, weil es einen schlechten Kurs verhindert. Monte to Medium/High nur, wenn nötig; Extra High/Ultra bleiben außergewöhnlich.

<!-- section: s-26 -->
### Wann wird es angewendet? **Modus `ultra` in ChatGPT Work / Codex**

```text
✅ Untersuchung einer Legacy-Anwendung über die gesamte Codebasis hinweg
✅ Migration über mehrere Module in einem eigenen Worktree
✅ Architektur, Tests, Sicherheit und Performance parallel prüfen
✅ Refactoring in kleine PRs unterteilen
✅ Auftrag, bei dem unabhängige Teilanalysen einen echten Mehrwert bringen
```

```text
❌ Einmalanweisung wie „Schreib das sauber um“
❌ Kurze interaktive Aufgabe
❌ Schwach getestetes Repository ohne Diff-Grenze
❌ Direkte Änderung kritischer Dateien ohne validierten Plan
```

In diesem Unterabschnitt bezeichnet `ultra` den [**Multiagent-Orchestrierungsmodus des Produkts** und nicht den Aufwand [`ultra`, den einige SDK [Codex jetzt darstellen. Es ist geeignet für unabhängige Komponenten ; vermeide ihn, wenn die Agenten im selben mutbaren Zustand schreiben oder wenn nur eine langsame Operation die Aufgabe beherrscht. Bei einer legacy-Anwendung beginnt die Kartierung, die Erstellung eines Schuldregisters, die Erstellung von Charakterisierungstests und die Aufteilung in Mikro-PRs. Beginnt nicht mit dem Schreiben von Code.

Mindest-Gabelit für eine Mission `ultra`:

```text
Du arbeitest als Team aus Reviewern und Agenten an einer Scala-Legacy-Anwendung.

Zu simulierende Rollen:
- Architekt für Altsysteme;
- Scala Tech Lead;
- Reviewer für defensive Sicherheit;
- QA / Test Engineer;
- skeptischer Maintainer.

Ziel:
[konkretes Ziel]

Vorgaben:
- keine Änderung des beobachtbaren Verhaltens ohne Validierung;
- für Änderungen an build.sbt, DB-Migrationen oder öffentlichen JSON-Verträgen zunächst stoppen;
- kleine PRs mit weniger als 300 geänderten Zeilen;
- Charakterisierungstests vor dem Refactoring;
- jede Schlussfolgerung muss die geprüften Dateien nennen;
- Fakten, Hypothesen und Empfehlungen unterscheiden.

Erwartete Ausgabe:
1. Übersicht über den betroffenen Bereich;
2. Risiken;
3. Liste technischer Schulden;
4. vorrangige Charakterisierungstests;
5. Plan für kleine PRs;
6. Vorschlag für den ersten PR, ohne ihn vor Freigabe des Plans umzusetzen.
```

<!-- section: s-27 -->
## Schnelle Modellauswahl-Matrix

```text
Kleine Entwicklungsaufgabe unter menschlicher Kontrolle → GPT‑6 Luna High / Sonnet 5.6 Medium
Lesender Worker oder Triage mit geringem Risiko → Haiku 5.5 / Qwen lokal / GPT‑6 Luna
Lokaler Patch mit mittlerem Beurteilungsaufwand → GPT‑6.1 Terra Medium
Standard-Issue von Anfang bis Ende → GPT‑6.2 Sol Medium
Durchgängige Bearbeitung durch Claude → Opus 5.6 Medium
Schwieriges Feature / schwieriger Bug → GPT‑6.2 Sol High oder Opus 5.6 High je nach Aufgabe
Schwerpunkt Architektur oder Ursachenanalyse → Opus 5.6 High
Unabhängiges Review → andere Modellfamilie als der Autor, standardmäßig Medium
Nachverfolgung eines PRs durch Codex → GPT‑6.2 Sol Medium (Goal / Heartbeat / Cloud)
Sol High unzureichend → GPT‑6.3 Astra Light
Opus High unzureichend → Opus 5.6 Extra, dann Fable 5.2 High
Lange sequenzielle Aufgabe > 30 min → Opus 5.6 High; Extra (`xhigh`) bei gemessenem Gewinn
Parallelisierbare Arbeit über die ganze Codebasis → GPT‑6.2 Sol Ultra, besonders bei leseintensiven Aufgaben
Höchste Frontier-Anforderungen → Astra Medium+ / Fable High bei nachgewiesenem Bedarf
```

Bei Claude decken vier Situationen den Großteil der Scala-Arbeit ab:

| Situation | Ausgangspunkt | Aufsicht | Eskalation |
|---|---|---|---|
| Kleine reproduzierbare Scala-Korrektur | **Sonnet 5.6 Medium** | Du bleibst eingebunden; ein roter Test wird grün | Opus 5.6 Medium, wenn die Ursache nicht lokal ist |
| Durchgängige Scala-Änderung | **Opus 5.6 Medium** | Freigegebener Plan, dann kompiliert und testet der Agent | High bei subtilen Invarianten oder Nebenläufigkeit; Extra nur bei gemessenem Gewinn |
| Schwierige Diagnose (Givens, Effekte, Nebenläufigkeit) | **Opus 5.6 High** | Hypothesen und Belege vor jedem Patch | GPT‑6.2 Sol High für eine unabhängige Hypothese; dann Opus Extra; dann Fable 5.2 High |
| Code-Review eines von Codex geschriebenen Diffs | **Opus 5.6 Medium**; Sonnet 5.6 Medium bei kleinem Diff | Ein Beleg pro Befund, menschliche Triage | High bei kritischem Risiko; Extra bringt keinen gemessenen Vorteil |

Hat Claude den Code geschrieben, übernimmt GPT‑6.2 Sol Medium das Review. Schritt 7 in Abschnitt 5 nennt die Messwerte
zum Review.

Praktische Regel:

```text
Der Senior steuert die Arbeit → schnelles und kostengünstiges Modell.
Der Agent steuert den gesamten Ablauf → Sol 6.2 oder Opus 5.6.
Das Verständnis ist wichtiger als der eigentliche Patch → Opus bevorzugen.
Die durchgängige Ausführung ist entscheidend → Sol 6.2 bevorzugen.
Das Modell stößt an seine Leistungsgrenze → Astra Light bei Codex; Opus Extra, dann Fable High bei Claude.
Ultra nur bei mehreren wirklich unabhängigen Teilproblemen.
```

<!-- section: s-28 -->
## Automatisches Routing von Entwicklungsaufgaben

Die Auswahlmatrix darf nicht nur manuell bleiben. Um zu vermeiden, dass Credits auf einfachen Aufgaben verbrannt werden oder umgekehrt, eine kritische Aufgabe an ein zu schwaches Modell zu senden, fügt einen expliziten Routing-Schritt vor jeder agentiellen Aufgabe hinzu.

Das Prinzip ist nicht, das intelligenteste Modell zu wählen, sondern das kleinste Modell, das mit einem akzeptablen Risiko ein messbares Ergebnis erzielen kann.

```text
Anfrage / Ticket / Stacktrace
→ Aufgabe klassifizieren
→ Schwierigkeit + Risiko einschätzen
→ kleinstes geeignetes Modell auswählen
→ mit begrenzten Berechtigungen ausführen
→ deterministische Tests ausführen
→ bei Fehlschlag eskalieren
→ Kosten / Qualität protokollieren
```

<!-- section: s-29 -->
### Empfohlene Architektur

```text
CLI / IDE / Ticket
→ task-classifier
→ context-builder
→ model-router
→ agent-runner
→ test-runner
→ reviewer
→ Kosten- und Qualitätsprotokoll
```

| Komponente          | Rolle                                                         | Empfohlenes Modell / Werkzeug                                                                             |
|--------------------|--------------------------------------------------------------|-------------------------------------------------------------------------------------------------------|
| `task-classifier`  | Aufgabe, Risiko und Schwierigkeit ordnen                 | **Jev** wenn der Ausgang geschlossen ist; Qwen lokal / Haiku, wenn eine offene Argumentation erforderlich ist         |
| `context-builder`  | Finden Sie nützliche Dateien, Beziehungen, Tests, Dokumente und Befehle | SourcebotScalaSemantic MCPCodebase-Memory MCP wenn polyglotte, rg, IntelliJ, Metals MCP, Context7   |
| `model-router`     | Wählen Sie das kleinste akzeptable Modell                      | Deterministische Regeln + Jev als probabilistisches Signal; OpenRouter nur für pünktliche Eskalation  |
| `agent-runner`     | Mit den richtigen Berechtigungen ausführen                         | Codex, Claude Code Subagenten, Aider, OpenCode, Qwen Code                                              |
| `test-runner`      | Deterministische Validierung                              | sbt, IntelliJ, Metals MCP, CI                                                                         |
| `reviewer` | Prüfen, ohne zu schreiben | Andere Modellfamilie als der Writer: Opus 5.6 Medium oder GPT‑6.2 Sol Medium; Astra/Fable nur bei kritischem Risiko |
| `cost-quality log` | Messen Sie Kosten, Qualität, Rücksendungen Bewertung und Wiederholungen            | Lokale Skripte, Follow-up-Tabelle                                                                      |

<!-- section: s-30 -->
### Jev: decision layer, non coding model

**[Jev 1.14 [`jev-1.14.0`** ist das aktuelle System One-Modell von TypeSafe AI. Es erzeugt weder Text noch Code: es erhält eine `state` und typisierte Fragen und gibt dann direkt probabilistische Entscheidungen zurück. Das richtige mentale Modell ist ein ** smart if Ÿberzeugt** : Offener Eintrag, vom Entwickler definierte Zweige.

| Primär | Verwendung                                                           |
|-----------|-----------------------------------------------------------------|
| `Choice`  | wählen Sie aus geschlossenen Optionen: Modell, Agent, Skill, Straße |
| `Score`   | auf einer geordneten Skala zu beachten: Risiko, Relevanz, Priorität   |
| `Noul`    | Einschätzung der Wahrscheinlichkeit, dass ein Vorschlag wahr ist            |

Jev 1.14 Kosten **$0.042/M tokens input** Die Standardregelung akzeptiert **64K tokens pro Anfrage** und **32K für `state` + die längste Frage** ; die Durchflussgrenzen hängen von der Organisation ab und werden in der Konsole gelesen. Ein längerer experimentellen Kontext und Bildeingänge existieren unter Bedingungen, ohne dass der Router zum Fehler wird. `jev-latest` Richtung `jev-1.14.0` : **Stecken Sie Version** Sobald Sie Schwellenwerte stufen, da die Änderung der Verteilung die Risikoschwellen ungültig machen kann.

> **OpenAI Entscheidungen API.** Endpoint `POST /v1/decisions`, jetzt in der Regel verfügbar auf `gpt-6-luna`, avec
> Typische Antworten `predicate`, `choice` und `score`. Bis **400 Fragen** können einen gleichen Eintrag teilen; Text,
> Strukturierte Bilder und Daten werden nach dem Feld unterstützt. Standardpreis: **$0.10/M tokens**, **$0.01/M
> Tokens aus gelesenem Cache**, keine Ausgaberechnung; Cache-Buchungen, lange Eingaben und Verarbeitungen
> Die Preise für Regionalbeihilfen sind in den einzelnen Regionen unterschiedlich. `task-classifier` und `model-router`, verglichen mit Decisions und Jev über die gleichen
> Fragen mit einer Kalibrierung pro Aufgabe und Risiko, nie auf dem einzigen Preis des Token.

In diesem Workflow sind die besten Kandidaten:

```text
✅ Aufgaben, Risiken und Schwierigkeitsgrade klassifizieren
✅ Modelle zuweisen: Luna / Sol / Astra / Sonnet / Opus / Fable
✅ Schrittweise passende Skills aus einem großen Katalog auswählen
✅ Ergebnisse von Subagenten sichten und die Relevanz von Kontext bewerten
✅ Themenwechsel erkennen und signalisieren, ob eine Kontextkomprimierung sinnvoll wäre
✅ Benachrichtigungen filtern und Entscheidungen markieren, die menschliche Aufmerksamkeit erfordern

❌ Scala-Code schreiben oder erklären
❌ Offene Architekturfragen und Ursachenanalysen
❌ Berechnungen, Zählungen oder Vergleiche von Datumsangaben
❌ Allein über Push, Deployment, Löschung, Secrets oder DB-Migration entscheiden
```

Empfohlene Architektur:

```text
Deterministische Regeln
→ Jev für häufige Entscheidungen mit klar abgegrenzten Optionen
→ Code kombiniert Wahrscheinlichkeiten + Schwellenwerte
→ generatives LLM bei offener Analyse oder zu niedriger Konfidenz
→ Mensch bei kritischen oder irreversiblen Aktionen
```

**Typ-Safe  ✓ okay.** Das Argument "zero Halluzinationen" bedeutet vor allem, dass Jev nicht aus einer Struktur oder einer Reihe von deklarierten Optionen heraus; es kann immer die falsche Option auswählen. **346 009 Abfragen / 37 Datasets** die Wahrscheinlichkeit `Choice` • die Berücksichtigung der wirtschaftlichen, sozialen und wirtschaftlichen Auswirkungen der Umstrukturierung der Wirtschaft; `0.5` ist schlecht für einige Binäraufgaben: Schwellen müssen **nach Aufgaben und Risiken maßgeschneidert**.

Drei Regeln für die Integration:

1. **Der Code behält die Autorität.** Deterministische Signale (`touches_security`, kritische Datei, zerstörerische Aktion) immer Vorrang vor Jev.
2. **Minimaler Zustand.** Jev wird auch er *Kontext rot* ; Filter vor dem Aufruf und nur die Entscheidung, die tatsächlich ändert.
3. **Teste die Stabilität.** Über `Choice`, die Optionen pünktlich neu ordnen; `jev-1.13` signalisieren eine mögliche Empfindlichkeit gegenüber der Bestellung, die auf `jev-1.14.0`. Le `state` adversarial kann auch die Antwort beeinflussen: Jev ist ein Signal, keine Sandbox.

<!-- section: s-31 -->
### Mindesteinstufung

Der Router muss eine strukturierte Entscheidung produzieren, keine freie Antwort. Beispiel für den erwarteten Ausgang:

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

**Signalhierarchie** : Deterministische Kriterien (`touches_*`, `expected_files`, diff Größe erwartet) sind die Auslöser *Primär* Routing und Klettern. Wenn Klassifizierung kommt von **Haiku/Qwen**, `confidence` reste une auto-estimation secondaire et mal calibrée. Si elle vient de **Jev**, verwendet Verteilung und `confidence` zurück, aber mit einem **nach Frage und Risikoniveau maßgeschneiderte Schwelle**nie ein `0.75` In beiden Fällen darf ein hohes Vertrauen niemals *Deklination* ein kritisches deterministisches Signal.

`reasoning_effort` muss je Oberfläche normalisiert werden: Claude nutzt `low | medium | high | xhigh | max` bei
kompatiblen Modellen, mit **Opus 5.6, Sonnet 5.6 und Haiku 5.5 auf `medium`** als Standard; Codex zeigt **Light |
Medium | High | Extra High | Ultra**, während die OpenAI-API je nach Modell die Werte
`low | medium | high | xhigh | max` anbietet. `multi_agent` bleibt eine eigene Orchestrierungsentscheidung. Der
Aufwand ist ein Hebel für Qualität und Kosten, aber eine höhere Stufe mit mäßigem Aufwand kann insgesamt günstiger
sein als eine bis zum Äußersten getriebene niedrigere Stufe.

<!-- section: s-32 -->
### Automatische Routing-Matrix

| Signal erkannt                                               | Ursprüngliches Modell                | Klettern                                                                      |
|--------------------------------------------------------------|-------------------------------|-------------------------------------------------------------------------------|
| Zusammenfassung, Triage, grep, einfache Logs | Haiku 5.5 / Qwen | Sonnet 5.6 Medium bei Mehrdeutigkeit |
| Boilerplate, DTO, Fixtures, mechanische Änderung | GPT‑6 Luna High | Sonnet 5.6 Medium bei subtilen Typen oder Fachdomäne |
| Einfacher Test oder lokaler Regressionstest | GPT‑6 Luna High | Sonnet 5.6 Medium bei wichtiger Fachregel |
| Integrationstests für einen bekannten Vertrag | Sonnet 5.6 Medium | Opus 5.6 Medium, wenn das Test-Harness erst erkundet werden muss |
| Gezielter Patch, der Mensch gibt die Richtung vor | Luna High / Sonnet 5.6 Medium | Sol 6.2 Light/Medium, wenn Erkundung nötig ist |
| Begrenzte Patch mit Zwischenurteil                      | GPT‑6.1 Terra Medium           | GPT‑6.2 Sol Medium, falls erforderlich |
| Begrenzte Gewerbefeature, 1 bis 5 Dateien                        | GPT‑6.2 Sol Medium            | Sol High wenn schwierig; Opus Medium review                                |
| Feature über 5 bis 10 Dateien mit Invarianten | Opus 5.6 Medium / GPT‑6.2 Sol High | Opus 5.6 High, wenn Architektur oder Ursachenanalyse überwiegt |
| Subtiler Scala-Bug, Implicits, Givens, Effekte | Opus 5.6 High | Sol High für eine unabhängige Hypothese; Opus Extra, dann Fable High bei unzureichender Fähigkeit |
| Begrenzte Migration über mehrere Module | GPT‑6.2 Sol High | Opus High im Review; Astra Light, wenn Sol an seine Grenzen stößt |
| Refactoring über die gesamte Codebasis | Opus 5.6 High | Extra bei gemessenem Gewinn; Fable High, wenn Opus Extra an seine Grenzen stößt |
| Review einer Codex-PR | Opus 5.6 Medium | High bei kritischem Risiko |
| Review einer PR Claude                                       | GPT‑6.2 Sol Medium            | High dann Astra Light wenn Risiko grenzen                                      |
| Unabhängige Überwachung einer PR Codex                               | GPT‑6.2 Sol Medium            | High so schwierig Diagnose; Sol 6.1 Medium wenn 6.2 nicht verfügbar             |
| Sicherheit / Auth / kritischer Vertrag | GPT‑6.3 Astra Light + Mensch | Astra Medium/High + Review durch Opus High |
| Unabhängige read-heavy Achsen                                 | GPT‑6.2 Sol Ultra             | Astra Ultra nur, wenn zusätzliche Kapazität wirklich benötigt wird |
| Änderung `build.sbt`, Abhängigkeiten, DB, Vertrag JSON öffentlich | Kein Selbstschreiben           | Plan + Humanvalidierung                                                     |

<!-- section: s-33 -->
### Eskalationspolitik

Das automatische Routing muss wie ein kontrollierter Wasserfall funktionieren:

```text
Überprüfbare Mikroschleife: Qwen / Haiku / GPT‑6 Luna High / Sonnet 5.6 Medium
→ durchgängige Verantwortung beim Agenten: GPT‑6.2 Sol Medium / Opus 5.6 Medium
→ anspruchsvolle Aufgabe: Sol High / Opus High
→ Grenze der Leistungsfähigkeit: Astra Light / Opus Extra, dann Fable High
→ höherer Aufwand nur, wenn das Modell leistungsfähig genug ist, aber die Analyse nicht ausreicht
→ Ultra nur bei parallelisierbarer Arbeit
→ Mensch
```

**Wechsle nicht einfach mitten in einem entgleisenden Gespräch das Modell.** Kommt der Fehlschlag aus einem
verunreinigten Verlauf (wiederholte falsche Hypothese, sich häufende Halluzinationen, Korrekturen, die neue Fehler
erzeugen), ist der Kontext selbst Teil des Problems. Vor dem Wechsel Sonnet 5.6 → Opus 5.6, Sol 6.2 → Astra oder Opus
5.6 → Fable 5.2:

```text
1. Schreibmodus stoppen.
2. HANDOFF.md erstellen: Ziel, Stand des Diffs, überprüfte Fakten, fehlgeschlagene Versuche, aktueller Fehler und offene Fragen.
3. Neue Sitzung nur mit Spezifikation + AGENTS.md + HANDOFF.md + relevanten Dateien/Diffs starten.
4. Wenn die Schwierigkeit es weiter rechtfertigt, in der neuen Sitzung auf ein stärkeres Modell wechseln.
```

Die Eskalation von **Kapazität** ist nützlich für ein eigentliches Problem; sie darf die Gesprächsschuld nicht von einer bereits verzerrten Sitzung tragen.

Steigen Sie automatisch, wenn:

```text
- ein kritisches deterministisches Signal liegt vor (sensible touches_*-Felder, Diff außerhalb der Vorgaben);
- vom LLM selbst angegebene Konfidenz < 0.75 oder Jevs Konfidenz unter dem kalibrierten Grenzwert für diese Entscheidung;
- derselbe Kompilierungsfehler tritt 2 Mal auf;
- gezielter Test schlägt nach 2 Korrekturen weiterhin fehl;
- Diff liegt außerhalb des Arbeitsumfangs;
- mehr Dateien geändert als vorgesehen;
- mehr als 300 unerwartete Diff-Zeilen;
- build.sbt, plugins.sbt, eine DB-Migration oder ein öffentlicher JSON-Vertrag ist betroffen;
- öffentliche API wurde geändert;
- der Router erkennt Risiken bei Sicherheit, Nebenläufigkeit, Performance oder Geld;
- das Modell meldet ausdrücklich hohe Unsicherheit;
- die geschätzten Fehlerkosten übersteigen die Kosten eines stärkeren Modells.
```

Unterbrechungen (ohne automatisch klettern) wenn:

```text
- max_cost_usd ist erreicht (lokales Budget);
- max_duration_minutes ist erreicht (Zeitlimit nach verstrichener Echtzeit):
  Eine agentenbasierte Sitzung, die in einer Schleife steckt, ist eine andere Fehlerart als eine gescheiterte Sitzung.
  Der Wechsel zu einem teureren Modell löst die Schleife nicht auf.
```

Automatisch deklicken, wenn:

```text
- rein textliche Aufgabe;
- kein Schreibmodus erforderlich;
- kein fachliches Risiko;
- weniger als 20 Zeilen erwartet;
- nur eine Datei;
- deterministisches Ziel;
- vorhandener, sehr gezielter Test;
- stabiler und im Projekt bereits bekannter Kontext.
```

<!-- section: s-34 -->
### Regeln für die Nichtautomatisierung

Lassen Sie nie einen Router entscheiden, eine Schrift auf:

```text
- build.sbt;
- plugins.sbt;
- resolvers;
- Abhängigkeitsversionen;
- DB-Migrationen;
- öffentliche JSON-Verträge;
- Sicherheit;
- Authentifizierung;
- Autorisierung;
- Nebenläufigkeit;
- Geldverwaltung;
- Datenlöschung;
- Deployment- oder Infrastrukturskripte.
```

In diesen Fällen kann der Router nur Folgendes vorschlagen:

```text
- empfohlenes Modell;
- Plan;
- voraussichtlich betroffene Dateien;
- auszuführende Tests;
- Risiken;
- Abbruchregel.
```

<!-- section: s-35 -->
### Empfohlene Subagenten Claude Code

**Kalibrierung Codex.** Für einen Elternteil GPT‑6.2 Sol or GPT‑6.3 Astra, geh mit dem gleichen Modell und der gleichen Anstrengung für Subagenten (offizielle Empfehlung OpenAI) Dann kümmere dich um die tatsächlich mechanischen Aufgaben mit kontrollierter Ausgabe: Luna/Haiku für Grap, Extraktion, Logs und Zusammenfassungen; Sol/Opus für Invarianten, Architektur und Root Ursache. Das gleiche Messprinzip gilt für Claude. Ein Reviewer der anderen Familie bleibt eine unabhängige Sitzung, kein billiger Worker des Autors.

Claude Code ist der beste Ort, um dieses Routing auf den Alltag anzuwenden, da Subagenten ihren eigenen Kontext, ihre Werkzeuge und ihre Berechtigungen haben können.

```text
researcher
- Modell: Haiku / Qwen, wenn extern
- Modus: nur lesend
- Rolle: Dateien, Verwendungen, Tests und Dokumentation finden

scala-implementer
- Modell: Sonnet 5.6 `medium`
- Modus: Schreibzugriff auf das Repository begrenzt
- Rolle: abgegrenzte Aufgaben nach einem klaren Plan umsetzen

hard-debugger
- Modell: Opus 5.6 `high`
- Modus: begrenzter Schreibzugriff, Plan erforderlich
- Rolle: subtile Scala-Fehler, Implicits, Effekte und schwer auffindbare Ursachen

migration-planner
- Modell: Opus 5.6 `high`; `xhigh`, dann Fable 5.2 `high`, wenn Opus an seine Grenzen stößt
- Modus: erst planen, eigener Worktree
- Rolle: modulübergreifende Migrationen, längere Refactorings und Strategie zur Aufteilung
- Hinweis: Dynamic Workflows (Opus 5.6 + viele parallele Subagenten) prüfen
  als Alternative zum Einsatz eines einzelnen Fable-Agenten bei Migrationen über die gesamte Codebasis

reviewer
- Modell: Codex / GPT‑6.2 Sol `medium`; Astra `light` bei kritischen Aufgaben
- Modus: kein Schreibzugriff
- Rolle: unabhängiges Review, Einstufung als blockierend / wichtig / optional

pr-summarizer
- Modell: Qwen / GPT‑6 Luna
- Modus: kein Schreibzugriff
- Rolle: PR-Zusammenfassungen, Release Notes, abschließende Checkliste
```

<!-- section: s-36 -->
#### Kontextisolation: Hauptrolle von Subagenten bei langen Aufgaben

Der Gewinn der Subagenten ist nicht nur Parallelität. **Fenster mit frischer und isolierter Umgebung** ; der Elternteil braucht daher keine Suchanfragen, Logs, entfernte Dateien und Sackgassen aus jeder Unteraufgabe zu sammeln. Diese Isolierung schützt den Hauptkontext vor dem *Kontext rot*.

Die empfohlene Aufteilung ist:

```text
HAUPTAGENT
- Ziel
- Vorgaben und Nicht-Ziele
- validierter Plan
- getroffene Entscheidungen
- aktueller Diff
- wesentliche Belege
- offene Risiken

SUBAGENTEN
- zahlreiche Dateien erkunden
- Suche mit Sourcebot / rg
- Aufrufpfade, Hierarchien, Verwendungen und Given-Ketten über ScalaSemantic
- sprachübergreifendes Strukturdiagramm über Codebase-Memory, wenn Java/Kotlin/Scala gemeinsam vorkommen
- Typen / Givens / Diagnosen live über Metals untersuchen
- externe Dokumentation
- umfangreiche Logs und Testsuiten
- Übersicht über ein Legacy-Modul
```

Entscheidungsregel:

```text
Sind die Details dieser Teilaufgabe nach ihrem Abschluss noch für den Hauptagenten relevant?

NEIN → isolierter Subagent
JA → im Kontext des Hauptagenten behalten
```

Die Übertragungsnachricht muss ein **Vertrag** sein, da der Subagent nicht von der gesamten Geschichte des Elterngesprächs abhängig sein darf:

```text
Auftrag:
[genauer Umfang]

Modus:
nur lesend / begrenzter Schreibzugriff

Untersuche:
[genaue Fragen]

Nicht bearbeiten:
[außerhalb des Umfangs]

Gib nur Folgendes zurück:
1. Schlussfolgerung;
2. Belege im Format file:line;
3. relevante Tests oder Befehle;
4. verbleibende Unsicherheiten.

Zielumfang: < 1–2K Tokens.
```

Die Rücksendung ist eine Schnittstelle, keine Transkription. Wenn ein Subagent 80K tokens liest und zurückgibt [1,5]K, ist die Isolierung nützlich; wenn er 10K liest und 8K zurückgibt, hat er vor allem das Geräusch verschoben. Eine einfache Metrik für lange Aufgaben ist:

```text
isolation_ratio
= vom Subagenten verbrauchte Tokens
/ an den Hauptagenten zurückgegebene Tokens
```

Der richtige Pattern ist also **map → reduce** : plusieurs workers spécialisés dépensent du contexte localement, puis le parent synthétise quelques résultats courts. Évite l'anti-pattern inverse — sept agents qui lisent chacun le repo et renvoient des rapports de dix pages — qui recrée le *Kontext rot* im Wurzelkontext.

Für **ton workflow solo Scala** behandelt das Fan-out auch als Budget für Tokens/Quoten:

```text
Standard                          → 1 aktiver Agent
2 unabhängige Untersuchungen      → 2 rein lesende Subagenten
2 unabhängige User Stories        → anfangs höchstens 2 implementierende Agenten (WIP zählt PRs im Review mit)
3+ parallele Sitzungen            → nur bei gemessenem Vorteil und nachgewiesener Review-Kapazität
Implementierung                   → stets nur 1 Agent pro Branch / PR / Worktree
```

Logge mindestens `parallel_sessions_peak`, `subagent_count` und `subagent_tokens`. Ein Subagent schützt den Kontext des Elternteils, lädt aber seinen eigenen Kontext auf: Er ist also niemals kostenlos        ✓. Wenn er keine nützliche Isolierung oder wirklich parallele Arbeit bringt, startet er ihn nicht.

Für die Koordination bevorzugt ** Sterntopologie[**: Der Elternteil überträgt unabhängige Verträge und fasst die Rückkehrer zusammen. Vermeidet Teams, in denen die Agenten frei miteinander reden, eine E-Mailbox teilen oder sich selbst einen mutbaren Status zuteilen. In diesem Leitfaden muss der Koordinator ein einfacher ** Delegator bleiben**, kein soziales System von Agenten.

> **Orchestrierung Claude Code** : **Agent View** dient der Überwachung mehrerer Sitzungen und Aufgaben;
> **Agent Teams** ermöglicht die Zusammenarbeit zwischen den Gremien , bleibt jedoch experimentell . **Ultrareview** ist eine Cloud-Review
> Multiagent en research preview. **Remote Control** ermöglicht die Überwachung einer lokalen Sitzung von einem anderen Gerät aus
> während die Ausführung und die MCP auf der lokalen Maschine. Diese Oberflächen ergänzen die Subagenten; sie nicht
> ändern
> nicht die Regel ✓ nur ein Writer von worktree ✓.

> **Mod `You should know` (2.1.287+)** : `cc-plugin-you-should-know` startet eine Side Agent während langer Aufgaben
> und zeigt die Elemente, die du oder Claude vermissen könntest, über dem Schnellen an. Es ist ** standardmäßig deaktiviert[** und
> sťactive via `/plugin enable cc-plugin-you-should-know@builtin`. Behandle es als opportunistisches Wachsignal,
> nie wie ein unabhängiger Reviewer, ein Orakel oder ein Gate: seine Bemerkungen müssen noch mit einem Beweis verbunden werden,
> einen nachprüfbaren Test oder Diff.

> **Claude Code 2.1.27x: Feinere Isolierung.** Seit 2.1.277, ein Subagent benutzerdefiniert oder von einem Plugin zur Verfügung gestellt kann
> Erklärung `omitClaudeMd` nicht laden `CLAUDE.md` Benutzer, Projekt und Lokal; die Politik verwaltet
> • die Veröffentlichung der Ergebnisse der Studie über die Entwicklung der Forschung und Entwicklung in der Europäischen Gemeinschaft;
> bereits den gesamten Kontext erforderlich. Die gleiche Version ermöglicht es, `allowed_domains` an einen Befehl zu binden
> Bash/PowerShell/Monitor: Die Netzwerköffnung gilt für diesen Befehl, nicht für die gesamte Sitzung. Dies ** bestätigt[**
> und
> Mindestanforderungen an Subagent ✓ und Mindestberechtigungen pro Teilaufgabe
> Projektkontext für einen Implementer, der es braucht.
>
> Seit 2.1.278, verwendet der Auto-Modus standardmäßig ein **Serverseite klassifizieren** auf kompatiblen Flächen und
> Anthropic
> gibt an, dass diese Klassifizierung keine Klassifizierungskosten hinzufügt; `/status` gibt an, ob `Auto mode server` aktiv ist.
> Dies reduziert ein overhead Routing, nicht die Anforderungen an die Genehmigung oder review. Schließlich, Plugins und Skills
> werden selbst zu testbaren Artefakten: `claude plugin eval` (2.1.269) führt eine Reihe von scored-Evaluierungen aus
> und reproduzierbar mit Ausgang JSON/HTML, während `/skill-doctor` hilft, beladene, aber unnötige Skills zu erkennen.
> Eine dauerhafte Änderung von Plugin oder skill muss daher durch eval + review vor der Promotion gehen.
>
> Die folgenden Versionen fügen zwei zusätzliche Werkzeuge hinzu, um das Driften der Harnesen zu vermeiden. Seit **2.1.283**,
> `/doctor prompt-audit` (alias `/checkup prompt-audit`) oudite `CLAUDE.md`, skills, Agenten und Befehle zur Identifizierung
> und
> Anweisungen, die veraltet oder widersprüchlich geworden sind, nachdem die Modellgeneration geändert wurde.
> nicht-interaktiv, **`--bare`** wird jetzt als Mittel zum Starten eines Mindestgurtes dokumentiert: nicht
> Selbst-Discovery von Hooks/Plugins/MCP/Speicher/Anweisungen und seit [2.1.286 nur Server MCP
> Namen sind verbunden, ohne Systemrückrufe oder Hintergrundaufgaben. Benutze `--bare` für **Evals und Skripte
> reproduzierbar**, nicht als Standard-Tagesmodus.

<!-- section: s-37 -->
### OpenRouter für das gelegentliche Routing API

In **dieses Solo-Workflow** braucht das Haupt-Routing keinen Gateway API. Die fünf täglichen Pfade haben bereits ihre eigene Oberfläche und ihr eigenes Budget:

```text
Claude Code        → Claude-Max-Abonnement
Codex              → ChatGPT-Abonnement
Qwen lokal         → MLX / llama.cpp / lokaler Endpunkt
GitHub Copilot     → GitHub-Copilot-Abonnement
JetBrains AI       → JetBrains-AI-Abonnement
```

Notwendigkeit API Rest ist **Ausnahme** : wenn Claude Code und Codex bleiben blockiert und wollen eine Meinung aus einer anderen Familie von Modellen, zum Beispiel **GLM, Kimi, Gemini, Grok oder ein neues Modell zu bewerten**. In diesem Fall **OpenRouter ist der beste Fehler** : nur ein Schlüssel, kein Server zu halten, schneller Zugriff auf viele Modelle und Vorseher, zentrale Rechnungsstellung und Verfügbarkeit Fallback.

```text
Anhaltende Blockade
→ den mindestens nötigen Kontext extrahieren
→ OpenRouter
   ├── GLM
   ├── Kimi
   ├── Gemini
   ├── Grok
   └── neues Modell für einen Test
→ die Analyse mit Claude / Codex vergleichen
→ der Mensch entscheidet
```

**Fahren Sie nicht automatisch die tägliche Arbeit in Richtung OpenRouter.** Die Wahl des Rettungsmodells muss explizit bleiben: Ziel ist es, eine andere Perspektive zu erhalten, nicht, einen Router still wählen zu lassen, eine andere Familie zu wählen.

<!-- section: s-38 -->
#### Fallbacks: Vorschau ja, Vorlage nicht standardmäßig

OpenRouter kann automatisch zwischen den Vorgesetzten wechseln. Für diesen Leitfaden, unterscheidet zwei Ebenen:

```text
Gleiches Modell, Anbieter A nicht verfügbar
→ gleiches Modell, Anbieter B
→ JA: ausfallsicher, ohne die Art des Reviews zu ändern

GLM nicht verfügbar
→ Gemini
→ Kimi
→ Grok
→ standardmäßig NEIN: Ein Modellwechsel muss sichtbar und beabsichtigt bleiben
```

Für eine technische Untersuchung, also logge immer **das tatsächlich verwendete Modell**. Ein Fallback zwischen Modellen kann den Grund für die Abweichung einer Schlussfolgerung von Claude oder Codex.

<!-- section: s-39 -->
#### Qwen local : Bleib direkt

Nicht hinzufügen OpenRouter nur zur Vereinheitlichung Qwen. `llama.cpp`, MLX oder das lokale Harness können bereits ein Endpoint OpenAISolange es nur ein oder zwei lokale Modelle gibt, bringt die zusätzliche Schicht nicht genügend Wert:

```text
Qwen lokal
→ llama-server / MLX
→ Qwen Code / OpenCode / lokales Skript
```

<!-- section: s-40 -->
#### Vertraulichkeit mit einem Aggregator

Über OpenRouter zugängliche Vorseher können unterschiedliche Haltungsrichtlinien haben. Für sensiblen Berufscode:

```text
- standardmäßig nie das gesamte Repository senden;
- einen minimalen reproduzierbaren Fall, einige Typen oder Methoden, den Stacktrace und den gezielten Test bevorzugen;
- den fachlichen Kontext nach Möglichkeit anonymisieren;
- gezielt Anbieter wählen, die die Vorgaben des Projekts zur Datenaufbewahrung erfüllen;
- besonders sensiblen Code lokal oder bei bereits genehmigten Direktanbietern behalten.
```

<!-- section: s-41 -->
### Zu loggende Metriken

Der Router muss auf reale Daten eingestellt werden, nicht auf Intuition. Für jede agentielle Aufgabe, Blog:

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

Nach zwei Wochen werden die Schwellenwerte angepasst:

```text
- wenn Qwen bei einer Aufgabenart oft scheitert, weise sie direkt Sonnet zu;
- wenn Sonnet eine Aufgabenart ohne Review-Rückmeldungen bewältigt, vermeide Opus;
- wenn Opus die Korrekturschleifen stark verkürzt, behalte es für diese Aufgabenart bei;
- wenn Opus `xhigh/max` dort ausreicht, wo du bisher Fable eingesetzt hast, gehe auf Opus zurück;
- wenn Fable die menschliche Nacharbeit nicht verringert, setze es nur für wirklich lange Sitzungen ein;
- wenn `max` nur optionale Anmerkungen findet, gehe auf `high` oder `medium` zurück.
```

<!-- section: s-42 -->
### Minimale Router-Prompt (Generativer Fallback)

Doch. Jev ist verfügbar und dass die Ausgänge geschlossen sind, bevorzugt `Choice` / `Score` / `Noul` Die folgenden Quittungen sind nützlich, wenn eine offene Argumentation erforderlich ist oder als Vergleichsbasis verwendet wird.

```text
Du weist Softwareentwicklungsaufgaben für ein Scala/Java/Play/Spark-Projekt geeigneten Modellen zu.

Analysiere die folgende Anfrage und gib ausschließlich gültiges JSON aus.

Ziel: Wähle das kleinste Modell, das bei vertretbarem Risiko ein merge-fähiges Ergebnis liefert.

Berücksichtige:
- Aufgabenart;
- Schwierigkeit;
- fachliches Risiko;
- wahrscheinliche Größe des Diffs;
- wahrscheinliche Anzahl betroffener Dateien;
- Bedarf an Schreibzugriff;
- Bedarf an externer Dokumentation;
- Scala-spezifische Risiken: Implicits, Givens, Effekte, JSON-Serialisierung;
- kritische Dateien und Themen: build.sbt, DB-Migrationen, Authentifizierung, Sicherheit, Nebenläufigkeit und Geld;
- Modell, Reasoning-Aufwand und bei Bedarf Modus `pro` oder mehrere Agenten (`ultra` in der Produktoberfläche);
- Kosten- und Laufzeitgrenze;
- Eskalationsregel;
- Abbruchbedingungen.

Deterministische Signale (kritische Dateien, Diff-Größe) haben Vorrang vor deiner eigenen Konfidenz.

Anfrage:
[ANFRAGE EINFÜGEN]

Verfügbarer Kontext:
[DATEIEN, STACKTRACE, DIFF-STATISTIK ODER ZUSAMMENFASSUNG EINFÜGEN]
```

<!-- section: s-43 -->
### Leitprinzip des Routing

```text
Der Router sucht nicht nach dem intelligentesten Modell.
Er wählt das kostengünstigste Modell, das einen merge-fähigen Diff liefern kann.
Bei steigendem Risiko oder wachsender Unsicherheit greift eine explizite Eskalationsregel.
```

<!-- section: s-44 -->
## Auswirkungen auf den monatlichen Haushalt

*(Richtwert ab Tarifen) API Standard; Abonnement und Quote konvertieren nicht mechanisch in Dollar API)*

| Muster              |           Preis API input/output / M | Volumenempfehlung                                                                          |
|---------------------|------------------------------------:|---------------------------------------------------------------------------------------------------|
| Qwen lokal          |                                   0 | Voranalyse und sichere Aufgaben nach Volumen                                                             |
| **Jev 1.14**        | **$[$0.042/M input ; kostenloses Output** | Decision layer: Klassifizierung, Routing, Scoring und Auswahl von Hochfrequenz-Skills        |
| **GPT‑6 Luna**      |                   **$0.10 / $0.50** | Micro-dev Codex, Workers, Sortieren, einfache Tests                                                   |
| **Haiku 5.5**       |                   **$0.10 / $0.50** | Subagent, Sortieren; Schritt ×5 wenn input > 100K ; mass `medium` konfigurierbar                        |
| **GPT‑6.2 Sol**     |                        **$2 / $10** | Fehler Codex agentisch; ausgezeichnete Leistung vor Astra                                 |
| **Sonnet 5.6** | **$2 / $10** | Claude-Standard für kleine Entwicklungsaufgaben; `medium` für klar spezifizierte agentenbasierte Entwicklung |
| **Opus 5.6** | **$4 / $20** | Agentischer Claude-Standard mit `medium`; `high` für schwierige Aufgaben |
| **GPT‑6.3 Astra**   |                        **$8 / $40** | Kapazität Klettern; Starten Sie bei Light                                                          |
| **Fable 5.2** | **$8 / $40** | Claude-Frontier; nach gemessenem Scheitern von Opus 5.6 Extra mit High beginnen |
| Extra / Max / Ultra |                            Variable | Nur nach Maß verwenden: Mehr Aufwand bedeutet nicht mehr Kosten pro abgeschlossene Aufgabe |

> **Der Preis pro Token ist nicht der TCO.** Sonnet 5.6 kostet pro Token halb so viel wie Opus 5.6. Dennoch
> schneidet im Index aus dem Anthropic-Abschnitt Opus 5.6 `medium` bei ähnlichen Kosten pro Aufgabe besser ab
> als Sonnet 5.6 `xhigh`: Ein günstigeres Modell, das mehr sucht, erneut liest und zurückgeht, kann am Ende
> genauso viel kosten. Der lokale Benchmark muss daher **Kosten pro akzeptierter Änderung**, Wiederholungen und
> menschliche Minuten messen. Vergleiche im Abo den von `/usage` angezeigten Verbrauch, nicht diese API-Preise.

<!-- section: s-45 -->
## Regel gegen Kreditverbrennungen

Starte Fable 5.2, GPT‑6.3 Astra, Opus 5.6 `Extra/Max` oder einen teuren Modus `Ultra` nur, wenn du Folgendes liefern
kannst:

```text
- konkretes Ziel;
- Vorgaben;
- voraussichtlich betroffene Dateien oder Module;
- Akzeptanzkriterien;
- auszuführende Tests;
- Nicht-Ziele;
- ausdrückliche Grenze für den Diff;
- Kosten- und Laufzeitgrenze;
- Abbruchregel.
```

Ein sehr starkes Modell auf einer schnellen Unschärfe produziert kein gutes Ergebnis: es erzeugt eine teurere Drift.

> **Durchsetzbare Obergrenzen statt bloßer Disziplin.** Mehrere Einstellungen von Claude Code machen aus dieser Regel
> eine Schutzmaßnahme: `maxEffortLevel` begrenzt den Aufwand bei allen Providern; eine Deny-Regel für einen
> Werkzeugparameter (zum Beispiel `Agent(model:opus)`) verhindert, dass ein Subagent mit einem teuren Modell startet;
> `CLAUDE_CODE_SUBAGENT_MODEL` legt das Modell der Subagenten fest; `fallbackModel` nennt bis zu drei Ersatzmodelle,
> die der Reihe nach versucht werden (protokollieren, siehe oben); `/usage` schlüsselt den Verbrauch nach Skill,
> Subagent, Plugin und MCP-Server auf; und Hooks sehen den aktuellen Aufwand über `$CLAUDE_EFFORT`. In der API geben
> **Task Budgets** (Beta `task-budgets-2026-03-13`, `output_config.task_budget`) dem Modell ein Token-Budget für die
> gesamte Agentenschleife: Es ist ein **Richtwert**, keine Obergrenze, und muss durch `max_tokens` und eine Obergrenze
> im Client ergänzt werden; sein Wert ist Teil des erzeugten Prompts, eine Änderung macht daher den Cache ungültig.
> Prüfe in der Dokumentation die Liste der unterstützten Modelle, bevor du es mit Fable 5.2 oder Opus 5.6 nutzt.

<!-- section: s-46 -->
#### Vor-Flight-Checklist vor jeder Aufgabe > $2 geschätzter Kosten

Gehe diese Checkliste durch, bevor du Fable 5.2, GPT‑6.3 Astra, Opus 5.6 mit hohem Aufwand oder eine
Multi-Agent-Sitzung startest. Jedes nicht abgehakte Feld ist ein Grund, NICHT zu starten und Modell oder Umfang zu
verkleinern.

□ Zielsetzung 1 Satz mit Aktionsverb □ Nicht-erläuterte Ziele (mindestens 2) □ Betroffene Dateien/Module (genaue Pfade) □ Prüfbares Akzeptanzkriterium □ Gezielter Testbefehl bereit ausgeführt werden □ Diff maximal zulässig festgelegt (z.B.: < 300 Zeilen) □ Feste Kostenobergrenze (z.B. $5) und die Dauerobergrenze (z.B.: 30 min) □ Urteil des Gerichts erster Instanz (Stopp, wenn [Bedingung]]) □ Der Plan wurde von Menschen vor dem Write-Modus validiert □ Dedizierte Worktree erstellt, wenn die Aufgabe > berührt 5 Dateien □ Mindestsituation vorbereitet (keine "alle Wiederholung")

Schnelle Kostenschätzung (in der Größenordnung):

| Aufgabe               | Muster      | Geschätzte Tokens      | Geschätzte Kosten |
|---------------------|-------------|---------------------|-------------|
| Feature 3 Dateien  | Sonnet 5.6  | ~20K in / ~5K out   | ~$0.09      |
| Multimodul-Bug   | Opus 5.6    | ~50K in / ~10K out  | ~$0.40      |
| Migration framework | Fable 5.2   | ~200K in / ~50K out | ~$3.60      |
| Astra-Audit max     | GPT‑6.3 Astra | ~100K in / ~20K out | ~$1.60      |

Wenn die geschätzten Kosten 3x die Kosten des niedrigeren Modells für dieselbe Aufgabe übersteigen, muss die Qualitätsdifferenz durch das Risiko gerechtfertigt werden. "Intelligenter" ist keine Rechtfertigung.
---

