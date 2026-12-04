---
id: "2026-12-03-the-ai-assistant-is-reachable-from-outside"
title: "The AI assistant is reachable from a chat channel and may be manipulated"
type: risk
state: open
owner: founder
created: "2026-12-03"
links:
  - "strategy/operating-model.md"
  - "work/2026-12-03-operating-model-22-openclaw-s-minimal-identity.md"
---

# The AI assistant is reachable from a chat channel and may be manipulated

## Risk

The AI assistant (OpenClaw) takes the founder's messages from a chat channel and acts on the organization. Input that it reads can be hostile, the channels have their own risks (an unofficial channel risks the ban of the account and keeps session credentials on disk), the project publishes frequent releases and security advisories, and skills from outside were reported as malicious ([operating model](../strategy/operating-model.md), section on the assistant).

## Impact and likelihood

Impact high, likelihood medium: it is exposed, and prompt injection is possible. Approved by the founder, 2026-12-03 evening («si»).

## Treatment plan

The boundary is its identity, not its machine: it holds only its own minimal App, never organization credentials with administrator power; one-way doors are approved by the founder inside GitHub with the second factor; only the organization's own tool and a first channel without the unofficial route are used; the version is pinned and updated deliberately after reading the advisories. The minimal identity is [`operating-model-22`](../../work/2026-12-03-operating-model-22-openclaw-s-minimal-identity.md).

## Review

Whether the treatment worked is reviewed in the cycle of the register ([`README.md`](README.md)): to confirm by the founder.
