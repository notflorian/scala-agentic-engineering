<!-- section: chapter -->
# 3. Model selection and routing

<!-- section: s-1 -->
## Simple rule

```text
Qwen / Haiku prepare and filter.
Micro-development with close human oversight → GPT‑6 Luna High or Sonnet 5.5 Medium.
End-to-end agentic coding → GPT‑6.2 Sol Medium or Opus 5.5 Medium.
Difficult debugging / architecture → Opus 5.5 High or GPT‑6.2 Sol High.
Occasional frontier work → GPT‑6.2 Astra Light or Fable 5.2 Low before blindly maxing out effort on the lower-tier model.
One writer per worktree.
The other model family reviews or challenges the work without automatically duplicating the entire workflow.
Use Ultra / multi-agent only when the subproblems are genuinely independent.
IntelliJ validates.
You decide.
```

Routing must minimize the **cost of the completed task**, not the price of the first call:

```text
expected total effort
= discovery + implementation + verification
+ probability of rework × cost of rework
+ coordination cost
```

A more expensive model can therefore be the best buy if it avoids a wrong exploration path, several unnecessary diffs, and CI loops. Conversely, when a senior developer drives a micro-loop, Luna, Sonnet, or Haiku win as soon as errors surface within a few minutes.

*Never delegate version updates in `build.sbt` without requiring the agent to first query an MCP server, Context7, Maven Central, or the official documentation. Library names and versions are exactly the kind of information models hallucinate when they work without context.*

<!-- section: s-2 -->
## Routing matrix

| Task                                                     | Mode         | Recommended primary agent                    | Useful second pass                             | Why                                                                                |
|----------------------------------------------------------|--------------|----------------------------------------------|------------------------------------------------|------------------------------------------------------------------------------------|
| Summarize a module, grep, usages, simple logs            | Micro-dev    | **Haiku 5.5** or local Qwen                  | None unless ambiguous                          | High-frequency reading, low risk                                                   |
| Precise mechanical change, boilerplate, renaming         | Micro-dev    | **GPT‑6 Luna High**                          | Sonnet 5.5 Medium if types are subtle          | Very cost-effective while the human keeps control of direction                     |
| Write a simple test from known behavior                  | Micro-dev    | **GPT‑6 Luna High**                          | Sonnet 5.5 Medium if the business rule is rich | Output is easy to verify                                                           |
| Stack trace or specific failure                          | Micro-dev    | **Sonnet 5.5 Medium**                        | Luna High to apply a bounded patch             | Sonnet brings more understanding without paying for Opus                           |
| Small reproduced bug, known scope                        | Micro-dev    | **Sonnet 5.5 Medium**                        | Luna High for tests or mechanical edits        | Short loops, immediate feedback                                                    |
| Local patch, non-trivial types or invariants             | Micro-dev    | **GPT‑6.1 Terra Medium**                     | GPT‑6.2 Sol Medium if exploration is needed    | Intermediate tier, to be measured on bounded patches |
| Small local refactor                                     | Micro-dev    | **Sonnet 5.5 Medium**                        | Luna High for mechanical verification          | The senior developer keeps ownership of the architecture                           |
| Targeted review of a small diff                          | Verification | **GPT‑6.2 Sol Light**                        | Sonnet 5.5 Medium if a second opinion helps    | More judgment than a worker, without paying for a full agentic review              |
| Complete standard issue, clear spec                      | Agentic      | **GPT‑6.2 Sol Medium**                       | **Opus 5.5 Medium** for review                 | Best Codex default for exploration → patch → tests → PR                            |
| Normal multi-file feature                                | Agentic      | **GPT‑6.2 Sol Medium**                       | Opus 5.5 Medium for review                     | End-to-end ownership at a contained cost                                           |
| Complex feature, several layers                          | Agentic      | **GPT‑6.2 Sol High**                         | Opus 5.5 Medium/High                           | More planning and verification                                                     |
| Architecture or migration choice                         | Agentic      | **Opus 5.5 High**                            | Sol Medium to challenge the plan               | Judgment matters more than code output                                             |
| Unknown root cause / subtle Scala bug                    | Agentic      | **Opus 5.5 High**                            | Sol Medium/High for an independent hypothesis  | Understanding the problem costs more than the patch                                |
| Concurrency, async, hard flaky test                      | Agentic      | **Opus 5.5 High**                            | Sol High if the first lead fails               | Reduces the risk of anchoring on a wrong cause                                     |
| Migration / public compatibility                         | Agentic      | **GPT‑6.2 Sol High**                         | Opus 5.5 High for a conceptual review          | Disciplined execution + an independent second judgment                             |
| Large cross-cutting refactor                             | Agentic      | **Opus 5.5 High**                            | Sol Medium/High for review                     | Opus for overall consistency; Sol to expose blind spots                            |
| Normal review of a PR written by Codex                   | Verification | **Opus 5.5 Medium**                          | None unless there is a critical finding        | Fresh context and a different model family                                         |
| Normal review of a PR written by Claude                  | Verification | **GPT‑6.2 Sol Medium**                       | None unless there is a critical finding        | Author/reviewer symmetry                                                           |
| Review of architecture, invariants, edge cases           | Verification | **Opus 5.5 High**                            | Astra Light if the stakes are especially high  | Look for conceptual errors rather than just rereading the diff                     |
| Security, auth, critical contract                        | Critical     | **GPT‑6.2 Astra Light**                        | Opus 5.5 High as reviewer                      | Buy the higher capability without jumping straight to extreme effort               |
| Highly ambiguous problem, end-to-end judgment            | Frontier     | **GPT‑6.2 Astra Light**                        | Opus 5.5 High to critique the plan             | Judgment matters more than the size of the diff                                    |
| Very hard decision in the middle of a normal task        | Advisor      | **Fable 5.2 Low**                            | Sol/Opus stays the executor                    | Buy frontier judgment on demand without handing over the whole task                |
| Sol High fails on a capability limit                     | Escalation   | **GPT‑6.2 Astra Light**                        | Medium/High only if needed                     | Switching tiers can cost less than a prolonged Sol Extra High run                  |
| Opus High fails on a capability limit                    | Escalation   | **Fable 5.2 Low**                            | Sol/Astra to challenge                         | Same logic: a low-effort frontier model before the lower tier at maximum effort   |
| Simple CI failure after a correct implementation         | Recovery     | **GPT‑6 Luna High** or **Sonnet 5.5 Medium** | Escalate only for a conceptual problem         | Do not pay for Sol/Opus to make a local, verifiable fix                            |
| Autonomous post-PR follow-up (CI, review, mergeability)  | Recovery     | **GPT‑6.2 Sol Medium**                      | High if the root cause is hard; Sol 6.1 as fallback | Goal mode, Heartbeats, or Cloud; a bounded sequential loop, not Ultra       |
| Second failure that reveals a design flaw                | Recovery     | **GPT‑6.2 Sol High** or **Opus 5.5 High**    | Use the other family to break the anchoring    | The problem is no longer mechanical: the hypothesis must be reframed               |
| Repeated failures despite Sol High / Opus High           | Escalation   | **GPT‑6.2 Astra Light** or **Fable 5.2 Low**   | The other frontier model as challenger         | Capability becomes the limiting factor; restart with a clean context               |
| Autonomous session > 30 min, sequential dependencies     | Long-horizon | **Opus 5.5 Extra (`xhigh`)**                 | Sol High at the end                            | Extra is justified by length, not by symbolic importance                           |
| Extremely difficult work over several hours              | Frontier     | **Fable 5.2 High**                           | Astra Light/Medium for an independent review   | Reserve high frontier cost for trajectories where it prevents major rework         |
| Decomposable codebase-scale exploration                  | Multi-agent  | **GPT‑6.2 Sol Ultra**                        | Opus Medium for synthesis/review               | Ultra pays off mainly on independent read-heavy axes                               |
| Massively parallelizable tests, exploration, and triage  | Multi-agent  | **GPT‑6.2 Sol Ultra**                        | Claude only for significant anomalies          | Parallelism pays when subtasks are independent and verifiable                      |
| Several writers on the same files                        | —            | **Avoid**                                    | Run them sequentially                          | Coordination costs usually exceed the gain                                         |

> **Note on Qwen4-35B-A3B locally**: the official model is a MoE with **35B parameters excluding the engram, 3B active** (57B stored with the engram and the MTP head), with 40
> hybrid layers (Gated DeltaNet + sparse attention), a native context of **1M tokens**, vision input, and
> **configurable thinking** (`xhigh`, `high` by default, `low`, off). The reduced
> number of active parameters lowers compute cost. You still need to load the **35B weights** and access
> the **20B n-gram embedding table** (the “engram”) in memory or on the SSD. “3B active” therefore gives a different
> memory footprint from a dense 3B model.
>
> The **Unsloth Dynamic v3.1** GGUFs are split into two files: the weights (with the optional **MTP** 2B head,
> which enables speculative decoding with any quantization) and the engram. The useful sizes here are:
> **UD-IQ4_XS 32 GB**, **UD-Q4_K_XL 36,2 GB**, **UD-Q5_K_M 42,4 GB**, **UD-Q6_K 50,9 GB**, and **UD-Q8_K_XL 62,3 GB** to download.
> The engram accounts for **11,5 GB** in UD-IQ4_XS and UD-Q4_K_XL, **15,4 GB** in UD-Q5_K_M, and **21,8 GB** in UD-Q6_K and UD-Q8_K_XL.
> With `--load-mode mmap --lazy-mode on -ot per_layer_token_embd=CPU`, llama.cpp reads the engram from the SSD on demand.
> For UD-Q4_K_XL, Unsloth reports **about 24,7 GB of weights** with the engram on SSD. When budgeting RAM, add
> the KV cache, backend buffers, and memory used by the server, macOS, IntelliJ, sbt, and the project's JVMs.
>
> ```text
> UD-Q4_K_XL → default for maximum headroom: IDE, sbt, and several JVMs stay comfortable, engram on SSD possible.
> UD-Q5_K_M  → recommended default: best trade-off between quality and memory on this machine, engram in RAM.
> UD-Q6_K    → high-quality option: comfortably viable on 128 GB if other applications stay reasonable.
> UD-Q8_K_XL → evaluation option: loadable with headroom, but benefits over Q5/Q6 yet to be proven.
> ```
>
> The context a model advertises (1M tokens) is a maximum capacity, not a cost-effective
> default configuration: filling the window is very heavy in KV cache. For everyday agentic work, start at
> **32K to 64K**, and increase only when a real task justifies it.
>
> **Recommendation for your 128 GB M5 Max**: keep **UD-Q4_K_XL and UD-Q5_K_M** on the SSD. Use UD-Q5_K_M as the
> everyday profile for pre-analysis, module summaries, and simple test generation, with thinking `low`; switch to UD-Q4_K_XL when IntelliJ,
> several sbt modules, Spark, or heavy JVMs already use a lot of memory. Keep UD-Q6_K or UD-Q8_K_XL only if
> a
> Scala bake-off shows a measurable quality gain. With 8 TB of SSD, storage is not the constraint; memory
> pressure,
> latency, and per-task quality are.
>
> **Apple Silicon backend**: compare **MLX-LM and llama.cpp** on text tasks with pinned versions and matching decoding settings.
> The **Unsloth MLX 4-bit** conversion accepts text only and has no MTP head. For vision or MTP speculative decoding,
> use the GGUFs with `llama.cpp` and load the vision projector if needed. `llama.cpp` exposes an
> OpenAI-compatible server and supports keeping the engram on SSD. Unsloth Desktop and `unsloth run` also provide an API server.
>
> **Metal and wired memory**: do not present “75 %” as an absolute hardware limit. On startup, `llama.cpp` prints
> `recommendedMaxWorkingSetSize`, which is the value to watch for your macOS version and Mac. The
> undocumented `iogpu.wired_limit_mb` setting exists and the community uses it, but it should not become a
> standard prerequisite: test the model without system changes first. On a 128 GB machine, UD-Q8_K_XL loads with headroom,
> but the KV cache of a long context or of several slots can push the process toward this limit before physical RAM
> is
> fully used.
>
> **Minimal measurement protocol**: compare UD-Q4_K_XL, UD-Q5_K_M, and possibly UD-Q6_K on the same ten Scala tasks, with
> the same context, the same thinking level, and the same harness. Measure separately prompt processing, generation throughput, time to
> first token, peak memory, macOS memory pressure, and accepted-task rate. Do not infer speed
> from the number of active parameters alone: the hybrid architecture and kernel implementations can produce
> large
> differences between backends.
>
> **Qwen3.8-27B.** The dense **Qwen3.8-27B** becomes the local quality-first challenger to add to the
> Scala bake-off. Qwen publishes a context of up to 1M depending on deployment, and vendor scores of 73 on
> Terminal-Bench 2.1 and 61,7 on SWE-bench Pro. These numbers do not justify replacing Qwen4-35B-A3B by default:
> test
> both with the same harness, context, tools, and time budget. **Qwen4-35B-A3B remains the
> general-purpose, low-cost local baseline; Qwen3.8-27B is the challenger to favor when quality matters more
> than throughput.** Qwen3.8 API pricing depends on the region and should not be presented as a global price.

