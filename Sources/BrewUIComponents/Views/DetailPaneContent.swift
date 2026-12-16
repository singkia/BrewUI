import SwiftUI

private nonisolated enum DetailTopAnchor: AlignmentID {
    static func defaultValue(in dimensions: ViewDimensions) -> CGFloat {
        dimensions[.top]
    }
}

private extension VerticalAlignment {
    nonisolated static let brewDetailTop = VerticalAlignment(DetailTopAnchor.self)
}

public extension View {
    func brewDetailTopAnchor() -> some View {
        alignmentGuide(.brewDetailTop) { $0[.top] }
    }

    func brewDetailPaneContent() -> some View {
        brewPaneFirstRowInset(anchor: .brewDetailTop, target: .headingTop)
            .padding(.horizontal, BrewLayout.paneContentInset)
            .padding(.bottom, BrewSpacing.xl)
    }
}
