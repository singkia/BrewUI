//
//  PaneContentWidth.swift
//  BrewUIComponents
//

import SwiftUI

public extension View {
    func brewPaneListRowInsets() -> some View {
        listRowInsets(.horizontal, BrewLayout.paneContentInset - BrewSpacing.lg)
            .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
            .alignmentGuide(.listRowSeparatorTrailing) { $0[.trailing] }
    }

    func brewPaneListRowSelection(isSelected: Bool) -> some View {
        listRowBackground(
            RoundedRectangle(cornerRadius: BrewRadius.lg, style: .continuous)
                .fill(isSelected ? Color.brewBrandTint : Color.clear)
                .padding(.horizontal, BrewSpacing.sm + BrewSpacing.xxs),
        )
    }

    /// The outer frame keeps the enclosing scroll view full-width, so its scroller stays at the pane's
    /// trailing edge rather than stopping where the content does.
    /// Configuration supplies a wider limit; other panes use the shared default.
    func brewPaneContentWidth(maxWidth: CGFloat = BrewLayout.paneContentMaxWidth) -> some View {
        frame(maxWidth: maxWidth, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .center)
    }
}