>
> **Qwen3.8-Omni-Flash.** Since 17 September 2026, Alibaba also offers this multimodal API model: text, image,
> audio, and video input, text output, function calling, configurable thinking, web search, context cache,
> **1M tokens of context**, and up to **131 072 output tokens** via Chat Completions or the Responses API. It extends
> routing to analyzing screencasts, talks, interfaces, or multimodal documentation; it **does not replace**
> Qwen4-35B-A3B as the local code baseline, nor Qwen3.8-27B as the quality-first Scala challenger. Its pricing varies
> by deployment region: keep this data out of durable routing rules and check Model Studio when
> you choose.

<!-- section: s-3 -->
### Anthropic models

| Model          | API ID              | Price (input/output per M tokens) | Context        | Default effort    | Active role in this guide                                                          |
|----------------|---------------------|---------------------------------|-------------------|-------------------|------------------------------------------------------------------------------------|
| **Fable 5.2**  | `claude-fable-5-2`  | $8 / $40                        | 1M (128K output)  | `high`            | Frontier: demanding and long-horizon reasoning when Opus 5.5 is not enough         |
| **Opus 5.5**   | `claude-opus-5-5`   | $4 / $20                        | 1M (128K output)  | **`medium`**      | Agentic default: autonomous coding, architecture, debugging, and large refactors   |
| **Sonnet 5.5** | `claude-sonnet-5-5` | $2 / $10                        | 1M (128K output)  | `high` API        | Micro-dev / well-specified tasks; `medium` recommended for bounded agentic coding  |
| **Haiku 5.5**  | `claude-haiku-5-5`  | $0.10 / $0.50 (prompt ≤ 100K)   | 1M (128K output)  | `medium`          | Workers, triage, extraction, logs, low-risk subagents                              |

> **Current routing:** Anthropic recommends starting most workloads with **Opus 5.5**,
> whose default effort is `medium`, and adjusting effort before switching models. For **Sonnet 5.5**,
> well-specified agentic coding starts usefully at `medium` and moves up to `high` for longer or
> harder tasks.
> `xhigh` (called **Extra** in this guide) and `max` are reserved for cases where evals show a gain. **Haiku 4.5 does not
> support the effort parameter; Haiku 5.5, which replaces it, supports it with `medium` as the default.** The paragraphs below on Sonnet 5 / Opus 5 remain historical
> migration
> reference points; they do not replace this active matrix.

> **API migration to Opus 5.5 / Sonnet 5.5.** Both models demand more discipline from the client than
> earlier generations: adaptive thinking is the normal mode, *forced tool use* (`tool_choice: any/tool`)
> returns a 400 error, and *thinking blocks* must stay attached to the model and conversation that
> produced them. **Opus 5.5** also rejects non-default sampling parameters and assistant prefill; its default
> effort is `medium`. **Sonnet 5.5** uses `thinking: {"type": "between_tools"}` to suppress initial thinking
> (`low` to `high` only), and now returns the intermediate text between tool calls in `thinking` blocks.
> On the Claude API and Google Cloud, both models use the current computer-use toolset
> `computer_toolset_20260801` rather than `computer_20251124`. A model migration must therefore test **payloads,
> streaming, tools, and conversation resumption**, not just swap the model ID.

> **Sonnet 5** replaces Sonnet 4.6 (`claude-sonnet-4-6`, still available at the same price of
> $3/$15) as the daily driver. It is a *drop-in replacement* at the API level, with three behavior changes to
> know before migrating:
> - **Adaptive thinking enabled by default**; manual extended thinking (`thinking: {type: "enabled"}` with
>   `budget_tokens`) now returns a **400 error**. Migrate to adaptive thinking.
> - **Locked sampling parameters**: any non-default value for `temperature`, `top_p`, or `top_k` returns
>   a 400 error.
> - **New tokenizer** (same lineage as Opus 4.7+): ~30% more tokens for the same text (up to 1.35x
>   depending on content). The tokenizer can still increase the number of billed tokens, so recount your
>   prompts with the token counting endpoint and revisit tight `max_tokens` values.
>
> Other operational details: generalized **Effort Control** (levels low → **xhigh**, default *high* on
> the API and in Claude Code), the first **real-time cybersecurity safeguards** on a Sonnet model (a refusal comes back as HTTP
> 200 with `stop_reason: "refusal"`, not as an error, so handle it in the client), no Priority Tier, 128K output
> (300K in batch via the beta header `output-300k-2026-03-24`). It is also the new default model for the
> Free and Pro plans on claude.ai.

> **Shared discounts**: prompt caching and batch (–50% input and output) apply to *all* Claude
> models. The cache read price depends on the model, though: **Fable 5.2 costs $0.20/M tokens for cache reads**
> (versus $0.25/M for Fable 5.1). Batch remains useful for non-urgent work: grouped PR summaries,
> scheduled audits, and fixture generation. Fable 5.2, Opus 5.5, and Sonnet 5.5 include the 1M context at the standard
> price, with no long-context surcharge.
>
> **Pricing details.** Cache reads cost **0,025× input** on Fable 5.2/5.1 ($0.20 and $0.25/M),
> **0,05×** on Opus 5.5 and Sonnet 5.5 ($0.20 and $0.10/M), and 0,1× on Haiku 4.5. Haiku 5.5 is the only current model
> with a **prompt-length pricing tier**: above 100 000 input tokens (cache included), all its prices are
> multiplied by five. Batch: Fable 5.2 $4/$20, Opus 5.5 $2/$10, Sonnet 5.5 $1/$5. Fast mode: Fable 5.2 $16/$80,
> Opus 5.5 $8/$40. `inference_geo: "us"` applies a 1,1× multiplier to the affected categories.

> **Claude Fable 5.2 replaces Fable 5.1 in this guide's active routing.** Technical
> summary: ID `claude-fable-5-2` (`anthropic.claude-fable-5-2` on Bedrock), **1M** context, **128K** output,
> **$8/$40**, cache write 5 min $10 and 1 h $16, cache read **$0.20/M**, batch $4/$20, fast mode `speed: "fast"` at
> $16/$80, adaptive thinking always on, default effort `high`, knowledge cutoff June 2026, retirement no earlier than
> 9 November 2027. Same constraints as 5.1: **mandatory 30-day retention (no ZDR without express
> authorization)**, `tool_choice: any/tool` and prefill return 400, sampling parameters must be omitted, no Priority Tier, no structured
> outputs for CMEK organizations. The model generates about 30 % faster than 5.1. **Mythos 5.2** is the same
> model with fewer safeguards, reserved for verified organizations.
>
> **Positioning.** The official matrix still says “most workloads start with Opus 5.5”; move to
> Fable 5.2 if evals at `xhigh` or `max` remain insufficient for demanding or long-horizon reasoning.
> A new fact to factor into routing: on FrontierCode 2.0 (which measures whether maintainers would merge the change),
> Anthropic reports **Fable 5.2 `high` at 45,3 %, on par with Opus 5.5 at its best effort (45,5 %), for about
> half the cost per task**. Vendor scores at best effort: FrontierCode 2.0 **49,1 %** (Opus 5.5 45,5; Astra
> 42,8; Fable 5.1 32,4), FrontierSWE v2 **69,9 %** (Opus 62,3; Astra 65,5), Remote Labor Index 41,3 % versus 21,3 %
> for Opus. On short coding tasks the gap is small: Terminal-Bench 4.0 67,6 % versus 66,4 % (Opus `xhigh`), within the
> margin of error. Independent Vals measurements confirm the nuance: parity with Opus 5.5 on Terminal-Bench 4.0
> (65,15 %), with Opus ahead on SWE-bench Multimodal (70,2 % versus 62,3 %). On Vals'
> **Mini-SWE-agent** protocol, however, that parity corresponds to about **$14,56/task for Fable versus
> $12,04 for Opus**, with Fable faster (55 min versus 64 min): the per-task cost advantage Anthropic announced
> on FrontierCode **does not generalize** to other harnesses. In practice:
>
> ```text
> Opus 5.5 High lacks capability   → Fable 5.2 before Opus 5.5 Max, to be measured on the private Scala benchmark
> Occasional hard decision (advisor) → Fable 5.2 low/medium
> Long autonomous assignment      → Fable 5.2 high (low/medium are more likely to end the turn too early)
> Bounded task, UI/frontend bug, routine review → Opus 5.5 or Sonnet 5.5 still offer the best value
> ```
>
> **Breaking changes since Fable 5.1** (checked against the official migration guide):
> - the **prefix check** now applies to all accounts: a thinking block sent back with a `system` prompt,
>   `tools`, or history that differs from what produced it returns a 400 (`The block is bound to a different
>   conversation`). **A change to the MCP tool list between two requests counts as an edit**: pin
>   the tool list for the session, or use mid-conversation tool changes (beta
>   `inline-tools-2026-09-15`, via `role: "system"` messages). Watch out for harnesses that load tools on
>   demand by modifying `tools`;
> - **Fable 5.1 and Opus 5.5 do not read Fable 5.2 thinking blocks** (they are dropped without an error, so the
>   reasoning is silently lost); Fable 5.2 reads those from 5.1 and Opus 5.5. Server-side fallbacks
>   (beta `server-side-fallback-2026-07-01`) switch to another model when a request is refused: `fallbacks: "default"`
>   picks the target by refusal category, and the array form names the fallback model. Fable 5.2's reasoning
>   does not carry over: log the model that actually ran;
> - `computer_20251124` returns 400 (except on Bedrock): use `computer_toolset_20260801`;
> - the advisor for a Fable 5.2 executor must be `claude-fable-5-2` or `claude-mythos-5-2`;
> - thinking counts toward `max_tokens` (risk of `stop_reason: "max_tokens"` before any text), and Fable 5.2 has its
>   **own rate limit**, separate from Fable 5/5.1. Useful new betas: on-demand compaction
>   (`compact-2026-09-04`) and thinking block binding (`thinking-binding-controls-2026-08-01`, with
>   `prefix_mismatch_behavior: "drop_block"` only as a stopgap).
>
> **Behaviors that directly affect diff quality and cost** (Fable 5.2 prompting guide):
> - **Code ownership.** Without explicit instructions, the model adds to the existing structure, duplicates code, and reports
>   nearby problems instead of fixing them. The sentence Anthropic suggests (“This codebase is yours…”) does
>   get duplicated code merged in about half of trials, but it costs about 1,5× more output tokens, adds
>   unrequested tests and docs, and changes existing behavior in one trial out of six to ten. **For this guide's
>   minimal-diff tickets, do not add it**; keep it for an explicit deduplication or refactoring task,
>   and read the diff rather than the summary, which often leaves out small changes.
> - **Over-delegation.** At `xhigh` and `max`, Fable 5.2 may launch subagents to review its own work, and
>   subagents can account for a large share of session cost. Audit the lines in `AGENTS.md`, skills, and
>   agent files that encourage delegation, and check the default subagent model.
> - **Premature end of turn** (a list of remaining tasks, an offer to continue) is more frequent at `low` and `medium`:
>   for a long mission, add the instruction “do not stop while requested work remains”, while
>   distinguishing an ordinary obstacle (to handle) from a deliberate block (forbidden file, guardrail: leave it and
>   report it). Keep your own confirmations for risky actions.
> - **Server budget ≠ circuit breaker.** The API `task_budget` is advisory: set an **external cap** on cost,
>   number of calls, duration, and number of attempts in the harness. An overly tight `max_tokens` can cut off
>   Fable before its first visible text, because thinking tokens count as output. If the session seems
>   silent, use between-tool updates where available instead of piling up restarts.
> - **Inherited instructions to purge**: “answer without deliberating” does not stop reasoning from `medium`
>   upward (lower the effort instead); “treat this response as final” lines carried over from Opus 5.5 prompting make
>   the model much less able to catch its own mistakes; token budgets written into the prompt
>   can be removed at `high`/`xhigh` without loss; outdated precautions accumulated in memory suppress
>   useful behaviors. This is exactly what `/doctor prompt-audit` is for (section 3, subagents).
>
> **Access and quota.** Claude Code **2.1.321+** (`claude --model claude-fable-5-2`; the `fable` alias depends
> on the gateway). Eligible Max/Ultra plans can use Fable up to a share capped at **50 % of
> weekly limits**, depending on actual terms; use on Pro may depend on extra credits
> or a temporary promotion. Never
> confuse **visible model**, **included quota**, and **API/credit billing**: check the usage screen and the
> plan terms at the time of the session. Recalibrate `medium`, `high`, and `xhigh` effort and the cost per task.

