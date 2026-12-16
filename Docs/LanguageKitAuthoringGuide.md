# Building and evaluating a language kit

This is a reusable roadmap for implementing a maintainable programming-language
kit in this ecosystem. Pascal is the worked typed-language trial; it is not a
requirement that another language copy Pascal's files, parser choice or semantics.
Start with a compact, named language profile and make an explicit decision about
maintenance before growing toward a complete language or compiler.

## Ownership and the first usable result

| Owner | Responsibility |
| --- | --- |
| Grammar / GrammarTokenizer | Read authored grammar and lexical definitions; lower notation and validate the definition |
| Lexer | Execute the lexical specification; restart/converge and preserve token identity |
| Parser and the selected engine | Recognize syntax, own native incremental state and forests, perform bounded recovery and supply source mapping |
| Language-Tooling | Revisioned document queries, semantic-index mechanisms, source/LSP values and shared encoding/transport utilities |
| Language kit | Grammar, language profile, binding/type policy, recovery preferences, projections into shared contracts and conformance examples |
| Consumer: editor, REPL, workbench or language server | Document lifetime, interaction, presentation and transport configuration |
| Compiler, when adopted | Reusable compiler mechanisms; the language supplies lowering and semantic policy |

Parser packages must never depend on ModEdit. A language feature should be
usable through the provider/session contract without importing an editor UI.
A consumer adapter selects presentation; it does not maintain another lexer,
field resolver, terminal-spelling table or diagnostic model.

The first result should let an author open a small program, edit it, see useful
problems, apply a source repair, navigate one binding and save/reopen. Publish
unsupported operations honestly. Formatting, execution and full standard
conformance are separate capabilities, not prerequisites for this evaluation.

## Starting a new typed-language kit

Use this construction sequence for the first compact profile:

1. Write a few accepted programs, rejected programs and unfinished editing
   examples. Name the supported dialect/profile and choose one navigation task.
2. Author syntax and lexical rules together in the grammar resource. Compile
   them through `GrammarParser`/`StandardNotation` and execute the resulting
   lexical specification through Lexer. Keywords and comments have one owner.
3. Connect that artifact to the chosen parser engine. Use its native result and
   incremental session, with Parser's shared diagnostics/recovery/source mapping.
4. Project declarations, scopes and the chosen type/member relation from
   grammar-owned syntax into `ToolingSemanticIndex`. For a new kit, make those
   structural boundaries explicit from the beginning. Pascal
   uses named grammar roles and native completed fragments for unfinished code.
5. Implement the provider/session boundary with real document URIs. Expose only
   supported services, keeping editor tokens, semantic tokens and diagnostics on
   common projections. Reuse shared values directly where a typed compatibility
   facade is unnecessary.
6. Add a small consumer adapter and one editing test. Run conformance and
   incremental/fresh comparisons, then make the public dependency graph resolve
   without path overrides. Begin the maintenance gates below before expanding.

An illustrative layout groups responsibilities; it does not require one file per
role or copying Pascal's DTOs into a new kit:

```text
Package.swift                         published foundation/engine dependencies
Sources/<Language>/Resources/         authored grammar and lexical rules
Sources/<Language>/                    artifact/provider wiring and language policy
Sources/<Language>Conformance/         accepted/rejected/editing examples, if shared
Tests/                                syntax, semantics, recovery and edit campaigns
Docs/Authoring.md                      file map, capability profile and code ledger
```

A semantic projection depends on language rules. A language without record fields
can use modules, pattern variables or another useful binding task for its first
trial. A full type checker and compiler are not needed for that first result.

## The bounded roadmap

Each step ends with a review of implementation complexity and correctness. The
steps are gates, not completed phases or a promise that every language needs all
of the optional capabilities below.

