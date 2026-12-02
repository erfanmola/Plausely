import AnalyticsCore
import SwiftUI

/// Home design tokens: grouped canvas, elevated cards, capsule pills.
/// System colors throughout so light/dark follow the device.
enum HomeStyle {
    static var page: Color {
#if os(iOS)
        Color(.systemGroupedBackground)
#else
        Color(nsColor: .windowBackgroundColor)
#endif
    }

    static var card: Color {
#if os(iOS)
        Color(.secondarySystemGroupedBackground)
#else
        Color(nsColor: .controlBackgroundColor)
#endif
    }

    static var barFill: Color { .accentColor.opacity(0.15) }
    static var totalBarFill: Color {
#if os(iOS)
        Color(.secondarySystemFill)
#else
        Color.secondary.opacity(0.14)
#endif
    }
    static var corner: CGFloat { 22 }
}

/// Elevated white card shared by every home section.
struct HomeCard<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(HomeStyle.card, in: RoundedRectangle(cornerRadius: HomeStyle.corner, style: .continuous))
    }
}

/// Capsule pill button (site/period pickers): label-only content in a card
/// capsule. Haptic-free; menus handle their own feedback.
struct HomePill<Label: View, MenuItems: View>: View {
    private let label: Label
    private let menuItems: MenuItems
    private let identifier: String

    init(
        identifier: String,
        @ViewBuilder label: () -> Label,
        @ViewBuilder menuItems: () -> MenuItems
    ) {
        self.identifier = identifier
        self.label = label()
        self.menuItems = menuItems()
    }

    var body: some View {
        Menu {
            menuItems
        } label: {
            label
                .lineLimit(1)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(HomeStyle.card, in: Capsule(style: .continuous))
        }
        .accessibilityIdentifier(identifier)
    }
}

/// Capsule control treatment: Liquid Glass where the floor allows it,
/// the frosted material before that (and on CI toolchains whose SDK
/// predates glass). Content supplies its own padding; the shape hugs
/// it either way. Plain glass, never interactive: the morph distortion
/// visibly jumps menu pills on present/dismiss.
extension View {
    @ViewBuilder
    func glassCapsule() -> some View {
        if #available(iOS 26, macOS 26, *) {
            self.glassEffect(.regular, in: Capsule())
        } else {
            self.background(.thinMaterial, in: Capsule(style: .continuous))
        }
    }
}

/// Frosted-glass tile for glyph marks (monograms): Liquid Glass where
/// the floor allows it, quiet system fill before that.
extension View {
    @ViewBuilder
    func glassTile(cornerRadius: CGFloat = 12) -> some View {
        if #available(iOS 26, macOS 26, *) {
            self.glassEffect(.regular, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            self.background(.quaternary, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
    }
}

/// Bold card title used by every home family card.
struct HomeCardTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.title3)
            .bold()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 4)
    }
}
