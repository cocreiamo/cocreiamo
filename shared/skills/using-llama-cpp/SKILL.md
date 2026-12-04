---
name: using-llama-cpp
description: "Use when serving an open-weight model to a coding agent with llama-server: prompt-prefix reuse across turns, sliding-window and recurrent models, tool-call parsing, speculative decoding, new architectures and measuring the cache."
metadata:
  family: technology
  paths:
    - "**/*.gguf"
    - "**/llama*.toml"
    - ".github/workflows/*agent*"
---

# Using llama.cpp as the server of a coding agent

How llama-server behaves when an agent calls it turn after turn. Read on 2026-11-30 in the tree and the issues of ggml-org/llama.cpp (master that day) in a study for a local model on a hosted runner; the tree moves fast, so pin a build and read again before relying on a line. Choosing a model is `using-local-models`.

## Use this when

- Serving a model with `llama-server` to an agent that calls it many times.
- A long session re-reads its whole prompt on every turn.
- A model calls a tool that was never declared, or its tool calls do not parse.
- Adopting a model whose architecture llama.cpp gained recently.

## Rules

1. **llama-server reuses the longest matching token prefix of the previous request by itself (`cache_prompt`).** `--cache-reuse N` is a separate mechanism, off by default: it shifts chunks that are not part of the prefix, and the server disables it when the memory cannot shift. Anything that changes early in the prompt (system prompt, tool list, how earlier messages are rendered) forces a full re-read. Read in `tools/server/README.md` and `tools/server/server-context.cpp` (lines 1440 to 1448 and 4108 to 4113) of master at commit 779b413a673d8c05b3be7c7108bf5d5e45841f9b, 2026-11-30.
2. **`--swa-full` makes a sliding-window model reusable like a full-attention one, because the server sets `n_swa = 0`.** The cost is a full-size KV cache. The flag is ignored on a model with no sliding window. Read in `server-context.cpp` at the same commit, lines 1119 and 1453 to 1459, 2026-11-30.
3. **A model with recurrent or convolutional state cannot roll that state back.** This covers Gated DeltaNet, Mamba and short convolutions (Qwen3.5 and 3.6, Inkling 2, LFM). llama-server can only restore a context checkpoint; since PR #24176 (merged 2026-06-23) it creates one at every user message, so each turn re-reads at least the previous assistant reply. Issue #24055 (context checkpoints always invalidated on hybrid and recurrent models) is still open and its fix, PR #25592, is not merged. Read with `gh` on ggml-org/llama.cpp, 2026-11-30.
4. **Measure the cache instead of trusting theory.** Read the cached and prompt token counts in each response's `timings`, and log at `-lv 4` to catch "forcing full prompt re-processing". Read in issue #24055 and in an article on keeping the cache warm (vincentschmalbach.com, "why llama.cpp reprocesses the whole prompt after every tool call", 2026-11-10), 2026-11-30. Unverified: the exact field names in the pinned build.
5. **Starting settings, each to be verified by a first test:** `--parallel 1` (one slot, so every request returns to the cache), `--cache-ram` large enough to hold the cache, `--swa-full` for a sliding-window model, a pinned build, low reasoning, a fixed tool list and no summarising of the history by the agent. Unverified: assumed from rules 1 to 3 and not yet measured.
6. **Tool calls are parsed per model family in `common/parsers/` (gpt-oss, gemma4, qwen3-coder, cohere2moe, inkling, minimax-m3 and others).** For every other model an auto-parser derives the format from the Jinja template. Serve with `--jinja` and a pinned template. Read in the llama.cpp tree and in `docs/autoparser.md`, 2026-11-30.
7. **llama.cpp does not yet constrain tool calls with a grammar, so a model can call a tool that was never declared.** The harness must answer with an error so the model corrects itself. Read in issue #32966: the maintainer's reply points to discussion #32180, 2026-11-30.
8. **EAGLE3, MTP, DFlash and DSpark drafts are all chosen with `--spec-type`, but no published speed-up was measured on CPU (none found on 2026-11-30).** The EAGLE3 PR itself flags MoE drafts for gpt-oss as having a performance issue. Read in `tools/server/README.md` and PR #18039, 2026-11-30. Unverified on CPU.
9. **Do not build a pipeline on an architecture added to llama.cpp in the last few weeks.** Within two weeks of its merge Inkling 2 had more than 20 open issues, among them output made entirely of "?" reported also with `-ngl 0` (#32778) and a reasoning budget that never ends (#32836). Pin a build and smoke-test it on CPU first. Read with `gh issue list --search inkling`, 2026-11-30.
10. **Do not quantise the KV cache below q8_0: q4_0 degrades tool calling.** Unverified: read in a blog post that a summarising tool returned, not at a primary source. Source: the second study, section 2.5.

## Questions to answer before proposing

- Which of the layers of the model keep recurrent state, and is the cache measured per turn?
- Is the build pinned, and was the architecture merged long enough ago?
- What does the agent do when the model calls an undeclared tool?

## Where the result goes

The server flags to the repository's task that starts it; the measured cache ratio to its checks. Related skills: `using-local-models`, `using-mise`.
