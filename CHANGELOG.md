# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-12-15

Builds with the iOS 26 / macOS 26 SDKs and later. No behaviour changes. This
is a minor release rather than a patch because it adds one public API, the
`MarkdownDocument` alias.

### Fixed

- **Build failure with the iOS 26 / macOS 26 SDKs.** SwiftUI in those SDKs
  declares its own `Document` type, so `RillUI` failed to compile with
  `'Document' is ambiguous for type lookup in this context` (in
  `DocumentView.swift` and `MarkdownView.swift`). RillUI now refers to the AST
  root through the new `MarkdownDocument` alias.

### Added

- `MarkdownDocument`, a `RillCore` type alias for `Document`, matching the
  existing `MarkdownList`/`MarkdownTable`/`MarkdownAlert`/`InlineImage`/
  `InlineLink` aliases. Use it in files that import both SwiftUI and RillCore.
  (`RillCore.Document` does not work as a qualifier there, because `RillCore`
  names the namespace enum, not the module.) `DocumentView.init(_:)` and
  `MarkdownView.parse(_:)` are spelled with the alias; it is the same type, so
  existing callers are unaffected.
- `SDKNameClashTests`: a compile-time guard that names every public Rill type
  in a file importing SwiftUI, so a future SDK clash fails the test build.
- CI runs `swift build`/`swift test` on the newest stable Xcode as well as the
  runner default, and the full test suite on the newest iOS simulator.

### Changed

- `RillCore.version`, `RillUI.version`, `RillMath.version` and
  `RillAnalytics.version` report `1.1.0`.

## [1.0.0] - 2026-09-10

Initial public release: a dependency-free incremental streaming Markdown
library for SwiftUI (iOS 18+ / macOS 15+), Swift 6 strict concurrency. The
public API is stable under SemVer from this release.

### Added

- **`RillCore`** — Foundation-only AST and the incremental "stable-prefix"
  streaming engine.
  - `Document`, `Block`, `Inline`, and supporting value types (`Heading`,
    `Paragraph`, `List`, `ListItem`, `CodeBlock`, `Table`, `Link`, `Image`,
    `Citation`), all `Sendable` and `Hashable`, identified by a stable
    content-derived `NodeID`.
  - `IncrementalParser` with `commitIndex` advance and `NodeID` memoization:
    re-lexes only the dirty tail per delta (O(tail), not O(document)).
  - `MarkdownStreamConsumer` with snapshot and append-delta entry points;
    `ParseConfig`.
  - Block lexer and inline parser covering a CommonMark + GFM subset:
    headings, paragraphs, nested/tight/loose lists, task lists,
    blockquotes, fenced and indented code, pipe tables with alignment,
    thematic breaks, math blocks, emphasis, strikethrough, code spans, links,
    autolinks, images, citations, inline math, **GFM footnotes**, and
    **GitHub alerts** (`> [!NOTE]`/`TIP`/`IMPORTANT`/`WARNING`/`CAUTION`).
  - Streaming-equivalence guarantee: chunked parsing produces a `Document`
    byte-identical to a one-shot parse, for any chunking.
  - **Hardening:** bounded recursion in the block lexer (nested blockquotes,
    lists, footnote bodies), the inline parser (nested-link recursion cap plus a
    defensive bounds clamp), and the math parser, so adversarial nesting (deep
    blockquotes, `[[[…]]]`, chained footnotes) degrades to literal text instead
    of overflowing the stack.
- **`RillMath`** — Foundation-only native LaTeX rendering.
  - `MathLexer` tokenizer, `MathParser`, and `MathCommandTable` (337 mapped
    commands) producing a `MathNode` tree, with `.unknown` degradation for
    unmapped names.
  - TeX-style box layout (`MathBox`, `MathLayout`, `MathStyle`, `MathMetrics`):
    fractions, scripts, radicals, big operators with limit placement, matrices,
    and accents.
- **`RillAnalytics`** — Foundation-only telemetry.
  - `MarkdownAnalytics` `Sendable` protocol; `ParseMetrics`, `RenderMetrics`,
    and the `MarkdownInteraction` enum.
  - Sinks: `NoopAnalytics` (default), `OSLogAnalytics` (`os.signpost`
    intervals for Instruments), and `MultiplexAnalytics`.
- **`RillUI`** — the SwiftUI renderer.
  - `MarkdownView` (static), `DocumentView` (pre-parsed), and
    `StreamingMarkdownView` driven by an `@Observable` `MarkdownSource`.
  - Stable-identity rendering: committed blocks are `Equatable`-gated by
    `NodeID`, so only the live tail re-renders; render accounting via
    `RenderMetrics`.
  - SwiftUI-native word-fade append animation for the streaming tail,
    configurable via `RenderConfig`.
  - Themed GitHub-alert callouts and a footnotes section renderer.
  - `RillTheme` (fonts, colors, metrics, code-block style) with a fully
    populated `default`; `RenderConfig` (animation, citation resolver, link
    handler, `ImageLoading`).
  - Per-block and per-inline renderers, citation pills, native math rendering
    (`MathView` plus the `MathBoxRenderer` box-flattening pass), and table/code
    copy interactions.
  - `CodeHighlighter` protocol and `RillSyntax` default highlighter with
    grammars for Swift, JavaScript/TypeScript, Python, JSON, Bash, HTML, and
    Rust, plus a generic fallback; results memoized.
- Four layered SPM library products with a layering guard test ensuring the
  pure-logic modules never import SwiftUI or UIKit.
- Three runnable sample apps: `Examples/RillChat`, a native iOS AI-chat client
  that streams answers token-by-token through a `MarkdownSource` (the source of
  the README demos); `Examples/RillDemo`, a macOS app with a chunked-streaming
  simulator, theme switcher, and a live analytics HUD; and `Examples/RillDemoiOS`,
  a thin iOS Simulator wrapper (xcodegen-generated) around the shared demo kit.
- Property-based streaming-equivalence fuzz: a fixed corpus plus hundreds of
  randomly-assembled documents, each fed three ways (byte-by-byte, random
  chunks, and growing snapshots) with UTF-8-boundary cuts, all asserted
  byte-identical to a one-shot parse.
- Triple-slash documentation comments on every public symbol.
- MIT license, README, contributing guide, and CI running `swift build` and
  `swift test` on macOS.
- `Benchmarks/` package — a reproducible streaming-parse benchmark of Rill's
  incremental parser against five full-reparse strategies: Rill's own parser,
  [swift-markdown](https://github.com/swiftlang/swift-markdown),
  [microsoft/SwiftStreamingMarkdown](https://github.com/microsoft/SwiftStreamingMarkdown),
  [MarkdownUI](https://github.com/gonzalezreal/swift-markdown-ui), and Apple's
  `AttributedString(markdown:)` — with results and method in
  [`Benchmarks/RESULTS.md`](Benchmarks/RESULTS.md).
- `docs/COMPARISON.md` — a `file:line`-cited feature and dependency comparison
  with `microsoft/SwiftStreamingMarkdown`, and `docs/ARCHITECTURE.md` — how the
  streaming engine works internally.

[1.1.0]: https://github.com/joydle/rill/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/joydle/rill/releases/tag/v1.0.0