> **Tokenizer note**: the new tokenizer was introduced with **Opus 4.7** (not 4.8) and produces up to ~35% more
> tokens than Opus 4.6 for the same text. **Sonnet 5 uses the same lineage** (~30% more tokens than
> Sonnet 4.6, up to 1.35x depending on content). The counting penalty still matters for Opus migrations at
> the same price; on Sonnet 5, the permanent **$2/$10** price offsets much of the increase in token count
> compared with Sonnet 4.6. Moving from Opus 4.7 to 4.8 carries no additional tokenizer penalty.

> **Opus 5 and the transition from 4.8**: Opus 5 is now the **default Anthropic model for hard tasks**, at the same
> price as Opus 4.8 ($5/$25). Keep 4.8 only as a compatibility fallback or historical reference.
> - **Fast Mode** ($10/$50, ~2.5x standard speed): for a hard but *interactive* task (pair debugging),
>   Opus 5 Fast is often a better buy than Fable.
> - **Effort Control**: routing by effort remains the explicit step before Fable 5.2. On Opus 5, `xhigh` and `max`
>   require thinking to stay enabled; `thinking: disabled` with these levels returns a 400 error.
> - **Dynamic Workflows** remains relevant for codebase-scale parallelism; in Claude Code, now pair it
>   with Agent View. **Agent Teams** is still experimental and **Ultrareview** is in research preview: do not make them
>   mandatory workflow dependencies yet.

> **Note on Claude Managed Agents** (hosted platform, public beta since April 2026, header
> `managed-agents-2026-04-01`): since Code with Claude (6 May 2026), the platform adds **Outcomes** (an independent grader
> scoring against a rubric, with a revision loop if the output fails), **multi-agent orchestration** (up to
> 20 specialist subagents in parallel on a shared filesystem), end-of-session **webhooks** (public
> beta), and **Dreaming** (research preview: memory curation across sessions). Pricing: tokens at
> API rates + $0.08 per hour of active session. For this guide, it is the third option for long missions,
> alongside single-agent Fable and Opus + Dynamic Workflows. It is most relevant if you want a hosted harness with
> enforceable success criteria (Outcomes is the platform version of the “review gate” in section 15A).

> **OpenAI Agents API** is OpenAI's hosted counterpart: it uses
> Codex's managed harness with **durable sessions**, managed compaction and resumption, MCP, and subagents with isolated context.
> Two primitives directly implement the context engineering from section 10: **tool search** only loads
> tool definitions once they become relevant, and **programmatic tool calling** lets the model chain,
> parallelize, and filter calls before feeding back only the useful results. This is not a new reason
> to prefer OpenAI over Anthropic: compare the **Agents API**, Claude Managed Agents, and local harnesses on cost per
> accepted change, with the same specs, tests, and stopping rules.
>
> **Computer use** can also run in a browser hosted by OpenAI. The application
> creates the session, explicitly approves each new origin, and handles sensitive authentication itself.
> Approving an origin is not a per-action confirmation: for a purchase, a deletion, or any other consequential
> operation, keep a controlled runtime or a separate application-level gate.


Additional operational characteristics:

| Model          | Relative latency | Prompt caching     | Batch (–50%) | Operational specifics                                                                             |
|----------------|------------------|--------------------|--------------|---------------------------------------------------------------------------------------------------|
| **Fable 5.2**  | Moderate         | Yes; read $0.20/M  | Yes          | Adaptive thinking always on; default `high`; per-message effort; fast mode $16/$80                |
| **Opus 5.5**   | Moderate         | Yes                | Yes          | Adaptive thinking always on; default **`medium`**; Low→Max                                        |
| **Sonnet 5.5** | Fast             | Yes                | Yes          | Adaptive thinking; API default `high`, but `medium` recommended for well-specified agentic coding |
| **Haiku 5.5**  | Fastest          | Yes; read $0.01/M  | Yes          | Adaptive thinking by default; default effort `medium`; price tier above 100K tokens               |

<!-- section: s-4 -->
### OpenAI / Codex models

**GPT‑6.2 Sol** is the recommended default for **complex coding and repeated agentic workflows** in Codex when it is available. OpenAI positions it as more efficient per task than Sol 6.1, at the same API price. **GPT‑6 Luna** targets focused, repeatable, high-volume tasks; **GPT‑6.1 Terra** is the intermediate tier. **GPT‑6.2 Astra** remains the capability escalation for the most demanding tasks.

| Model           | API ID        | Standard price / 1 M tokens (input / output) | Recommended role in this guide |
|-----------------|---------------|---------------------------------------------|-------------------------------|
| **GPT‑6 Luna**  | `gpt-6-luna`  | **$0.10 / $0.50** | Micro-dev, mechanical changes, simple tests, triage, and low-risk workers |
| **GPT‑6.1 Terra** | `gpt-6.1-terra` | **$1 / $5** | Local patches and targeted review when Luna lacks judgment |
| **GPT‑6.2 Sol** | `gpt-6.2-sol` | **$2 / $10** | **Default Codex agent at Medium**: end-to-end issues, multi-file features, tests, PRs, review, and stewardship |
| **GPT‑6.2 Astra** | `gpt-6.2-astra` | **$8 / $40** | Frontier: highly ambiguous problems, critical contracts, capability escalation |
| GPT‑6.1 Sol / GPT‑6 Astra | `gpt-6.1-sol` / `gpt-6-astra` | $2 / $10 ; $10 / $50 | Fallbacks if the 6.2 versions are unavailable; historical baselines |

> **GPT‑6.1 Terra fills the gap between Luna and Sol.** Released on 26 October 2026 (`gpt-6.1-terra`),
> it costs **$1/$5** (cached input $0.05/M), half the price of Sol 6.1, with the same window of about 1,05M tokens. It
> is available in ChatGPT Work and Codex (Plus, Pro, Enterprise, Edu; not in the Chat tab) and requires a recent Codex
> CLI (0.159+ depending on the source). OpenAI positions it for everyday bug fixes, computer use,
> vision, and writing; for demanding coding, it now recommends **Sol 6.2 or Astra 6.2**. Published score:
> 50,3 % on Terminal-Bench 4.0 at max effort (21,5 % for GPT‑5.6 Terra). For this guide, Terra becomes the **natural
> candidate for bounded patches and small-diff reviews** when Luna falls short and Sol costs too much: settle it
> with a bake-off before changing the matrix.

> **GPT‑6.2 Sol and Astra**: a 1,05M-token window, of which at most 922K input and at most 128K output.
> Cache read: $0.10/M for Sol, $0.40/M for Astra; cache write 30 min at 1,25× input, 12 h at 2,5×.
> Above 272K input tokens, input/cache prices double and the output price is multiplied by 1,5 for
> the entire request. Batch costs 50 % of the Standard price; Flex is not offered on the new 6.2 models.
> Do not map these prices onto subscription quotas. Sol 6.1 Medium and Astra 6 Light remain fallbacks if the
> 6.2 versions are unavailable. Stewardship is a harness capability, not a model capability. Earlier
> benchmarks remain historical baselines and should not be attributed to the 6.2 models.

> **Ultrafast is a service tier, not a new model or effort level.** Historical reference: for GPT-6 Astra, the Ultrafast API
> targets up to ~8× Standard speed and, for short context, bills **$60/M input, $6/M cached input, $75/M cache
> write, and $300/M output**. Use it only when latency truly dominates total cost; for
> agentic loops with many tool calls, OpenAI recommends a persistent Responses connection over WebSocket. Ultrafast does
> not support EU data residency: it runs with global processing or US residency. On the
> product side, Astra Ultrafast is included in **Pro 500** and some Enterprise offerings, among others. So it does not change
> this section's quality routing: `Astra Standard` and `Astra Ultrafast` have the same model capability.
> On GPT‑6.2, check pricing and plan entitlements before enabling it; reserve fast tiers for
> interactive loops that are genuinely latency-bound, not for waiting on CI.

In **Codex / Work**, reason with the visible levels **Light → Medium → High → Extra High → Ultra**. This guide's default is **Sol Medium**, with **Luna High** for micro-loops and **Astra Light** for capability escalation. `Ultra` goes beyond a single-agent run and only pays off if the work truly splits into independent axes. In the API, level names remain `low/medium/high/xhigh/max` depending on the model: do not confuse the product label with the portable value of `reasoning.effort`.

GPT‑5.6 models may remain available during the rollout, but they are no longer this guide's default active route.

<!-- section: s-5 -->
#### Five dimensions not to confuse

| Lever                             | What it changes                                                                                     | Practical rule                                                                                                           |
|-----------------------------------|-----------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------|
| **Model**                         | Capability, speed, and price: Luna, Terra, Sol 6.2, or Astra 6.2.                                   | Luna for bounded work; Sol 6.2 for repeated agentic work; Astra only when the higher capability reduces rework.          |
| **Effort**                        | Reasoning budget: Codex labels Light→Ultra; API `low/medium/high/xhigh/max` depending on the model. | Sol: Medium by default; Luna: High; Astra: Light; increase only if planning or verification justifies it.                |
| **`reasoning.mode: "pro"`** (API) | More model work for a more reliable final answer.                                                   | Independent of effort; compare standard/pro on representative tasks.                                                     |
| **`ultra` as a Codex effort**     | Some Codex SDKs and harnesses now expose `ultra` as a reasoning level above `max`.                  | Treat it as a harness capability, not as a portable Responses API value.                                                 |
| **Ultra / Multi-agent**           | Orchestration of several agents or sessions, depending on the product or API surface.               | Use it only if the work genuinely splits into independent parts.                                                         |

In the **Responses API**, the highest documented value of `reasoning.effort` is still `max`, and **Multi-agent** remains a separate beta feature. In some Codex harnesses, by contrast, `ultra` can denote a reasoning effort. So never infer the semantics from the word “ultra” alone: log the surface, model, effort, and actual number of agents. OpenAI does not publish a fixed cost multiplier; measure total cost, latency, and success rate on your repository before standardizing.

