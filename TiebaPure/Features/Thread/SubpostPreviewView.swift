import SwiftUI

struct SubpostPreviewView: View {
    let subposts: [Subpost]
    let totalCount: Int
    let threadAuthorID: Int64?
    let onOpenAll: (() -> Void)?
    let onOpenUser: ((UserSummary) -> Void)?
    let onReply: ((Subpost) -> Void)?

    init(
        subposts: [Subpost],
        totalCount: Int,
        threadAuthorID: Int64?,
        onOpenAll: (() -> Void)? = nil,
        onOpenUser: ((UserSummary) -> Void)? = nil,
        onReply: ((Subpost) -> Void)? = nil
    ) {
        self.subposts = Array(subposts.prefix(3))
        self.totalCount = totalCount
        self.threadAuthorID = threadAuthorID
        self.onOpenAll = onOpenAll
        self.onOpenUser = onOpenUser
        self.onReply = onReply
    }

    var body: some View {
        if subposts.isEmpty == false {
            VStack(alignment: .leading, spacing: SubpostPreviewLayout.openAllTopSpacing) {
                VStack(alignment: .leading, spacing: SubpostPreviewLayout.rowSpacing) {
                    ForEach(subposts) { subpost in
                        HStack(alignment: .firstTextBaseline, spacing: TiebaPureTheme.Spacing.xs) {
                            SubpostInlineRow(
                                subpost: subpost,
                                threadAuthorID: threadAuthorID,
                                lineLimit: ThreadContentDisplayPolicy.detailLineLimit,
                                onOpenUser: onOpenUser
                            )

                            if let onReply {
                                Button {
                                    onReply(subpost)
                                } label: {
                                    Label("回复", systemImage: "bubble.left")
                                        .labelStyle(.titleAndIcon)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                        .fixedSize(horizontal: true, vertical: false)
                                        .frame(
                                            minWidth: SubpostPreviewLayout.rowReplyMinWidth,
                                            minHeight: SubpostPreviewLayout.rowReplyVisualMinHeight,
                                            alignment: .trailing
                                        )
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .contentShape(
                                    .interaction,
                                    Rectangle().inset(by: -SubpostPreviewLayout.rowReplyHitExpansion)
                                )
                                .accessibilityLabel("回复用户\(subpost.author.displayNameResolved)")
                                .accessibilityHint("打开回复编辑器")
                                .accessibilityIdentifier("thread-subpost-preview-reply-\(subpost.id)")
                            }
                        }
                    }
                }

                if totalCount > subposts.count, let onOpenAll {
                    Button {
                        onOpenAll()
                    } label: {
                        HStack(spacing: 2) {
                            Text("查看全部\(totalCount)条回复")
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                        }
                        .font(.footnote)
                        .foregroundStyle(TiebaPureTheme.ColorToken.primaryAccent)
                        .frame(
                            maxWidth: .infinity,
                            minHeight: SubpostPreviewLayout.openAllVisualMinHeight,
                            alignment: .leading
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .contentShape(
                        .interaction,
                        Rectangle().inset(by: -SubpostPreviewLayout.openAllHitExpansion)
                    )
                    .accessibilityLabel("查看全部\(totalCount)条回复")
                }
            }
            .padding(.horizontal, TiebaPureTheme.Spacing.sm)
            .padding(.top, ThreadReplyLayout.previewTopPadding)
            .padding(.bottom, ThreadReplyLayout.previewBottomPadding)
            .background(
                RoundedRectangle(cornerRadius: TiebaPureTheme.Radius.media, style: .continuous)
                    .fill(TiebaPureTheme.ColorToken.readerTertiarySurface)
            )
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("thread-subpost-preview")
        }
    }
}

enum SubpostPreviewLayout {
    static let rowSpacing: CGFloat = TiebaPureTheme.Spacing.xs
    static let openAllTopSpacing: CGFloat = TiebaPureTheme.Spacing.xxs
    static let openAllVisualMinHeight: CGFloat = 30
    static let openAllHitHeight: CGFloat = 36
    static let openAllHitExpansion = (openAllHitHeight - openAllVisualMinHeight) / 2
    static let rowReplyMinWidth: CGFloat = 46
    static let rowReplyVisualMinHeight: CGFloat = 22
    static let rowReplyHitHeight: CGFloat = 34
    static let rowReplyHitExpansion = (rowReplyHitHeight - rowReplyVisualMinHeight) / 2
}

struct SubpostInlineRow: View {
    @Environment(\.readingPreferences) private var readingPreferences

    let subpost: Subpost
    let threadAuthorID: Int64?
    var lineLimit: Int = ThreadContentDisplayPolicy.detailLineLimit
    var onOpenUser: ((UserSummary) -> Void)?

    var body: some View {
        InlineContentText(
            blocks: subpost.blocks,
            style: .subpost,
            lineLimit: lineLimit,
            readerFontSize: readingPreferences.fontSize,
            readerFontFamily: readingPreferences.fontFamily,
            readerLineSpacing: readingPreferences.lineSpacing,
            prefixParts: SubpostInlinePrefix.parts(
                author: subpost.author,
                isThreadAuthor: isThreadAuthor
            ),
            allowsTextSelection: ThreadContentInteractionPolicy.allowsTextSelection(
                for: lineLimit
            ),
            accessibilityIdentifier: "thread-subpost-preview-text",
            onOpenUser: onOpenUser
        )
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var isThreadAuthor: Bool {
        guard let threadAuthorID else { return false }
        return threadAuthorID != 0 && subpost.author.id == threadAuthorID
    }
}

enum SubpostInlinePrefix {
    static func parts(author: UserSummary, isThreadAuthor: Bool) -> [InlineContentText.PrefixPart] {
        guard isThreadAuthor else {
            return [.user(author), .text(": ")]
        }
        return [
            .user(author),
            .text(" "),
            .threadAuthorBadge,
            .text(": ")
        ]
    }
}