| Step | Deliverable | Evidence required to proceed |
| --- | --- | --- |
| 1. Review the authoring surface | A reading order, change-to-file map, ownership audit and code budget; remove demonstrated duplication using existing shared facilities | An author can locate syntax, binding and provider changes; compatibility boilerplate and remaining risks are visible |
| 2. Derive declarations and scopes from syntax | Project grammar-owned structure and mapped recovered syntax into the shared semantic index | Shadowing, duplicates, incomplete-document behavior and source positions remain correct; a second syntax parser is not growing in token walks |
| 3. Complete one typed access workflow | A small, useful chain such as record/array/pointer access, object members or module-qualified values | Resolved and unresolved cases are explicit; edited analysis agrees with fresh analysis; report code added and removed |
| 4. Complete the corresponding authoring assistance | Receiver-aware member completion, or the analogous scope-aware assistance for languages without members | Existing consumer completion UI can consume it; unrelated symbols do not leak into suggestions |
| 5. Add a narrow semantic diagnostic trial | Examples such as unknown explicit fields, duplicate members or unresolved qualified names | Diagnostics have accurate source ranges, remain restrained during recovery, and do not require a full type checker |
| 6. Independent author trial and decision | Another person makes one grammar extension and one semantic extension using the documentation | Record effort, files touched, infrastructure knowledge and explanation quality; decide to continue, consolidate or stop expansion |

For Pascal, record navigation and recovery mapping have already supplied evidence
for parts of this roadmap. Its Step 2 candidate replaces ordinary declaration
recognition with grammar-role projection, including native syntax islands for
incomplete input. That does not make every gate complete. See the Pascal kit's
`Docs/Authoring.md` for its actual file map and the ModEdit
`Docs/PascalArchitectureTrial.md` for the measured experiments.

## An author-facing change map

The names below describe roles, not mandatory filenames or new framework types.
Use a language prefix in a kit when it helps make ownership clear.

| Intended change | Expected edit surface | Stop and review if… |
| --- | --- | --- |
| Add a keyword, comment form or literal | Authored lexical definition and accepted/rejected examples | An editor regex table, separate tokenizer or second reserved-word list must change too |
| Change a production or allow another syntactic form | Authored grammar and conformance cases | A handwritten recognizer must be kept in sync with the grammar |
| Add a declaration or binding rule | Semantic projection over grammar-owned syntax, plus scope/navigation tests | A second source parser or consumer-owned symbol index is needed |
| Add a typed member/selector | Language type/member policy and shared semantic-index projection | Grammar punctuation is reconstructed by searching source text |
| Prefer a repair | Language recovery policy and examples; literal spelling comes from the artifact | The host has to guess editable text from terminal category names |
| Add editor support for an existing kit | A small provider/presentation adapter and file-type metadata | Parsing or binding policy is copied into the editor |
| Add another consumer or LSP capability | Existing provider queries and shared transport/lifecycle facilities | The same query is implemented again with different source coordinates |

Document stable semantic grammar-rule names. Syntax punctuation can change while
semantic roles remain stable; renaming a role used by a projection requires an
explicit projection update. A grammar alone does not define name binding or a
type system.

## Adapting the basic instructions to other languages

Choose the smallest capability slice that tests the language's difficult part.
The following are optional branches, not a list to implement in every kit.

| Language capability | Additional semantic policy to evaluate | A useful bounded trial |
| --- | --- | --- |
| Records / structs / nominal types | Field ownership, aliases, value types and selector chains | Same-named fields on distinct receiver types navigate independently |
| Arrays / pointers / references | Element and referent types; access versus dereference rules | An indexed/dereferenced receiver reaches the correct member without guessing |
| Classes / interfaces / traits | Inheritance, visibility, dispatch and ambiguity | One inherited member and one deliberately ambiguous member |
| Generics / templates | Parameter environments, substitution and identity | One generic container preserves the origin of its member declaration |
| Algebraic data types / patterns | Constructors, pattern-bound names and branch scopes | A pattern variable is visible only in its branch |
| Functions as values / closures | Parameter and capture scopes, callable types | A captured name and a shadowed parameter resolve correctly |
| Modules / imports | URI-aware symbols, export visibility and dependency invalidation | One cross-file definition updates after an unsaved exported declaration edit |
| Dynamic or gradual typing | Explicit uncertainty and bounded inference | Unknown receiver types yield an honest unresolved result |
| Layout-sensitive syntax | Lexical/layout state and statement boundaries | An indentation edit matches a fresh parse and relocates diagnostics correctly |
| Preprocessing / macros | Expansion provenance, source origins and configuration identity | Navigation reports a real authored origin or explicitly declines an ambiguous one |

Choose LL, LR or a generalized engine from grammar needs and measured behavior.
Typed languages do not inherently require Pascal's Earley adoption. Keep engine
state reuse in that engine and report its limitations separately from semantic
identity reuse.