<!-- section: s-6 -->
#### Astra: controls for long missions

Astra adds three capabilities that are particularly useful to agents:

```text
async tool calling
→ keep reasoning or call other tools while a slow tool runs

mid-turn steering
→ add a constraint or change direction without restarting the entire assignment

configuration updates
→ adjust effort mid-run without needlessly breaking the cache prefix
```

For an agentic backend, prefer the **Responses API**: it is the reference surface for Astra tool calling. Astra does not accept `reasoning.effort = none`, nor custom `temperature` / `top_p` settings documented as incompatible. API **Fast mode** can be up to ~2× faster for **2× the standard price**; it has no latency SLA and should not become the default for a long mission.

<!-- section: s-7 -->
#### Availability and ChatGPT / Codex surfaces

| Surface                  | Model access and mode                                                                                                              |
|--------------------------|------------------------------------------------------------------------------------------------------------------------------------|
| **ChatGPT Work / Codex** | GPT‑6.2 Sol and Astra, GPT‑6.1 Terra, Luna, and fallbacks depending on plan, client, workspace, and rollout.                       |
| **GPT‑6.2 Sol / Astra**  | Plus, Pro, Business, Enterprise, and Edu in Codex/Work depending on entitlements; Light→Ultra effort controls depending on available settings. |
| **GPT‑6 Luna**           | Low-cost model for focused, repeatable tasks in Work/Codex.                                                                        |
| **Ultra / multi-agent**  | Reserve it for independent axes; do not equate it with “more thinking” on a sequential chain.                                      |
| **API**                  | `gpt-6.2-sol`, `gpt-6.2-astra`, `gpt-6.1-terra`, `gpt-6-luna` via supported surfaces; check tools and effort levels per model.      |

Actual entitlements always depend on the plan, region, workspace, and rollout. Never hard-code a durable product rule based only on a subscription name.

<!-- section: s-8 -->
#### Caching, security, and guardrails

GPT‑6.2 Sol bills cached input at **$0.10/M** versus $2/M for standard input; cache writes stay at 1,25× input. GPT‑6 Luna goes down to **$0.01/M** for cached input. So keep the top of the prompt stable (`AGENTS.md`, Scala conventions, contracts, test rules) and put diffs, logs, and errors at the bottom.

> **Two cost levers for volume work.** On GPT‑6.1 Sol and GPT‑6 Luna, Batch and Flex cost 50 % less than
> Standard; on GPT‑6.2 Sol/Astra, Batch keeps this discount, but Flex is not offered.
> Use them for latency-tolerant work: scheduled audits, grouped PR summaries, fixture generation, and bulk
> triage. Do not automatically map these API prices onto ChatGPT/Codex quotas: the right indicator remains cost per
> completed task on the surface you actually use.

GPT‑5.6 is still rated “High” but not “Critical” for cyber. **GPT‑6 Astra (original generation) is the first OpenAI model rated Critical in cybersecurity**: with the right tools, it can find unknown vulnerabilities and develop new exploit chains. This level of capability comes with stricter trajectory monitoring: in ChatGPT/Codex, a legitimate task may be slowed down, paused, or asked for validation; via the API, the work may be stopped.

This capability increase does not justify any extra autonomy. With Astra, be even more explicit about file scope, network access, external operations, destructive writes, budget, duration, stopping conditions, and human sign-off. A plus for sensitive code: **Astra supports Zero Data Retention for eligible API customers**, whereas Fable 5.2 requires 30 days by default unless Anthropic expressly authorizes otherwise.

<!-- section: s-9 -->
#### Benchmarks and caution

Astra's launch figures are especially strong in **agentic coding and computer use**, but they must stay tied to their harness. OpenAI reports, among others: Terminal-Bench 4.0 **57,9 % Astra vs 55,8 % Fable 5.1**, DeepSWE 1.1 **74,1 % vs 67,4 %**, FrontierCode Extended **64,5 % vs 63,6 %**, and its internal DB migration tasks **63,9 % vs 57,8 %**. On AutomationBench, Astra reaches **41,4 % vs 31,4 %** for Fable 5.1. These are evaluations published by OpenAI: useful as a signal, never as a verdict on Scala.

The independent Artificial Analysis evaluation strongly qualifies the picture. Historical reference (original GPT‑6 Astra and Fable 5.1): in its **Coding Agent Index v1.4**, Claude Code + Fable 5.1 (`max`, with fallback) scores **70** versus **67** for Codex + Astra (`max`), but Astra uses about **4,0M tokens/task versus 7,1M** and costs about **$4,72/task versus $9,18**. On the **Intelligence Index**, Fable 5.1 `max` also leads (**66 vs 61**). So the right takeaway is not “Astra > Fable”: **Fable keeps a small aggregate quality edge in these protocols, while Astra has a major per-task efficiency edge in Codex**.

Astra also reports very good long-context recall on MRCR v2: **100 % at 256–512K** and **96,3 % at 512K–1M**. Do not turn these scores into permission to send the entire monorepo: above 272K, its price goes up, and *context rot* remains a reasoning problem, not just a matter of raw capacity.

For this guide, the robust conclusion becomes:

```text
GPT‑6 Luna High = micro-development and Codex workers with close human oversight.
GPT‑6.2 Sol Medium = Codex default for end-to-end agentic coding.
GPT‑6.2 Sol High = complex feature, migration, and difficult recovery.
GPT‑6.2 Astra Light = capability escalation before automatically setting Sol to maximum effort.
Sonnet 5.5 Medium = Claude micro-development and well-specified agentic tasks.
Opus 5.5 Medium = Claude default for autonomous agentic coding.
Opus 5.5 High = difficult architecture, debugging, and refactoring.
Fable 5.2 Low = frontier escalation when Opus High is still insufficient.
Astra vs Fable = decide by cost per accepted change, rather than price per token.
```

<!-- section: s-10 -->
### GPT‑6 Astra vs Claude Fable 5.2: a historical reference point for two frontier models

This comparison keeps the figures for the original GPT‑6 Astra: for current routing, use GPT‑6.2 Astra if
your client offers it. Its short-context Standard price is $8/$40 (cache read $0.40/M); do not credit it with
the old Astra's results. Compare current models on the same harness and the same repository.

Compare the **model in its real harness**, not an isolated vendor figure. Fable 5.2 is cheaper per standard
token than GPT‑6 Astra, but the per-task cost difference depends on caching, effort, tools, and rework.

| Axis | GPT‑6 Astra | Claude Fable 5.2 | Practical consequence |
|-----|-------------|------------------|---------------------|
| Native harness | Codex / ChatGPT Work / Responses API | Claude Code / Messages API | Measure the whole system |
| Standard input / output price (M tokens) | **$10 / $50** | **$8 / $40** | Fable is cheaper on paper |
| Cache read (M tokens) | **$1** | **$0.20** | Fable wins on prefixes that are actually reused |
| Long context | 1,05M; surcharge above 272K | 1M; standard price | Prefer targeted context in both cases |
| Effort | Light→Ultra depending on surface; API low→max | low→max; adaptive thinking | Fable `high` for long autonomy, `low` for one-off advice |
| Computer use | Capable, with orchestration and tools | Strong vendor results | Verify on reproducible scenarios |
| Mergeable diff quality | Evaluations with the Codex harness | FrontierCode 2.0: 49,1 % at best effort according to Anthropic | Vendor protocols do not prove general superiority |
| Independent measurements | Third-party evaluations available | Vals: parity with Opus on Terminal-Bench 4.0, behind on multimodal | Wait for a Fable 5.2 / Astra comparison on a comparable harness |
| ZDR | Eligible API customers | 30 days by default, contractual exception required | Filter tasks by confidentiality requirements |
| Long missions | Async tools, mid-turn steering | Per-turn effort, thinking bound to history | Protect state, tools, and stopping rules |

**Reading the benchmarks.** Anthropic reports Fable 5.2 ahead of Astra on FrontierCode 2.0, FrontierSWE v2 and OSWorld 2.1, but these are **vendor results**. The Artificial Analysis Coding Agent Index now measures Fable 5.2: at the end of November 2026, Claude Code + Fable 5.2 scores **58,5** at `xhigh` and 58,2 at `high`, Claude Code + Opus 5.5 `max` 58,2, Codex + GPT‑6.2 Astra `max` 53,5 and Codex + GPT‑6.2 Sol `xhigh` 49,8. The Fable 5.2 / Opus 5.5 gap is within the noise, and the index says nothing about cost per task in your harness. The historical Fable 5.1/Astra comparison should no longer serve as a current routing rule. The independent Vals results also show that Fable 5.2 is not systematically better than Opus 5.5.

Practical routing rule:

```text
Interactive micro-development, human in the loop
→ GPT‑6 Luna High or Sonnet 5.5 Medium

Standard end-to-end issue
→ GPT‑6.2 Sol Medium
→ Opus 5.5 Medium for independent review

Difficult architecture / root cause / refactor
→ Opus 5.5 High
→ GPT‑6.2 Sol Medium/High to challenge the approach

Sol High falls short on capability
→ GPT‑6.2 Astra Light, then Medium if needed

Opus High falls short on capability
→ Fable 5.2 Low, then Medium if needed

Same genuinely frontier task, Astra vs Fable
→ two worktrees / same spec / same tests
→ compare total cost + human minutes + diff quality
→ human decides
```

Stop pairing a permanent “Claude writer / Codex reviewer”. **Choose the writer by the nature of the task**:
Sol 6.2 usually owns the standard issue; Opus 5.5 is more likely to own architecture, debugging, and
judgment-heavy refactors. The other family then acts as an independent reviewer or challenger. Running both
full trajectories in parallel is only justified for a bake-off or a genuinely frontier decision.

<!-- section: s-11 -->
### Chinese open-weight models (Kimi, GLM and the rest of the cluster)

Since mid-2026, a third family has established itself alongside Anthropic and OpenAI: **frontier-level Chinese open models**, which reach agentic coding close to Sonnet/Opus at a much lower cost per token. For a senior Scala developer who already drives Claude Code and Codex, they are not replacements for the daily driver, but **a cost lever for a specific class of subtasks** and a **sovereignty option** (self-hosting) for sensitive code.

**Category trap to state up front**: these models are **not** in the same category as Qwen4-35B-A3B. Local Qwen (35B/3B active, 57B stored) is genuinely usable on your 128 GB laptop: UD-Q4_K_XL leaves a very wide margin, UD-Q5_K_M is the best default and UD-Q6_K remains viable. UD-Q8_K_XL can be loaded, but must be validated with the context, IntelliJ and sbt actually open. GLM‑5.3 (753B) and above all Kimi K3.1 Pro (2.8T) do **not** fit locally in 128 GB: they are **API** models (Z.ai, Moonshot, OpenRouter) or **self-hosted on a multi-GPU server**. Plan for a node of 8 H200 GPUs in FP8 for GLM‑5.3, and at least 8 B300-class GPUs for the roughly 1,56 TB of Kimi K3.1 Pro weights. So never put them in the "local Qwen" box: they belong in the "third-party API" or "team server" box.

| Model       | Vendor / access                                                                                                    | Architecture                                                                                             | Context                  | API price (in / out /M)               | Performance reference (independent / vendor measurements)                                                                                    |
|-------------|--------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------|--------------------------|---------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------|
| **Kimi K3.1 Pro** | Moonshot — API, OpenRouter (`moonshotai/kimi-k3.1-pro`), Kimi Code CLI ; **full weights published** under the Kimi K3.1 Pro license | MoE 2.8T total, **104B active** ; 896 experts, 16 active ; KDA + Gated DeepSeek Sparse Attention, native vision | 1M | **$2 / $10** (cache-hit input $0.20) ; Highspeed $4 / $20 | Vals Terminal-Bench 4.0: 63,64 % for $4,57/task, on par with GPT‑6.2 Astra; vendor: Terminal-Bench 4.0 65,7 with Claude Code, DeepSWE v1.1 75,5 |
| **GLM‑5.3** | Zhipu/Z.ai — API OpenAI- **and Anthropic-compatible**, GLM Coding Plan ; weights published under the GLM‑5.3 license (not MIT) | MoE **753B** total ; active count not officially documented | 1M (output 128K) | **$1.40 / $4.40** (cache input $0.26) | Vendor scores: Terminal-Bench 2.1 88.2 and Terminal-Bench 3.0 28.3; compare under an identical protocol |

