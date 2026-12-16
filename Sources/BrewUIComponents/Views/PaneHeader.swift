import BrewAccessibilityID
import SwiftUI

public struct PaneHeader<Summary: View, Actions: View, Metadata: View>: View {
    private let summary: Summary
    private let actions: Actions
    private let metadata: Metadata
    private let wrapsSummary: Bool

    public init(
        @ViewBuilder summary: () -> Summary,
        @ViewBuilder actions: () -> Actions,
        @ViewBuilder metadata: () -> Metadata,
    ) {
        self.summary = summary()
        self.actions = actions()
        self.metadata = metadata()
        wrapsSummary = true
    }

    public var body: some View {
        Group {
            if wrapsSummary {
                VStack(alignment: .leading, spacing: BrewSpacing.xs) {
                    wrappingRow
                    metadata
                }
            } else {
                adaptiveRow
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(.horizontal, BrewLayout.paneContentInset)
        .padding(.bottom, BrewSpacing.lg)
        .brewPaneFirstRowInset(anchor: .brewPaneHeadingCentre, target: .textCentre)
        .accessibilityElement(children: .contain)
        .axid(.paneHeader)
    }

    private var wrappingRow: some View {
        ViewThatFits(in: .horizontal) {
            inlineRow(stacksActions: false)
            inlineRow(stacksActions: true)
            adaptiveRow
        }
    }

    private func inlineRow(stacksActions: Bool) -> some View {
        PaneHeaderInlineLayout(spacing: BrewSpacing.sm, actionHeight: BrewLayout.headerActionHeight, stacksActions: stacksActions) {
            summaryContent
            HStack(spacing: 0) { actions.environment(\.paneHeaderStacksActions, stacksActions) }.fixedSize()
            Text(verbatim: " ")
                .font(.brewTitle2)
                .hidden()
                .accessibilityHidden(true)
        }
    }

    private var adaptiveRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .brewPaneHeadingCentre, spacing: 0) {
                actionSlot
                summaryContent.fixedSize(horizontal: true, vertical: false)
                Spacer(minLength: BrewSpacing.sm)
                actions.fixedSize()
                    .alignmentGuide(.brewPaneHeadingCentre) { $0[VerticalAlignment.center] }
            }
            VStack(alignment: .leading, spacing: BrewSpacing.sm) {
                HStack(alignment: .brewPaneHeadingCentre, spacing: 0) {
                    actionSlot
                    summaryContent.frame(maxWidth: .infinity, alignment: .leading)
                }
                actions.frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }

    private var actionSlot: some View {
        Color.clear
            .frame(width: 0, height: BrewLayout.headerActionHeight)
            .alignmentGuide(.brewPaneHeadingCentre) { $0[VerticalAlignment.center] }
            .accessibilityHidden(true)
    }

    private var summaryContent: some View {
        summary
            .fixedSize(horizontal: false, vertical: true)
            .alignmentGuide(.brewPaneHeadingCentre) { dimensions in
                dimensions[explicit: .brewPaneHeadingCentre] ?? dimensions[VerticalAlignment.center]
            }
            .accessibilityElement(children: .combine)
            .axid(.paneHeaderSummary)
    }
}

public extension PaneHeader where Metadata == EmptyView {
    init(wrapsSummary: Bool = false, @ViewBuilder summary: () -> Summary, @ViewBuilder actions: () -> Actions) {
        self.summary = summary()
        self.actions = actions()
        metadata = EmptyView()
        self.wrapsSummary = wrapsSummary
    }
}

public extension PaneHeader where Actions == EmptyView, Metadata == EmptyView {
    init(@ViewBuilder summary: () -> Summary) {
        self.init(summary: summary, actions: { EmptyView() })
    }
}

public struct PaneHeaderActions<Content: View>: View {
    @Environment(\.paneHeaderStacksActions) private var stacksActions
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        if stacksActions {
            stacked
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: BrewSpacing.sm) { content }
                    .fixedSize(horizontal: true, vertical: false)
                stacked
            }
        }
    }

    private var stacked: some View {
        Group(subviews: content) { actions in
            VStack(alignment: .trailing, spacing: BrewSpacing.xs) {
                ForEach(actions) { action in
                    action.frame(minHeight: BrewLayout.headerActionHeight)
                }
            }
            .buttonSizing(actions.count == 2 ? .flexible : .automatic)
            .fixedSize(horizontal: true, vertical: false)
        }
    }
}

private extension EnvironmentValues {
    @Entry var paneHeaderStacksActions = false
}

private struct PaneHeaderInlineLayout: Layout {
    let spacing: CGFloat
    let actionHeight: CGFloat
    let stacksActions: Bool

    private struct Measurement {
        let size: CGSize
        let titleWidth: CGFloat
        let lineHeight: CGFloat
        let centre: CGFloat
        let actionTop: CGFloat
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        measure(width: proposal.width, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        let measurement = measure(width: bounds.width, subviews: subviews)
        subviews[0].place(
            at: CGPoint(x: bounds.minX, y: bounds.minY + measurement.centre - measurement.lineHeight / 2),
            anchor: .topLeading,
            proposal: ProposedViewSize(width: measurement.titleWidth, height: nil),
        )
        subviews[1].place(
            at: CGPoint(x: bounds.maxX, y: bounds.minY + measurement.actionTop),
            anchor: .topTrailing,
            proposal: .unspecified,
        )
        subviews[2].place(at: bounds.origin, proposal: .unspecified)
    }

    func explicitAlignment(
        of guide: VerticalAlignment,
        in bounds: CGRect,
        proposal _: ProposedViewSize,
        subviews: Subviews,
        cache _: inout (),
    ) -> CGFloat? {
        guard guide == .brewPaneHeadingCentre else { return nil }
        return measure(width: bounds.width, subviews: subviews).centre
    }

    private func measure(width proposedWidth: CGFloat?, subviews: Subviews) -> Measurement {
        let actions = subviews[1].sizeThatFits(.unspecified)
        let lineHeight = subviews[2].sizeThatFits(.unspecified).height
        let gap = actions.width > 0 ? spacing : 0
        let minimumWidth = actions.width + gap + lineHeight
        let width = max(proposedWidth ?? minimumWidth, minimumWidth)
        let titleWidth = width - actions.width - gap
        let title = subviews[0].sizeThatFits(ProposedViewSize(width: titleWidth, height: nil))
        let actionCentre = (stacksActions ? min(actionHeight, actions.height) : actions.height) / 2
        let centre = max(actionHeight / 2, lineHeight / 2, actionCentre)
        let actionTop = centre - actionCentre
        let height = max(centre * 2, centre - lineHeight / 2 + title.height, actionTop + actions.height)
        return Measurement(
            size: CGSize(width: width, height: height),
            titleWidth: titleWidth,
            lineHeight: lineHeight,
            centre: centre,
            actionTop: actionTop,
        )
    }
}
