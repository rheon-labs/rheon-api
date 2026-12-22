# Rheon API docs

Rheon connects partners to payment providers through one API.

It is a non-custodial API between bank accounts and your users' own wallets.

- Website: https://www.rheon.io
- Docs: https://docs.rheon.io
- Get a sandbox key: https://dashboard.rheon.io/sandbox

## What is in this repo

The `docs/` folder is a copy of Rheon's public partner docs, made for AI tools and coding agents:

- `docs/ai/llms.txt`: the index of the docs for AI assistants. Start here.
- `docs/ai/llms-full.txt`: every page in one file.
- `docs/ai/**/*.md`: each docs page as Markdown.
- `docs/openapi.json`: the API description (OpenAPI).

Each file is saved unchanged from `https://docs.rheon.io/integration/<path>` to `docs/<path>`.

## Do not edit `docs/` by hand

`docs/` is generated from docs.rheon.io. A daily GitHub Actions job runs `scripts/sync-docs.sh` and commits any change. Hand edits are overwritten on the next run. To fix the docs, change them at the source.