**GLM‑5.4** is only offered in the GLM Coding Plan, with vision. Until it has a pay-as-you-go API, GLM‑5.3 remains the reference for the API, OpenRouter and self-hosting. Before a bake-off, check which version each access path actually serves and pin it in the protocol.

**Reasoning effort.** GLM‑5.3 and Kimi K3.1 Pro expose the same levels, `low`, `high` and `max` (`reasoning_effort` at Moonshot), with **`max` by default** on the API, and their thinking cannot be turned off. Kimi Code may set a different default depending on its version and plan, so always set the effort explicitly in a benchmark or an automation. For a short interactive task, start at `low` or `high`; keep `max` for long missions where its output cost is justified.

<!-- section: s-12 -->
#### Where they fit in *your* routing

```text
✅ High-volume review and low-stakes triage   → GLM‑5.3 (high): token price far below Opus, but cost per task must be measured
✅ Bulk extraction, classification, PR summaries → GLM‑5.3 or Kimi K3.1 Pro, in batch, when volume makes Sonnet/Terra expensive
✅ Frontend generation / web mock-up             → Kimi K3.1 Pro (good frontend signals, to be measured) if you step outside pure Scala
✅ Independent open-weight second opinion    → a model from a 3rd training school can expose blind spots shared by Claude and GPT
✅ Sensitive / air-gapped code / sovereignty     → GLM‑5.3 self-hosted (review the GLM‑5.3 license): nothing leaves your infrastructure
```

```text
❌ Daily Scala driver in place of Sonnet 5.5: capable, but you lose the ecosystem (Claude Code, subagents, mature Metals MCP)
❌ Short interactive task on Kimi K3.1 Pro at max effort: latency and verbosity, a bad buy; use low/high
❌ Critical architecture decision with no second opinion: keep Opus/Fable or get a genuine second opinion from Sol. Open-weight models are challengers here
❌ “Replacing” local Qwen: wrong category (see the pitfall above)
```

<!-- section: s-13 -->
#### Occasional access to GLM via OpenRouter

For this workflow, do not add a dedicated GLM subscription by default. **GLM remains a fallback model**, called through OpenRouter when Claude Code, Codex, and local Qwen have not solved the problem. This keeps model diversity without adding another account, key, and plan to track.

If GLM becomes a weekly tool or delivers a measurable gain on a class of tasks, then reconsider direct Z.ai access. Until that threshold is reached, simplicity wins.

<!-- section: s-14 -->
#### The rest of the cluster (for context, not to adopt everything)

`MiniMax M3` remains MiniMax's frontier model: it combines frontier coding, 1M context *and* native multimodality, with published weights (428B total, 23B active). Its successor M3.1 has been announced but is not yet available; the most recent usable version is `MiniMax M3.1 Flash` (`minimax/minimax-m3.1-flash` on OpenRouter): same architecture, 1M context, text, image and video input, $0.15/$0.60 /M, under the MiniMax Community license, non-commercial by default. `DeepSeek` offers V4 Pro and V4.1 Flash (`deepseek-flash`, $0.15/$0.60 /M off-peak, $0.30/$1.20 at peak hours), unbeatable on cost versus long context for bulk triage. None is "the best everywhere": the open-weight scene is a tight cluster where the right choice depends on the task and the price, not on a global ranking.

<!-- section: s-15 -->
#### Two caveats to keep in mind

1. **Provenance and distillation.** Kimi identified itself as “Claude” in at least one reported exchange. This anecdotal self-identification **is not proof of distillation** and supports no scientific or contractual conclusion about the training data. If provenance matters to a client, require documentation from the vendor and treat the information as unknown until it is published.
2. **Benchmark methodology.** Vendor tables mix different harnesses (KimiCode, Claude Code, Codex, mini-SWE-agent), and Kimi is sensitive to whether *thinking* history is preserved. The reported gaps are often under one point: they do not always survive a change of harness. The rule is unchanged: **a controlled bake-off on your real tasks** (pinned versions, fixed permissions, deterministic acceptance tests, cost per accepted change), not adoption based on a leaderboard.

<!-- section: s-16 -->
#### Scala bake-off protocol: Kimi versus GLM

Do not compare only the final answers. Use at least **15 private tasks**, never published, split
across:

```text
3 subtle Scala 3 bugs: givens, implicits, variance, opaque types
3 Play / Tapir / Pekko enhancements spanning 3 to 8 files
3 Spark / concurrency / performance tasks
3 PR reviews with known seeded defects
3 testing tasks: ScalaTest, ScalaCheck, mutation testing
```

Protocol: same commit, same initial worktree, same tools, same time limit, same network, same context package, same stopping criteria and **three repetitions per task**. Test Kimi and GLM separately at `high` and at `max`. If the harnesses cannot be identical, publish two matrices and do not attribute the gap to the model alone.

Required measurements:

```text
- task accepted by tests and human review
- compilation, targeted tests, mutation score
- detected security or contract defects
- added/deleted lines and touched files
- number of retries, tool calls, and identical loops
- input, cache, reasoning, and output tokens
- total API cost, latency, and human minutes through merge
- pass@1 success rate and stability across three runs
```

Adopt GLM or Kimi for a workflow only if it lowers the cost per accepted change **without** weakening the guardrails. A higher vendor score with more human corrections is a regression, not a gain.

<!-- section: s-17 -->
## Decision rules by task

<!-- section: s-18 -->
### When to use **Fable 5.2** (Mythos-class)

Fable 5.2 costs twice as much as Opus 5.5 per token ($8/$40 versus $4/$20). Anthropic recommends starting with **Opus 5.5 `medium`**, moving up to `high`, and then reserving Fable 5.2 for cases where evals still fall short or for genuinely long-horizon work. For a capability escalation, try **Fable `low`** before routinely pushing Opus to `Extra`/`Max`:

```text
✅ Full framework migration (Play 2 → 3, Pekko, Spark upgrade)
✅ Autonomous session spanning hours or days without supervision
✅ Cross-module refactor across > 10 interdependent files
✅ Debugging a business logic bug whose cause is far removed from its symptom
✅ Architecture decision with no obvious answer after trying Opus 5.5 High
✅ Task you would otherwise pay a senior engineer half a day to complete
```

```text
❌ Well-scoped, bounded task: Sonnet 5.5 or Opus 5.5 offer better value
❌ Diff review or PR summary: more than needed, at unnecessary cost
❌ Boilerplate or fixture generation: Qwen or Haiku are sufficient
❌ One-liner or targeted patch: Luna High, Sonnet 5.5 Medium, or Aider
❌ Difficult but interactive task with you in the loop: Opus 5.5 Medium/High is usually enough
```

> **5.2 positioning.** Anthropic recommends keeping **Opus 5.5 as the starting point** for most
> workloads. Fable 5.2 `low` is an **occasional advisor**, to be evaluated on a bounded, verifiable task; for a genuinely
> autonomous mission, start at `high` to reduce premature ends of turn. Measure the **cost per accepted
> change** on the private Scala benchmark rather than generalizing the vendor's results. Cache reads at
> $0.20/M improve the economics of long, stable prefixes. When the verifier is reliable, also test the
> **Low → retry High on failure** pattern, accounting for rework, latency, review, and human validation.

<!-- section: s-19 -->
### Prompting Fable 5.2: structuring a long mission

Fable 5.2 (1M window, up to 128K output) is not just a stronger Opus. It targets demanding reasoning and long-horizon work when Opus evaluations remain insufficient. Thinking block continuity and stable tool definitions become harness constraints, on top of per-message configurable effort. Reference: `https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2`. The levers below still apply to 5.2; the points specific to 5.2 (code ownership, over-delegation, premature ends of turn, append-only history, inherited instructions to purge) are covered in the Fable 5.2 note in the “Anthropic models” section.

Five specific levers:

1. **Mission charter at the top of the context, cached.** The initial block (goal, non-goals, invariants, stopping
   rules) must never change between turns: it benefits from prompt caching and acts as an anchor against drift in
   long sessions. Everything that changes (state, errors, diffs) goes after it.
2. **Explicit persistent state.** On a multi-hour mission, require a state file (`MIGRATION_STATE.md` in the
   worktree) that the model updates at each milestone: modules done, modules remaining, decisions made, blockers.
   This file, not the conversation, is the source of truth for context compaction or resumption.
3. **Checkpoints with exit criteria.** Split the mission into milestones verified by deterministic commands
   (`compile`, targeted tests, scalafmtCheckAll). Do not move to the next milestone until the current one is green.
4. **Route effort per turn without switching models.** Use `medium/high` for exploration, `xhigh/max` for a genuinely
   hard decision, and then `low/medium` for mechanical edits. Per-message effort preserves the cache
   and avoids paying for the maximum level across the whole trajectory.
5. **If compaction is needed, enforce its summary contract.** Ask it to explicitly preserve problems and
   resolutions, approaches tried or ruled out, decisions and constraints, current state, open questions, and details
   that are hard to reconstruct. Server-side compaction already handles this; for client-side compaction, never
   summarize in free-form prose without these fields.

Fable 5.2 mission template:

```text
# MISSION (static — keep unchanged throughout the session)
Goal: [specific migration / refactor]
Non-goals: [explicitly out of scope]
Invariants: public APIs, JSON contracts, behaviors listed in AGENTS.md
Max duration: [N hours] — Max cost: [N USD] — Max diff per milestone: [N lines]

# STOPPING RULES (static)
Stop and report immediately if:
- reaching the goal requires breaking an invariant
- the same milestone fails 2 times for different reasons
- build.sbt, a DB migration, or a public contract must change
- the remaining time estimate exceeds 2x the original estimate

# PROTOCOL (static)
1. Read AGENTS.md and MIGRATION_STATE.md.
2. Handle ONE milestone: short plan → diff → compile → targeted tests.
3. Update MIGRATION_STATE.md and commit the milestone.
4. Report progress: completed milestone, remaining milestones, new risks, and deviations from the plan.
5. Resume at step 2.

# STATE (dynamic — attach the current version of MIGRATION_STATE.md)
[state]
```

> **Fable 5.2 continuity.** Do not silently downgrade a session: Fable 5.1 and Opus 5.5 do not read
> Fable 5.2 thinking blocks. Also, do not edit old messages, the system prefix, or the tool list
> while reusing those blocks: the consistency check can return a 400 error. If a tool or
> model change is unavoidable, save the useful state in `MIGRATION_STATE.md`, then restart with a clean context.
> `tool_choice: any/tool` is not allowed on Fable 5.2; use `auto` and validate the result against a strict schema.

> **Operational note**: a safety fallback can change the model that actually runs. If the mission touches
> crypto or low-level security code, log that model, check that it keeps the expected capability level, and plan for
> this case in the stopping rule rather than discovering it mid-session.

<!-- section: s-20 -->
### When to use **Opus 5.5**

It is the **Claude Code default for autonomous agentic coding**. Its default effort is `medium`, which changes routing compared with Opus 5: start at `medium`, move up to `high` when the task is hard, and only use `Extra` (`xhigh`) or `Max` if the duration or evals justify it.

```text
✅ Full issue when Claude owns the exploration → patch → tests workflow
✅ Architecture, migration, and multi-module planning
✅ Root cause far from the symptom, difficult implicits/givens/effects
✅ Large refactor where overall consistency matters more than individual edits
✅ Independent review of a PR written by Codex
✅ Orchestrating read-heavy subagents with isolated context
```

