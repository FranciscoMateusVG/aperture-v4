# TTP task 1 — common HTTP smoke markers

Approved scope: aperture-kvy0a / GLaDOS #1473. Identical for TS, Rust and Phoenix;
hand this to each implementer before T0. Infrastructure asserts server HTML and
actual download bytes, **not** browser/CSS/LiveView behavior. `visually_verified:false`;
visual and interactive acceptance remain separate. No app change is made by this task.

`data-ttp`
markers belong on the actual rendered components, not hidden test-only copies.
HTML must be balanced; whitespace in text assertions is normalized.

| `data-ttp` | Shape / content |
|---|---|
| batch | Exactly one container, `data-batch-id` = UUID, `data-status` = contract status |
| batch-reference | Inside batch, exact reference text |
| item | Inside batch, `data-order-id`; fixture order; exactly one per item |
| item-reference | Inside item, exact reference text |
| general-instructions | Inside owning item, exact residual text when present; otherwise absent |
| previously-cancelled | Inside item when `previouslyCancelledIn` exists; text includes that reference |
| file | Inside owning item, `data-file-id`; jobs first, then residual files, each exactly once |
| file-name | Inside file, exact filename text |
| file-size | Inside file, nonempty human-readable size, `data-bytes` = exact decimal bytes |
| copies | Inside job file, decimal copies text; absent for residual files (do not invent copies) |
| instructions | Inside job file, exact instructions (empty marker if absent); absent for residual files |
| download | One `<a>` per file, text `Baixar arquivo`, real session-authenticated same-origin href |
| action | One `<button>` (default submit) or `<input>`, type `button` or `submit` only, `data-action` per state below, real visible action label |
| status-message | Waiting text in pending/printed states, no action marker |
| empty | When no current batch: `Nenhum pedido aguardando`; no batch/item/file/action markers |

Actions: open → `collect` / `Retirei os arquivos`; files_collected or quote_rejected
→ `upload-quote` / `Enviar orçamento`; quote_approved → `mark-printed` /
`Marcar como impresso`. quote_pending → `Aguardando aprovação do Financeiro`;
printed → `Aguardando recebimento`. Inapplicable actions must not be rendered.
A collect button may be disabled until confirmation; interaction is tested separately.
No selector dictates classes, framework, layout or BFF URL paths.

Hidden inputs, non-button inputs, forms used as action markers, and hidden/aria-hidden/inline display:none or visibility:hidden/template/script/style
ancestors fail. External stylesheets and browser layout are not evaluated. Downloads
use the login cookie with no redirects/proxy, exact same origin (no userinfo or
fragment), expected MIME, a byte cap, exact length and SHA256. Neither cookies,
passwords, URLs with queries nor response bodies go into artifacts.


Selector/checkpoint/provenance runbook: Frame `infra/ttp/FEATURE-SMOKE.md`.
Default keeps the existing v1 smoke; only an explicitly selected task1-v2 trial
substitutes home + per-file checks for the old /orders section. No state-changing
feature action runs in this smoke.

GO requires coordinated `TTP_SMOKE_CONFIG` and `TTP_FAKE_SHA` =
`74e677c764a0dc11d3ec6ce61e62f10df417a2c2`, with admission stopped until both
are read back. Archive the exact selector and canonical JSON SHA256 before the
trial; compare every final artifact against that independent hash at acceptance.