## Recovery is part of the authoring contract

A recovered forest indexes a repaired token stream. It must be accompanied by
shared parser evidence that maps those indices to the original source. In the
current generalized path, `Parser.ParseRecoverySourceMap` provides:

- original indices for surviving tokens;
- nil original identities and zero-width anchors for inserted tokens;
- source ranges for edit diagnostics; and
- source and surviving-original-index envelopes for forest extents.

An envelope may contain deleted text; it is not evidence that the span is
unchanged. Synthetic punctuation may support syntax, but it must not invent a
declaration name or stable reference identity. Recovered semantics describe the
chosen repair, not certainty about the author's intent. Ambiguous, unsupported
or unrecognized input should yield an explicit unavailable result rather than
an old target from a previous revision.

Keep recovery work bounded. An unavailable query after budget exhaustion is
preferable to silently enlarging the search on every keystroke. Measure that
availability limit and document it.

## Tests that make the architecture reviewable

Use examples that distinguish genuine semantic ownership:

1. Accepted and rejected syntax through the authored grammar and shared lexer.
2. A grammar-only dialect change that retains an existing semantic feature.
3. Two same-named declarations, with shadowing or distinct receiver types.
4. Definition, references, hover, completion and semantic-token agreement.
5. Missing and extra tokens before/inside a useful construct, including Unicode
   and CRLF source positions, repair application and stale-target removal.
6. Incremental edits compared with fresh analysis by observable source targets
   and diagnostics, allowing independently allocated token identities.
7. One real consumer interaction, such as Go to Definition with a visible problem.

Add tests for new behavior and fragile boundaries. Avoid restating every helper
implementation as a test. Existing conformance suites are the regression guard
for local consolidation; broader product measurements are warranted when new
behavior or unresolved risk requires them.

## The maintenance ledger and independent trial

For every increment, record:

| Item | What to report |
| --- | --- |
| Language runtime | Physical lines added and removed, including new files and comments; total before/after |
| Shared runtime | Code added to foundations/engines/tooling, counted separately and in the ecosystem total |
| Consumers | Production changes needed by each editor/REPL/workbench/transport |
| Validation and documentation | Test, fixture, guide and metadata changes, separately from runtime counts |
| Author effort | Files read/edited, time spent, infrastructure concepts required and where help was needed |
| Release effort | Required compatible package versions, temporary overrides used for validation and the final standalone build result |
| Limits | Unsupported syntax/semantics, recovery availability and full/fallback computation still performed |

Line counts are a review aid. Relocation into a shared package does not itself
reduce system complexity. Extract a mechanism when actual consumers demonstrate
reuse and the resulting interface is simpler to understand. Preserve public
compatibility deliberately; distinguish an adapter from language policy.

The independent author should perform a syntax-only change and a semantic
change without writing scanner, parser, source-map or editor infrastructure.
Have them explain the changed code and its remaining limitations. Review the
result together and make a decision:

- **Continue:** ownership is clear, examples and recovery work, and the next
  extension has a small understandable edit surface.
- **Consolidate:** the feature works but repeated adapters, token-pattern parsing
  or unclear contracts make it costly to explain and change.
- **Stop expansion:** the required infrastructure or maintenance burden exceeds
  the usefulness demonstrated by the compact profile.

Full standard conformance, broad type checking, compilation and execution follow
this decision. They should not be needed to determine whether the language-kit
foundation is practical to maintain.

## Closing a bounded trial

Pascal's [current verdict](../../Pascal-LanguageKit/Docs/ArchitectureVerdict.md)
and [author guide](../../Pascal-LanguageKit/Docs/Authoring.md) are worked evidence,
with historical increments kept separately. A finite campaign should mutate
real accepted programs, compare edited/fresh diagnostics, tokens, binding targets
and query results, restore the originals, and record recovery work separately
from timings. Preserve reviewed malformed examples as permanent regressions.

An architectural pass can coexist with a product limitation. Pascal's remaining
large malformed-input latency is one example: a candidate-count budget does not
establish a response-time bound. State the supported profile, publication status,
independent versus collaborative authoring evidence, and the next measured risk.
Do not make full language conformance or a compiler a moving requirement for
closing an otherwise bounded architecture trial.