```text
medium → default for agentic work
high   → difficult debugging, architecture, or long-horizon work
Extra  → >30 min and a genuinely long chain of work, beyond merely important tasks
Max    → exceptional use when maximum quality is the priority and gains are measurable
```

<!-- section: s-21 -->
### When to use **Sonnet 5.5**

The best Claude choice when **the senior developer keeps a firm hand on the work** or when the agentic task is well specified. Anthropic explicitly recommends `medium` for agentic coding and well-scoped multistep tool use, then `high` for longer or harder tasks.

```text
✅ Small reproducible bug
✅ Well-scoped local refactor
✅ Targeted business and property-based tests
✅ Stack trace → diagnosis → fix
✅ Clear feature with the architecture already decided
✅ Implementation worker following a plan from a human or Opus
```

```text
low    → simple transformation / prioritizing latency
medium → default for micro-development and well-specified agentic coding
high   → longer or harder task
Extra / Max → only if your evaluations show an improvement, otherwise switch to Opus 5.5
```

So the economic rule is no longer “Sonnet at maximum effort before Opus”. If Sonnet High fails on a capability limit, **Opus Medium** is often a better buy than a prolonged Sonnet Extra/Max run.

<!-- section: s-22 -->
### When to use **Haiku 5.5**

Routinely, for *high-frequency, low-risk* tasks:

```text
✅ Read-only subagents or low-risk extraction with verifiable output
✅ Log summaries and quick PR summaries
✅ Classification and routing
✅ Targeted edits < 20 lines
✅ Commit message generation
✅ Repetitive low-risk calls when the benchmark confirms the gain
```

> **Haiku 5.5 replaces Haiku 4.5 as the Claude worker.** It costs **$0.10/$0.50** as long as the prompt
> stays under 100 000 tokens (cache read $0.01/M), **ten times less than Haiku 4.5** and in the same price range as
> GPT‑6 Luna; above 100K input tokens, cache included, the price rises to $0.50/$2.50. 1M context, 128K output,
> adaptive thinking on by default, and **`effort` parameter supported (`medium` by default)**. Migration pitfalls:
> prefill now returns 400, `temperature`/`top_p`/`top_k` must be omitted, `budget_tokens` returns 400,
> thinking counts toward `max_tokens`, and a forced `tool_choice` is still accepted but removes thinking before the call.
> The tokenizer counts about 30 % more tokens than Haiku 4.5. Rule of thumb: keep subagent contracts
> **under 100K tokens** to stay in the lower price tier, which matches the isolation discipline of section 3.
> Haiku 4.5 is still active, but it can now be retired at any time with the usual 60 days' notice.

<!-- section: s-23 -->
### When to use **GPT‑6 Luna**

```text
✅ Micro-development: a local change whose direction you control
✅ Simple tests, fixtures, boilerplate, renames, and mechanical transformations
✅ Finding occurrences, summaries, logs, and PR summaries
✅ Worker/subagent whose output is verified immediately
```

OpenAI recommends starting Luna at **High**. Do not try to turn Luna into a frontier agent with Extra High: if the task becomes ambiguous or conceptual, move to Sol 6.2 rather than paying for long rework on a model that is too small.

<!-- section: s-24 -->
### When to use **GPT‑6.2 Sol**

```text
✅ Full standard issue: discovery → implementation → tests → PR
✅ Multi-file feature or nontrivial bug
✅ Independent review of a PR written by Claude
✅ Bounded migration, compatibility, and cross-cutting refactoring
✅ A serious second opinion on an architecture proposed by Opus
```

```text
Light       → well-specified issue, local patch, clear reproduction
Medium      → everyday agentic default
High        → complex feature, difficult root cause, migration, many edge cases
Extra High  → enough capability, with a genuine need for more analysis or verification
Ultra       → only when the work splits into independent investigations
```

<!-- section: s-25 -->
### When to use **GPT‑6.2 Astra**

```text
✅ Sol High fails because it lacks capability or judgment rather than because the context is polluted
✅ Security, auth, critical contract, or decision where the wrong direction costs multiple rounds of rework
✅ Highly ambiguous end-to-end workflow with many tools or computer use
✅ Occasional frontier reviewer for a high-impact decision
```

Start with **Astra Light**. For a genuinely frontier task, Astra Light can cost less overall than Sol Extra High followed by rework, because it avoids a wrong trajectory. Move up to Medium/High only if needed; Extra High/Ultra remain exceptional.

<!-- section: s-26 -->
### When to use **`ultra` mode in ChatGPT Work / Codex**

```text
✅ Codebase-scale mapping of a legacy application
✅ Multi-module migration in a dedicated worktree
✅ Parallel architecture, test, security, and performance audit
✅ Splitting a refactor into micro-PRs
✅ Assignment where several independent analyses add real value
```

```text
❌ One-shot “rewrite it cleanly”
❌ Short interactive task
❌ Poorly tested repo with no diff limit
❌ Direct changes to critical files without an approved plan
```

In this subsection, `ultra` means the **product's multi-agent orchestration mode**, not the `ultra` effort level
that some Codex SDKs now expose. It suits independent workstreams; avoid it when agents write to the same mutable state or when a single slow operation dominates the task. On a legacy application, start by mapping the code, building a debt register, and proposing characterization tests, then split the work into micro-PRs. Do not start by writing code.

Minimal template for an `ultra` mission:

```text
You are acting as a team of reviewers and agents on a legacy Scala application.

Roles to simulate:
- legacy architect
- Scala tech lead
- defensive security reviewer
- QA / test engineer
- skeptical maintainer

Goal:
[specific goal]

Constraints:
- no change to observable behavior without validation
- stop before modifying build.sbt, DB migrations, or public JSON contracts
- micro-PRs with fewer than 300 changed lines
- characterization tests before refactoring
- cite the files inspected for each conclusion
- distinguish facts, hypotheses, and recommendations

Expected output:
1. scope map
2. risks
3. debt register
4. priority characterization tests
5. plan in micro-PRs
6. proposed first PR, with implementation held until plan approval
```

<!-- section: s-27 -->
## Quick model selection matrix

```text
Micro-development with human control     → GPT‑6 Luna High / Sonnet 5.5 Medium
Low-risk reading / triage worker         → Haiku 5.5 / local Qwen / GPT‑6 Luna
Local patch requiring moderate judgment  → GPT‑6.1 Terra Medium
Standard end-to-end issue                → GPT‑6.2 Sol Medium
End-to-end Claude agent                  → Opus 5.5 Medium
Difficult feature or bug                 → GPT‑6.2 Sol High or Opus 5.5 High, depending on the task
Architecture or root cause dominates     → Opus 5.5 High
Cross-review                             → opposite family to the author, Medium by default
Codex post-PR follow-up                   → GPT‑6.2 Sol Medium (Goal / Heartbeat / Cloud)
Sol High falls short                     → GPT‑6.2 Astra Light
Opus High falls short                    → Fable 5.2 Low
Sequential long-horizon work > 30 min    → Opus 5.5 Extra (`xhigh`)
Parallelizable codebase-scale work       → GPT‑6.2 Sol Ultra, especially for read-heavy work
Most demanding frontier work             → Astra Medium+ / Fable Medium+ after demonstrating the need
```

Rule of thumb:

```text
The senior developer keeps control → fast, economical model.
The agent owns the workflow → Sol 6.2 or Opus 5.5.
Understanding matters more than the patch → favor Opus.
End-to-end execution is the priority → favor Sol 6.2.
A capability limit appears → Astra Light or Fable Low before extreme effort on the lower tier.
Use Ultra only when the problem has several genuinely independent dimensions.
```

<!-- section: s-28 -->
## Automatic routing of development tasks

The selection matrix should not stay purely manual. To avoid burning credits on simple tasks or, conversely, sending a critical task to a model that is too weak, add an explicit routing step before every agentic task.

The principle is not to choose the smartest model, but the smallest model capable of producing a mergeable result at an acceptable level of risk.

```text
Request / ticket / stack trace
→ classify the task
→ estimate difficulty + risk
→ select the smallest acceptable model
→ execute with limited permissions
→ deterministic tests
→ escalate on failure
→ log cost and quality
```

<!-- section: s-29 -->
### Recommended architecture

```text
CLI / IDE / ticket
→ task-classifier
→ context-builder
→ model-router
→ agent-runner
→ test-runner
→ reviewer
→ cost-quality log
```

| Component          | Role                                                         | Recommended model / tool                                                                              |
|--------------------|--------------------------------------------------------------|-------------------------------------------------------------------------------------------------------|
| `task-classifier`  | Classify the task, risk, and difficulty                      | **Jev** if the output is closed-ended; local Qwen / Haiku if open-ended reasoning is needed           |
| `context-builder`  | Find relevant files, relationships, tests, docs, and commands | Sourcebot, ScalaSemantic MCP, Codebase-Memory MCP if polyglot, rg, IntelliJ, Metals MCP, Context7     |
| `model-router`     | Choose the smallest acceptable model                         | Deterministic rules + Jev as a probabilistic signal; OpenRouter only for occasional escalation        |
| `agent-runner`     | Run with the right permissions                               | Codex, Claude Code subagents, Aider, OpenCode, Qwen Code                                              |
| `test-runner`      | Validate deterministically                                   | sbt, IntelliJ, Metals MCP, CI                                                                         |
| `reviewer`         | Review without writing                                       | The family opposite the writer: Opus 5.5 Medium or GPT‑6.2 Sol Medium; Astra/Fable only if critical   |
| `cost-quality log` | Measure cost, quality, review feedback, and rework           | Local scripts, tracking sheet                                                                         |

<!-- section: s-30 -->
### Jev: a decision layer, not a coding model

**Jev 1.14 (`jev-1.14.0`)** is TypeSafe AI's current System One model. It generates neither text nor code: it takes
a `state` and typed questions, and returns probabilistic decisions directly. The right mental model is a
**semantic “smart if”**: open-ended input, branches defined by the developer.

| Primitive | Use                                                             |
|-----------|-----------------------------------------------------------------|
| `Choice`  | pick among closed options: model, agent, skill, route           |
| `Score`   | rate on an ordered scale: risk, relevance, priority             |
| `Noul`    | estimate the probability that a statement is true               |

Jev 1.14 costs **$0.042/M input tokens** and does not bill output. The standard tier accepts **64K tokens per
request** and **32K for `state` + the longest question**; rate limits depend on the organization and
are shown in the console. A longer experimental context and image inputs exist under certain conditions, but they are not
the router's default. `jev-latest` points to `jev-1.14.0`: **pin the version** as soon as you calibrate thresholds,
because a distribution shift can invalidate risk thresholds.

> **OpenAI Decisions API.** The `POST /v1/decisions` endpoint is now generally available on `gpt-6-luna`, with
> typed `predicate`, `choice`, and `score` answers. Up to **400 questions** can share the same input; text,
> images, and structured data are supported depending on the field. Standard price: **$0.10/M input tokens**, **$0.01/M
> cached input tokens read**, no output billing; cache writes, long inputs, and regional processing
> follow their own pricing. For the `task-classifier` and `model-router`, compare Decisions and Jev on the same
> questions with per-task and per-risk calibration, never on token price alone.

In this workflow, the best candidates are:

```text
✅ task / risk / difficulty classification
✅ model routing: Luna / Sol / Astra / Sonnet / Opus / Fable
✅ progressive selection of a few skills from a large catalog
✅ triage of subagent results and assessment of context relevance
✅ topic-shift signal / “should we consider compaction?”
✅ filtering notifications and decisions that deserve human attention

❌ writing or explaining Scala
❌ open-ended architecture or root-cause analysis
❌ calculation, counting, or comparing dates
❌ deciding alone on a push, deployment, deletion, secret, or DB migration
```

Recommended architecture:

```text
deterministic rules
→ Jev for a frequent, closed-ended judgment
→ code combines probabilities + thresholds
→ generative LLM for open-ended reasoning or insufficient confidence
→ human for a critical or irreversible action
```

