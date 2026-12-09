---
name: using-local-models
description: "Use when choosing an open-weight model to run on CPU for a coding agent, for example on a hosted runner: classifying its attention, the size of its KV cache, quantisation, what limits speed, how far a vendor's benchmark figure can be trusted and what a free runner offers."
metadata:
  family: technology
  paths:
    - "**/*.gguf"
    - "**/llama*.toml"
    - ".github/workflows/*agent*"
---

# Using local open-weight models

What is known for choosing a model that runs on CPU on a 16 GB machine, such as a free hosted runner, for a coding agent. Read on 2026-11-30 in three studies of local models; a figure that came through a page summariser, not from the primary source, is marked Unverified and is read again before it enters a threshold. Serving it is `using-llama-cpp`.

## Use this when

- Choosing a model, a quantisation or a context size for a CPU run.
- A model card or a post claims an attention type, a benchmark score or a speed.
- Sizing a job on a free hosted runner.

## Rules

1. **Classify a model's attention from its `config.json`, never from a summary** (re-read for Qwen3-30B-A3B on 2026-12-09: `qwen3_moe`, no `layer_types`, 4 key-value heads, head dimension 128, 48 layers, which gives the 6.4 GB of rule 2). `layer_types` containing `linear_attention`, or a recurrent `model_type`, means hybrid; `qwen3_moe` (Qwen3-30B-A3B, Qwen3-Coder-30B-A3B) is plain GQA with full attention. Read in the `config.json` files on Hugging Face, 2026-11-30. A summary had called Qwen3-30B-A3B Gated DeltaNet.
2. **The KV cache of the full-attention layers costs `2 x n_kv_heads x head_dim x 2 bytes x layers x context` at f16, and on a 16 GB machine it decides the usable context.** At 64K: Qwen3-30B-A3B 6.4 GB, gpt-oss-20b 1.6 GB, North-Mini-Code 1.74 GB. The layers with a sliding window add their own cache (about 0.3 GB at a 4096 window in North-Mini-Code). Computed from `config.json`, 2026-11-30.
3. **A model counts as natively low-precision only when the native file is the one that fits.** gpt-oss-20b MXFP4 (12.1 GB) fits in 16 GB; Inkling-2-Mini's native NVFP4 (17.6 GB) does not and must be re-quantised to about 3 bits. Read in the file listings on Hugging Face, 2026-11-30.
4. **On a 16 GB runner, weights plus KV plus runtime and buffers must stay under about 15 GB.** Unverified: the roughly 2 GB of runtime is assumed; measure it as peak RSS.
5. **On mainline llama.cpp, IQ-family quants prefill much more slowly on CPU than K-quants or MXFP4.** On a 7950X, IQ3_S prefilled at 30 tok/s on mainline against 156 on ik_llama.cpp. Unverified: read in ik_llama.cpp discussion #164 through the second study, which read its pages through a summariser; not re-read at the source.
6. Unverified: **on CPU, generation speed is roughly effective memory bandwidth divided by the bytes of active weights per token, and a desktop reaches about 55% of its nominal bandwidth.** Computed from 10.6 tok/s for Qwen3-30B-A3B Q4_K_M on dual-channel DDR4-2400, a figure from a page that a summariser returned, so the formula and the 55% rest on it. No memory-bandwidth figure is published for a 4-vCPU runner.
7. **Vendor SWE-bench Verified figures are not comparable across harnesses.** gpt-oss-20b scores 60.7 by OpenAI's own harness at high reasoning, read in arXiv 2508.10925 on 2026-11-30; 34.0 is in the GLM-4.7-Flash card, harness not named, and another third-party figure came through a search summary (Unverified); a claimed 74.5 has no source.
8. **The free x64 runner draws its CPU at random (EPYC 7763 on 42% of jobs, Xeon 8573C on 33%); the arm64 runner is always a Neoverse-N2, so its measurements are reproducible.** Read at runs-on.com/benchmarks/github-actions-cpu-performance, measured 5 to 29 November 2026, through a summariser: Unverified until read there.
9. **A free hosted runner for a public repository has 4 vCPU, 16 GB RAM, 14 GB SSD and no GPU, on x64 and on arm64, and a job lasts at most 6 hours.** The runner table (4 vCPU, 16 GB, 14 GB, x64 and arm64, free and unlimited for public repositories) was read in the page on hosted runners on 2026-12-09; that page does not state the 6 hours, so that figure is Unverified until the page on limits is read. The actual free disk may be larger after removing preinstalled toolchains: assumed, measure it.
10. **Estimates for a 4-vCPU runner are extrapolations.** For a model of about 3.6B active parameters at 8K depth the study estimated prompt processing at 15 to 30 tok/s and generation at 6 to 12 tok/s, from desktop and server tables. Unverified: nobody has published a gpt-oss-20b or Qwen3-30B-A3B run on 4 threads (two searches, 2026-11-30); measure on the runner.
11. **Shorter prompts raise both prompt processing and generation on CPU.** Trim the system prompt, the tool schemas and the output of checks. A harness's own scaffolding varies by several times (about 7K tokens against about 33K in one post). Unverified: from a post through a summariser.

## Questions to answer before proposing

- Is the attention type read from `config.json`, and is the KV cache computed for the context in use?
- Does the native or the quantised file fit with the runtime, with margin?
- Is a benchmark figure from the model's own vendor, and from which harness?
- Was the speed measured on the machine that will run it?

## Where the result goes

The chosen model and its pin to the repository's own register of what its engine runs, with the dated measurement. Related skills: `using-llama-cpp`.

## Sources

- https://huggingface.co/Qwen/Qwen3-30B-A3B/raw/main/config.json: the attention type and the sizes the KV cache of rule 2 is computed from. Read 2026-12-09, Qwen3-30B-A3B version none (a model card has no version).
- https://docs.github.com/en/actions/reference/runners/github-hosted-runners: the specifications of the standard hosted runners for public repositories and their price. Read 2026-12-09, GitHub-hosted runners version none (hosted service).
- https://raw.githubusercontent.com/ggml-org/llama.cpp/master/tools/server/README.md: the server flags the speed and cache rules refer to; the other studies named in the rules (ik_llama.cpp discussion, benchmark site, arXiv paper) were not re-read and stay marked Unverified. Read 2026-12-09, llama.cpp version none pinned.
