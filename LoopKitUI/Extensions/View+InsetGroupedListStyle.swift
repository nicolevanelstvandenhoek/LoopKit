//
//  View+InsetGroupedListStyle.swift
//  LoopKitUI
//
//  Created by Rick Pasetto on 11/25/20.
//  Copyright © 2020 LoopKit Authors. All rights reserved.
//

import SwiftUI


extension View {

    public func insetGroupedListStyle() -> some View {
        modifier(CustomInsetGroupedListStyle())
    }
}

fileprivate struct CustomInsetGroupedListStyle: ViewModifier, HorizontalSizeClassOverride {

    @ViewBuilder func body(content: Content) -> some View {
        // For compact sizes (e.g. iPod Touch), don't inset, in order to more efficiently utilize limited real estate
        if horizontalOverride == .compact {
            content
                .listStyle(GroupedListStyle())
                .environment(\.horizontalSizeClass, horizontalOverride)
                .elaraListBackground()
        } else {
            content
                .listStyle(InsetGroupedListStyle())
                .environment(\.horizontalSizeClass, horizontalOverride)
                .elaraListBackground()
        }
    }
}

/// Trio's Elara skin for device screens (pumps, CGMs). Trio sets "TrioElaraSkinActive" while the
/// skin is on; lists then sit on the soft Elara gradient instead of the grey grouped background.
public enum ElaraStyle {
    public static var isActive: Bool { UserDefaults.standard.bool(forKey: "TrioElaraSkinActive") }

    public static func background(_ scheme: ColorScheme) -> LinearGradient {
        scheme == .dark
            ? LinearGradient(colors: [Color(red: 0.08, green: 0.15, blue: 0.35), Color(red: 0.05, green: 0.09, blue: 0.19), Color(red: 0.04, green: 0.06, blue: 0.11)], startPoint: .top, endPoint: .bottom)
            : LinearGradient(colors: [Color(red: 0.86, green: 0.92, blue: 0.81), Color(red: 0.96, green: 0.97, blue: 0.94)], startPoint: .top, endPoint: .bottom)
    }

    /// The color at the bottom of `background(_:)`.
    public static func bottomColor(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.04, green: 0.06, blue: 0.11) : Color(red: 0.96, green: 0.97, blue: 0.94)
    }

    /// Translucent card fill for list rows, the same as Trio's own Elara cards
    /// (white 5 % by night, white 72 % by day), instead of the grey grouped cells.
    public static let rowFill = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor.white.withAlphaComponent(0.05)
            : UIColor.white.withAlphaComponent(0.72)
    })
}

fileprivate struct ElaraListBackground: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    @ViewBuilder func body(content: Content) -> some View {
        if ElaraStyle.isActive {
            content
                .scrollContentBackground(.hidden)
                .background(ElaraStyle.background(colorScheme).ignoresSafeArea())
        } else {
            content
        }
    }
}

extension View {
    /// Gives list rows the Elara card fill while Trio's Elara skin is on; the system cell otherwise.
    /// Apply it to the rows or sections inside a List. A row's own `listRowBackground` still wins.
    public func elaraRows() -> some View {
        listRowBackground(ElaraStyle.isActive ? ElaraStyle.rowFill : nil)
    }

    /// Puts lists on the Elara gradient while Trio's Elara skin is on; no change otherwise.
    public func elaraListBackground() -> some View {
        modifier(ElaraListBackground())
    }
}

fileprivate struct ElaraBottomBarBackground: ViewModifier {
    let ignoresSafeArea: Bool
    @Environment(\.colorScheme) private var colorScheme

    @ViewBuilder func body(content: Content) -> some View {
        if ElaraStyle.isActive {
            // Elara: no grey bar; the bar takes the bottom color of the list's gradient,
            // so the buttons sit on one continuous background
            content
                .padding(.bottom, 8)
                .background(ElaraStyle.bottomColor(colorScheme).ignoresSafeArea())
        } else if ignoresSafeArea {
            content.background(Color(UIColor.secondarySystemGroupedBackground).shadow(radius: 5).ignoresSafeArea())
        } else {
            content.background(Color(UIColor.secondarySystemGroupedBackground).shadow(radius: 5))
        }
    }
}

extension View {
    /// Background of the button bar at the bottom of device and setup screens:
    /// grey with a shadow normally, none with the Elara skin.
    public func elaraBottomBarBackground(ignoresSafeArea: Bool = false) -> some View {
        modifier(ElaraBottomBarBackground(ignoresSafeArea: ignoresSafeArea))
    }
}

fileprivate struct ElaraPageBackground: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    @ViewBuilder func body(content: Content) -> some View {
        if ElaraStyle.isActive {
            content.background(ElaraStyle.background(colorScheme).ignoresSafeArea())
        } else {
            content.background(Color(.systemGroupedBackground).ignoresSafeArea(.container))
        }
    }
}

fileprivate struct ElaraActionAreaBackground: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    @ViewBuilder func body(content: Content) -> some View {
        content.background {
            if ElaraStyle.isActive {
                // Elara: no grey bar, the buttons sit on the bottom color of the gradient
                ElaraStyle.bottomColor(colorScheme)
                    .ignoresSafeArea([.container, .keyboard], edges: [.bottom, .horizontal])
            } else {
                Color(.secondarySystemGroupedBackground)
                    .shadow(radius: 5)
                    .ignoresSafeArea([.container, .keyboard], edges: [.bottom, .horizontal])
            }
        }
    }
}

extension View {
    /// Page background behind a card list or setup page: the Elara gradient with the skin on,
    /// the grouped background otherwise.
    public func elaraPageBackground() -> some View {
        modifier(ElaraPageBackground())
    }

    /// Background of the pinned action area before iOS 26 (from iOS 26 on it is a glass card).
    func elaraActionAreaBackground() -> some View {
        modifier(ElaraActionAreaBackground())
    }
}