**Type-safe ≠ correct.** The “zero hallucinations” claim mainly means that Jev does not step outside a declared structure or
set of options; it can still pick the wrong option. An independent evaluation of **346 009
requests / 37 datasets** found well-calibrated `Choice` probabilities, but also showed that a universal threshold of
`0.5`
is a poor fit for some binary tasks: thresholds must be **calibrated per task and per risk level**.

Three integration rules:

1. **Code keeps the authority.** Deterministic signals (`touches_security`, critical file, destructive action)
   always override Jev.
2. **Minimal state.** Jev also suffers from *context rot*; filter before the call and send only what actually
   changes the decision.
3. **Test stability.** On `Choice`, occasionally reorder the options; evaluations of `jev-1.13`
   report possible order sensitivity, which should be rechecked on `jev-1.14.0`. An adversarial `state` can also influence the answer: Jev is a signal, not a sandbox.

<!-- section: s-31 -->
### Minimal classification

The router must produce a structured decision, not a free-form answer. Example of expected output:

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
  "model": "qwen | haiku55 | sonnet55 | opus55 | fable52 | gpt6_luna | gpt61_terra | gpt62_sol | gpt62_astra | gpt61_sol | gpt6_astra",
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

**Signal hierarchy**: deterministic criteria (`touches_*`, `expected_files`, expected diff size) are
the *primary* triggers for routing and escalation. If the classification comes from **Haiku/Qwen**, `confidence` remains
a secondary, poorly calibrated self-estimate. If it comes from **Jev**, use the returned distribution and `confidence`,
but with a **threshold calibrated per question and per risk level**, never a universal `0.75`. In both
cases, high confidence must never *de-escalate* a critical deterministic signal.

`reasoning_effort` must be normalized per surface: Claude uses `low | medium | high | xhigh | max` on
supported models, with **Opus 5.5 and Haiku 5.5 at `medium`** by default; Codex shows **Light | Medium | High |
Extra High | Ultra**, while the OpenAI API exposes `low | medium | high | xhigh | max` values
depending on the model. `multi_agent` remains a separate orchestration decision. Effort is a quality and cost lever,
but a higher tier at low effort can cost less overall than a lower tier pushed to the extreme.

<!-- section: s-32 -->
### Automatic routing matrix

| Detected signal                                              | Initial model                 | Escalation                                                                    |
|--------------------------------------------------------------|-------------------------------|-------------------------------------------------------------------------------|
| Summary, triage, grep, simple logs                           | Haiku 5.5 / Qwen              | Sonnet 5.5 Medium if ambiguous                                                |
| Boilerplate, DTOs, fixtures, mechanical edits                | GPT‑6 Luna High               | Sonnet 5.5 Medium if types or domain are subtle                               |
| Simple test or localized regression test                     | GPT‑6 Luna High               | Sonnet 5.5 Medium if an important business rule is involved                  |
| Targeted patch, human keeps the direction                    | Luna High / Sonnet 5.5 Medium | Sol 6.2 Light/Medium if exploration is needed                                 |
| Bounded patch needing intermediate judgment                  | GPT‑6.1 Terra Medium           | GPT‑6.2 Sol Medium if exploration is needed |
| Bounded business feature, 1 to 5 files                       | GPT‑6.2 Sol Medium            | Sol High if difficult; Opus Medium for review                                 |
| Feature across 5 to 10 files with invariants                 | GPT‑6.2 Sol Medium/High       | Opus 5.5 High if architecture or root cause dominates                         |
| Subtle Scala bug, implicits, givens, effects                 | Opus 5.5 High                 | Sol High for an independent hypothesis; Fable Low if capability falls short   |
| Bounded multi-module migration                               | GPT‑6.2 Sol High              | Opus High for review; Astra Light if Sol plateaus                             |
| Codebase-scale refactor                                      | Opus 5.5 High                 | Extra if long-horizon; Fable Low if Opus plateaus                             |
| Review of a Codex PR                                         | Opus 5.5 Medium               | High if the risk is critical                                                  |
| Review of a Claude PR                                        | GPT‑6.2 Sol Medium            | High, then Astra Light if the risk is frontier-level                          |
| Autonomous follow-up of a Codex PR                          | GPT‑6.2 Sol Medium            | High if diagnosis is hard; Sol 6.1 Medium if 6.2 is unavailable               |
| Security / auth / critical contract                          | GPT‑6.2 Astra Light + human     | Astra Medium/High + Opus High review                                          |
| Independent read-heavy axes                                  | GPT‑6.2 Sol Ultra             | Astra Ultra only if the extra capability is genuinely needed                  |
| Change to `build.sbt`, dependencies, DB, public JSON contract | No automatic writes          | Plan + human validation                                                       |

<!-- section: s-33 -->
### Escalation policy

Automatic routing should work as a controlled cascade:

```text
Verifiable micro-loop: Qwen / Haiku / GPT‑6 Luna High / Sonnet 5.5 Medium
→ agentic ownership: GPT‑6.2 Sol Medium / Opus 5.5 Medium
→ difficulty: Sol High / Opus High
→ capability limit: Astra Light / Fable Low
→ higher effort only when capability is sufficient but reasoning is lacking
→ Ultra only if parallelizable
→ human
```

**Do not just switch models in the middle of a conversation that is going off the rails.** If the failure comes from a polluted
trajectory (a wrong hypothesis repeated, hallucinations piling up, fixes that introduce new errors), the
context itself is part of the problem. Before going from Sonnet 5.5 → Opus 5.5, Sol 6.2 → Astra, or Opus 5.5 → Fable 5.2:

```text
1. Stop write mode.
2. Produce HANDOFF.md: goal, diff status, verified facts, failed attempts, current error, unknowns.
3. Open a fresh session with only the spec + AGENTS.md + HANDOFF.md + relevant files/diff.
4. Escalate the model in that new session if the difficulty still warrants it.
```

**Capability** escalation is useful on a cleanly framed problem; it must not carry over the conversational
debt of a session that is already biased.

Escalate automatically if:

```text
- a critical deterministic signal is present (sensitive touches_*, diff outside the limits)
- LLM self-confidence < 0.75, or Jev confidence below the calibrated threshold for this decision
- the same compilation error occurs 2 times
- a targeted test remains red after 2 fixes
- diff outside scope
- more files changed than planned
- more than 300 unexpected lines of diff
- build.sbt, plugins.sbt, a DB migration, or a public JSON contract is touched
- public API changed
- router detects security, concurrency, performance, or money
- model explicitly reports high uncertainty
- estimated cost of an error exceeds the cost of the higher-tier model
```

Interrupt (without escalating automatically) if:

```text
- max_cost_usd is reached (local budget)
- max_duration_minutes is reached (wall-clock timeout):
  a looping agentic session is a distinct failure mode from a session that fails,
  and escalating to a more expensive model will not fix the loop.
```

De-escalate automatically if:

```text
- purely textual task
- no write mode required
- no business risk
- fewer than 20 lines expected
- single file
- deterministic goal
- highly targeted existing test
- stable project context that is already known
```

<!-- section: s-34 -->
### Non-automation rules

Never let a router decide on its own to write to:

```text
- build.sbt
- plugins.sbt
- resolvers
- dependency versions
- DB migrations
- public JSON contracts
- security
- authentication
- authorization
- concurrency
- money handling
- data deletion
- deployment or infrastructure scripts
```

In these cases, the router may only propose:

```text
- recommended model
- plan
- likely files
- tests to run
- risks
- stopping rule
```

<!-- section: s-35 -->
### Recommended Claude Code subagents

**Codex 6.2 calibration.** For a GPT‑6.2 Sol or Astra parent, start subagents on the same model and the same effort
(official OpenAI recommendation). Then lower the tier for genuinely mechanical tasks whose
output can be checked: Luna/Haiku for grep, extraction, logs, and summaries; Sol/Opus for invariants, architecture, and
root cause. The same measurement principle applies on the Claude side. A reviewer from the other family remains an
independent session, not a cheaper worker for the author.

Claude Code is the best place to apply this routing day to day, because subagents can have their own
context, tools, and permissions.

```text
researcher
- Model: Haiku / Qwen if external
- Mode: read-only
- Role: find files, usages, tests, and documentation

scala-implementer
- Model: Sonnet 5.5 `medium`
- Mode: write access limited to the repo
- Role: implement bounded tasks under a clear plan

hard-debugger
- Model: Opus 5.5 `high`
- Mode: limited write access, plan required
- Role: subtle Scala bugs, implicits, effects, and distant causes

migration-planner
- Model: Opus 5.5 `high`; Fable 5.2 `low` (one-off decision) or `high` (long assignment) if Opus hits its ceiling
- Mode: plan-first, dedicated worktree
- Role: multi-module migrations, lengthy refactors, and a strategy for splitting the work
- Note: evaluate Dynamic Workflows (Opus 5.5 + many parallel subagents)
  as an alternative to a single Fable agent for codebase-scale migrations

reviewer
- Model: Codex / GPT‑6.2 Sol `medium`; Astra `light` if critical
- Mode: no-write
- Role: independent review, classifying findings as blocking / important / optional

pr-summarizer
- Model: Qwen / GPT‑6 Luna
- Mode: no-write
- Role: PR summary, release notes, final checklist
```

<!-- section: s-36 -->
#### Context isolation: the main role of subagents on long tasks

The benefit of subagents is not just parallelism. Each subagent works in a **fresh, isolated context
window**, so the parent does not need to accumulate the searches, logs, discarded files, and dead ends of
each subtask. This isolation protects the main context from *context rot*.

The recommended split is:

```text
PARENT
- goal
- constraints and non-goals
- approved plan
- decisions made
- current diff
- essential evidence
- open risks

SUBAGENTS
- exploring many files
- searching with Sourcebot / rg
- call paths, hierarchies, usages, and given chains via ScalaSemantic
- cross-language structural graph via Codebase-Memory when Java/Kotlin/Scala coexist
- live investigation of types, givens, and diagnostics via Metals
- external documentation
- large logs and test suites
- mapping a legacy module
```

Decision rule:

```text
Will the details of this subtask still be useful to the parent after it finishes?

NO → isolate it in a subagent
YES → keep it in the parent context
```

The delegation message must be a **contract**, because the subagent should not depend on the parent's entire
conversation history:

```text
Assignment:
[precise scope]

Mode:
read-only / bounded write

Find:
[specific questions]

Do not do:
[out of scope]

Return only:
1. conclusion
2. file:line evidence
3. relevant tests or commands
4. remaining uncertainties

Target response: < 1–2K tokens.
```

The return value is an interface, not a transcript. If a subagent reads 80K tokens and returns 1,5K, the isolation is
worthwhile; if it reads 10K and returns 8K, it has mostly moved the noise around. A simple metric to track on long
tasks is:

```text
isolation_ratio
= tokens consumed by the subagent
/ tokens returned to the parent
```

So the right pattern is **map → reduce**: several specialized workers spend context locally, then the
parent synthesizes a few short results. Avoid the opposite anti-pattern (seven agents that each read the repo and
return ten-page reports), which recreates *context rot* in the root context.

For **your solo Scala workflow**, also treat fan-out as a token/quota budget:

```text
default                            → 1 active agent
2 independent investigations       → 2 read-only subagents
2 independent User Stories         → 2 writers maximum to start (WIP includes PRs in review)
3+ parallel sessions               → only if gains and review capacity are measured
writer                             → always 1 per branch / PR / worktree
```

At a minimum, log `parallel_sessions_peak`, `subagent_count`, and `subagent_tokens`. A subagent protects the parent's
context, but it loads its own context: it is never “free”. If it brings neither useful isolation nor
genuinely parallel work, do not launch it.

For coordination, prefer a **star topology**: the parent delegates independent contracts and synthesizes
the results. Avoid teams where agents talk freely, share a mailbox, or divide mutable state among themselves.
In this guide, the “coordinator” should remain a **simple delegator**, not a social system of agents.

