<!-- section: chapter -->
# 7A. Integrating LLMs in functional Scala

When an LLM becomes a dependency of your *product* rather than just your development workflow, treat it like any other external service. Give it an abstract interface and typed errors, isolate effects at the boundary, and make it testable.

<!-- section: s-1 -->
## Overview of approaches (June 2026)

| Approach                         | Libraries                         | Strengths                                           | Limitations                                             |
|----------------------------------|-----------------------------------|-----------------------------------------------------|---------------------------------------------------------|
| Low-level HTTP client            | `sttp` + `circe` (or `zio-http`)  | Full control, no heavy dependencies, fine-grained caching | You write everything yourself: retry, streaming, tool_use |
| Dedicated API wrapper            | `sttp-openai`                     | Typed endpoints, maintained by SoftwareMill         | Covers OpenAI and compatible APIs; Anthropic needs a separate client |
| JVM ecosystem                    | `langchain4j` (Java, callable)    | Agents, RAG, memory, many integrations              | Very Java-oriented API; mediocre Scala ergonomics       |
| Contract-based client generation | `smithy4s` (if a Smithy spec exists) | Typed client and server, generated docs          | Requires a maintained Smithy spec, which is rare for LLMs |

Recommendation: for a Scala backend, a **low-level sttp client plus your own abstraction** almost always beats a general-purpose agent framework. LLM APIs are plain JSON-over-HTTP APIs. The value lies in *your* domain typing, not in a generic abstraction.

<!-- section: s-2 -->
## Structuring a generic `LlmClient[F[_]]`

```scala
import io.circe.Decoder

opaque type ModelId = String
object ModelId:
  def apply(s: String): ModelId = s
  val sonnet: ModelId = "claude-sonnet-5-5"
  val haiku:  ModelId = "claude-haiku-5-5"

final case class Prompt(system: String, user: String)
final case class Usage(inputTokens: Int, outputTokens: Int, cacheReadTokens: Int)
final case class Completion(text: String, usage: Usage)

// L'interface ne mentionne ni HTTP, ni JSON, ni fournisseur :
// elle est mockable dans les tests et substituable (Anthropic, Qwen local).
trait LlmClient[F[_]]:
  def complete(model: ModelId, prompt: Prompt, maxTokens: Int = 1024): F[Completion]
  def completeAs[A: Decoder](model: ModelId, prompt: Prompt): F[A]
```

```scala
import zio.*

// Implémentation ZIO câblée en ZLayer — la version Cats Effect est un Resource + trait identique
final case class AnthropicConfig(apiKey: String, baseUrl: String = "https://api.anthropic.com")

object AnthropicLlmClient:
  val layer: ZLayer[AnthropicConfig, Nothing, LlmClient[Task]] =
    ZLayer.scoped {
      for
        config  <- ZIO.service[AnthropicConfig]
        backend <- sttp.client3.httpclient.zio.HttpClientZioBackend.scoped().orDie
      yield new AnthropicLlmClientLive(config, backend)
    }
```

In tests, swap in a deterministic implementation (an `LlmClient` that replays recorded responses). The business logic around the LLM can then be tested with no network, no cost, and no flakiness.

<!-- NEW SECTION -->

