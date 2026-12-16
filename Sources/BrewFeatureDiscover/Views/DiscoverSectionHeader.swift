import BrewUIComponents
import SwiftUI

struct DiscoverSectionHeader: View {
    let title: LocalizedStringResource

    var body: some View {
        Text(title)
            .brewPlainListSectionHeader()
    }
}