> **Claude Code orchestration**: **Agent View** is for supervising several sessions and tasks;
> **Agent Teams** enables collaboration between instances but is still experimental; **Ultrareview** is a multi-agent cloud
> review in research preview. **Remote Control** lets you supervise a local session from another device
> while keeping execution and MCP servers on the local machine. These surfaces complement subagents; they do not
> change
> the “one writer per worktree” rule.

> **`You should know` mod (2.1.287+)**: `cc-plugin-you-should-know` runs a side agent during long tasks
> and shows above the prompt the things you or Claude might miss. It is **disabled by default** and
> is enabled with `/plugin enable cc-plugin-you-should-know@builtin`. Treat it as an opportunistic heads-up,
> never as an independent reviewer, an oracle, or a gate: its remarks still need to be tied to evidence,
> a test, or a verifiable diff.

> **Claude Code 2.1.27x: finer-grained isolation.** Since 2.1.277, a custom or plugin-provided subagent can
> declare `omitClaudeMd` to skip loading the user, project, and local `CLAUDE.md` files; managed policies
> are still loaded. Reserve this mode for highly specialized exploration workers whose delegation contract already
> contains all the context they need. The same version lets you attach `allowed_domains` to a
> Bash/PowerShell/Monitor command: network access applies to that command, not to the whole session. This **confirms**
> the
> “minimal context per subagent” and “minimal permissions per subtask” rules, without justifying removing
> project context from an implementer that needs it.
>
> Since 2.1.278, Auto mode uses a **server-side classifier** by default on supported surfaces, and
> Anthropic
> states that this classifier adds no classification cost; `/status` shows whether `Auto mode server` is active.
> This removes routing overhead, not authorization or review requirements. Finally, plugins and skills
> become testable artifacts themselves: `claude plugin eval` (2.1.269) runs a suite of scored, reproducible
> evaluations with JSON/HTML output, while `/skill-doctor` helps spot skills that are loaded but unused.
> A persistent plugin or skill change should therefore go through eval + review before promotion.
>
> Later versions add two complementary tools to prevent harness drift. Since **2.1.283**,
> `/doctor prompt-audit` (alias `/checkup prompt-audit`) audits `CLAUDE.md`, skills, agents, and commands to find
> the
> instructions that have become obsolete or contradictory after a model generation change. And in
> non-interactive mode, **`--bare`** is now documented as the way to launch a minimal harness: no
> auto-discovery of hooks/plugins/MCP/memory/instructions, and since 2.1.286 only explicitly named MCP servers
> are connected, with no system reminders or background tasks. Use `--bare` for **reproducible evals and
> scripts**, not as the everyday default mode.

<!-- section: s-37 -->
### OpenRouter for occasional API routing

In **this specific solo workflow**, the main routing does not need an API gateway. The five everyday paths already
have their own surface and their own budget:

```text
Claude Code        → Claude Max subscription
Codex              → ChatGPT subscription
Local Qwen         → MLX / llama.cpp / local endpoint
GitHub Copilot     → GitHub Copilot subscription
JetBrains AI       → JetBrains AI subscription
```

The remaining API need is **exceptional**: when Claude Code and then Codex are still stuck and you want an opinion
from another model family, for example **GLM, Kimi, Gemini, Grok, or a new model to evaluate**. In that
case, **OpenRouter is the best default**: a single key, no server to maintain, quick access to many
models and providers, centralized billing, and availability fallback.

```text
Persistent blocker
→ extract the minimum useful context
→ OpenRouter
   ├── GLM
   ├── Kimi
   ├── Gemini
   ├── Grok
   └── new model to test
→ compare the analysis with Claude / Codex
→ human decides
```

**Do not automatically route everyday work to OpenRouter.** The choice of fallback model must stay
explicit: the whole point is to get another perspective, not to let a router silently pick
a different family.

<!-- section: s-38 -->
#### Fallbacks: across providers yes, across models not by default

OpenRouter can switch between providers automatically. For this guide, distinguish two levels:

```text
Same model, provider A unavailable
→ same model, provider B
→ YES: resilience without changing the nature of the reviewer

GLM unavailable
→ Gemini
→ Kimi
→ Grok
→ NO by default: the model change must stay visible and deliberate
```

For a technical investigation, always log **the model that was actually used**. A cross-model fallback can
hide the reason a conclusion differs from Claude's or Codex's.

<!-- section: s-39 -->
#### Local Qwen: keep it direct

Do not add OpenRouter just to standardize access to Qwen. `llama.cpp`, MLX, or the local harness can already expose an
OpenAI-compatible endpoint. As long as there are only one or two local models, the extra layer does not add enough
value:

```text
Local Qwen
→ llama-server / MLX
→ Qwen Code / OpenCode / local script
```

<!-- section: s-40 -->
#### Confidentiality with an aggregator

Providers reachable through OpenRouter may have different retention policies. For sensitive professional
code:

```text
- never send the entire repository by default
- prefer a minimal reproducer, a few types/methods, the stack trace, and the targeted test
- anonymize business context where possible
- explicitly choose providers compatible with the project's retention requirements
- keep the most sensitive code local or with already-approved direct providers
```

<!-- section: s-41 -->
### Metrics to log

The router must be tuned on real data, not on intuition. For each agentic task, log:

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

After two weeks, adjust the thresholds:

```text
- if Qwen often fails on a task type, route directly to Sonnet
- if Sonnet succeeds on a task type without review feedback, skip Opus
- if Opus sharply reduces correction loops, keep it for that class of task
- if Opus `xhigh/max` is enough where you used to send Fable, step down
- if Fable does not reduce human rework, reserve it for genuinely long sessions
- if `max` only finds optional issues, step down to `high` or `medium`
```

<!-- section: s-42 -->
### Minimal router prompt (generative fallback)

If Jev is available and the outputs are closed-ended, prefer atomic `Choice` / `Score` / `Noul` calls and combine
the results in code. The prompt below remains useful when open-ended reasoning is needed or as a comparison
baseline.

```text
You are a software development task router for a Scala/Java/Play/Spark project.

Analyze the request below and return only valid JSON.

Goal: choose the smallest model capable of producing a mergeable result at an acceptable level of risk.

Consider:
- task type
- difficulty
- business risk
- likely diff size
- likely number of files
- need for write access
- need for external documentation
- Scala-specific risk: implicits, givens, effects, and JSON serialization
- critical files and areas: build.sbt, DB migrations, auth, security, concurrency, and money
- model, effort, and if needed `pro` or multi-agent mode (`ultra` in the product)
- cost and duration cap
- escalation rule
- stop conditions.

Deterministic signals (critical files, diff size) take priority over your self-confidence.

Request:
[PASTE THE REQUEST]

Available context:
[PASTE FILES, STACK TRACE, DIFF STAT OR SUMMARY]
```

<!-- section: s-43 -->
### Guiding principle for routing

```text
The router does not choose the smartest model.
It chooses the cheapest model capable of producing a mergeable diff,
with an explicit escalation rule as soon as risk or uncertainty increases.
```

<!-- section: s-44 -->
## Impact on the monthly budget

*(indicative relative order based on standard API prices; subscriptions and quotas do not convert
mechanically into API dollars)*

| Model               |      API price input/output per M  | Volume recommendation                                                                             |
|---------------------|------------------------------------:|---------------------------------------------------------------------------------------------------|
| Local Qwen          |                                   0 | Pre-analysis and safe high-volume tasks                                                           |
| **Jev 1.14**        | **$0.042/M input; output free**     | Decision layer: high-frequency classification, routing, scoring, and skill selection              |
| **GPT‑6 Luna**      |                   **$0.10 / $0.50** | Codex micro-dev, workers, triage, simple tests                                                    |
| **Haiku 5.5**       |                   **$0.10 / $0.50** | Subagents, triage; ×5 price tier if input > 100K; configurable `medium` effort                        |
| **GPT‑6.2 Sol**     |                        **$2 / $10** | Codex agentic default; an excellent value point before Astra                                      |
| **Sonnet 5.5**      |                        **$2 / $10** | Claude micro-dev default; `medium` for well-specified agentic coding                              |
| **Opus 5.5**        |                        **$4 / $20** | Claude agentic default at `medium`; `high` for hard tasks                                         |
| **GPT‑6.2 Astra**   |                        **$8 / $40** | Capability escalation; start at Light                                                             |
| **Fable 5.2**       |                        **$8 / $40** | Claude frontier; start at Low for a capability escalation                                         |
| Extra / Max / Ultra |                            variable | Use only after measuring: more effort does not mean a better cost per completed task              |

> **Price per token is not TCO.** Also evaluate Fable 5.2 `low` on bounded, verifiable tasks: it can cost less per solved task
> than a lower-tier model that searches, rereads, and backtracks more; conversely, Opus 5.5 `medium` can reach the
> same quality as Fable on some workloads for a fraction of the cost. The local benchmark must therefore measure
> **cost per accepted change**, rework, and human minutes.

<!-- section: s-45 -->
## Rule against burning credits

Only launch Fable 5.2, GPT‑6.2 Astra, Opus 5.5 `Extra/Max`, or a costly `Ultra` mode if you can provide:

```text
- specific goal
- constraints
- likely files or modules
- acceptance criteria
- tests to run
- non-goals
- explicit diff limit
- cost and duration cap
- stopping rule
```

A very strong model given a vague prompt does not produce a good result: it produces more expensive drift.

> **Enforced caps rather than discipline alone.** Several Claude Code settings turn this rule into a
> guardrail: `maxEffortLevel` caps effort across all providers; a deny rule targeting a tool parameter
> (for example `Agent(model:opus)`) blocks launching a subagent on an expensive model; `CLAUDE_CODE_SUBAGENT_MODEL`
> sets the subagent model; `fallbackModel` lists up to three fallback models tried in order (log
> them, see above); `/usage` breaks down consumption by skill, subagent, plugin, and MCP server; and
> hooks see the current effort through `$CLAUDE_EFFORT`. On the API side, **task budgets** (beta
> `task-budgets-2026-03-13`, `output_config.task_budget`) give the model a token budget for the whole agentic
> loop: it is an **advisory** budget, not a cap, and must be backed by `max_tokens` and a
> client-side cap; its value is part of the rendered prompt, so changing it breaks the cache. Check the docs for the list
> of supported models before using it on Fable 5.2 or Opus 5.5.

<!-- section: s-46 -->
#### Pre-flight checklist before any task with an estimated cost > $2

Before launching Fable 5.2, GPT‑6.2 Astra, high-effort Opus 5.5, or a multi-agent session, go through this checklist.
Every unchecked box is a reason NOT to launch, and to step down in model or scope.

□ Goal stated in 1 sentence with an action verb □ Non-goals made explicit (at least 2)
□ Relevant files/modules identified (exact paths)
□ Testable acceptance criterion defined □ Targeted test command ready to run □ Maximum acceptable diff set (e.g. <
300 lines)
□ Cost cap set (e.g. $5) and duration cap set (e.g. 30 min)
□ Stopping rule stated ("stop if [condition]")
□ The plan was approved by the human BEFORE write mode □ Dedicated worktree created if the task touches > 5 files □ Minimal
context prepared (no "here's the whole repo")

Quick cost estimate (order of magnitude):

| Task                | Model       | Estimated tokens    | Estimated cost |
|---------------------|-------------|---------------------|-------------|
| 3-file feature      | Sonnet 5.5  | ~20K in / ~5K out   | ~$0.09      |
| Multi-module bug    | Opus 5.5    | ~50K in / ~10K out  | ~$0.40      |
| Framework migration | Fable 5.2   | ~200K in / ~50K out | ~$3.60      |
| Astra max audit     | GPT‑6.2 Astra | ~100K in / ~20K out | ~$1.60      |

If the estimated cost is more than 3x the cost of the lower-tier model for the same task, the quality difference must be
justified by the risk.
"Smarter" is not a justification.
---

