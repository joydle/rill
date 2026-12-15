import SwiftUI
import XCTest
import RillCore
import RillMath
import RillAnalytics
import RillUI

/// Compile-time guard against Rill type names colliding with SwiftUI.
///
/// Every public Rill type is named below in a file that also imports SwiftUI,
/// the way an app using Rill would. If a new SDK adds a SwiftUI type with the
/// same name (as the iOS 26 / macOS 26 SDKs did with `SwiftUI.Document`), this
/// file stops compiling with "'X' is ambiguous for type lookup", so CI on the
/// newest Xcode catches the clash before a release does.
///
/// The six names that already collide are listed by their RillCore aliases:
/// `Document` → `MarkdownDocument`, `Image` → `InlineImage`, `Link` →
/// `InlineLink`, `List` → `MarkdownList`, `Table` → `MarkdownTable`, `Alert` →
/// `MarkdownAlert`. When you add a public type, add it here too.
final class SDKNameClashTests: XCTestCase {
    func testPublicTypeNamesResolveAlongsideSwiftUI() {
        let types: [Any.Type] = [
            // RillCore
            MarkdownDocument.self, InlineImage.self, InlineLink.self,
            MarkdownList.self, MarkdownTable.self, MarkdownAlert.self,
            AlertKind.self, Block.self, BlockQuote.self, BlockLexer.self,
            Citation.self, CitationTarget.self, CodeBlock.self,
            ColumnAlignment.self, CommitBoundary.self, FootnoteDefinition.self,
            HTMLBlock.self, Heading.self, IncrementalParser.self, Inline.self,
            InlineParser.self, ListItem.self, MarkdownStreamConsumer.self,
            MathBlock.self, NodeID.self, Paragraph.self, ParseConfig.self,
            // RillMath
            Glue.self, Glyph.self, HBox.self, VBox.self, MathBox.self,
            MathCommand.self, MathCommandCategory.self, MathCommandTable.self,
            MathLayout.self, MathLexer.self, MathMetrics.self, MathParser.self,
            MathStyle.self, MathToken.self, Placement.self, Rule.self,
            // RillAnalytics
            (any MarkdownAnalytics).self, MarkdownInteraction.self,
            MultiplexAnalytics.self, NoopAnalytics.self, OSLogAnalytics.self,
            ParseMetrics.self, RenderMetrics.self,
            // RillUI
            BlockRenderContext.self, CodeBlockStyle.self, CodeHighlighter.self,
            DocumentView.self, EquatableBlockView.self, FootnoteRegistry.self,
            ImageLoading.self, InlineRenderer.self, InlineSegment.self,
            MarkdownSource.self, MarkdownView.self, MathBoxRenderer.self,
            MathView.self, RenderConfig.self, RillSyntax.self, RillTheme.self,
            StreamingMarkdownView.self, SyntaxToken.self, SyntaxTokenKind.self,
            TailAnimationPlan.self,
        ]
        XCTAssertFalse(types.isEmpty)
    }

    /// A `MarkdownDocument` can be built, parsed and rendered from a file that
    /// imports SwiftUI.
    func testMarkdownDocumentUsableAlongsideSwiftUI() {
        let doc: MarkdownDocument = MarkdownView.parse("# Title\n\nBody")
        XCTAssertEqual(doc.blocks.count, 2)
        XCTAssertEqual(doc, MarkdownDocument(blocks: doc.blocks))
        _ = DocumentView(doc)
    }
}
