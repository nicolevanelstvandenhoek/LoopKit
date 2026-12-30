//
//  ActionButtonStyle.swift
//  LoopKitUI
//
//  Created by Michael Pangburn on 4/15/20.
//  Copyright © 2020 LoopKit Authors. All rights reserved.
//

import SwiftUI

public struct ActionButtonStyle: ButtonStyle {
    public enum ButtonType {
        case primary
        case secondary
        case tertiary
        case destructive
    }

    private let fontColor: Color
    private let backgroundColor: Color
    private let edgeColor: Color
    private let squidge: CGFloat = 1

    @Environment(\.isEnabled) private var isEnabled: Bool
    // Elara: at least 16 pt rounding
    private var cornerRadius: CGFloat { ElaraStyle.isActive ? max(16, cardCornerRadius) : cardCornerRadius }

    public init(_ style: ButtonType = .primary) {
        switch style {
        case .primary:
            fontColor = .white
            backgroundColor = .accentColor
            edgeColor = .clear
        case .destructive:
            fontColor = .white
            // Elara: the same red as the rest of the app
            backgroundColor = ElaraStyle.isActive ? Color("LoopRed") : .pink
            edgeColor = .clear
        case .secondary:
            fontColor = .accentColor
            backgroundColor = .clear
            edgeColor = .accentColor
        case .tertiary:
            fontColor = .accentColor
            backgroundColor = Color(UIColor.secondarySystemBackground)
            edgeColor = .clear
        }
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(configuration.isPressed ? -squidge : 0)
            .padding()
            .foregroundColor(fontColor)
            .font(.headline)
            .frame(maxWidth: .infinity)
            .background(isEnabled ? backgroundColor : Color(UIColor.lightGray))
            .overlay(Color(.secondarySystemBackground).opacity(configuration.isPressed ? 0.35 : 0))
            .cornerRadius(cornerRadius)
            .padding(configuration.isPressed ? squidge : 0)
            .overlay(RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(edgeColor))
            // Elara: a soft glow under filled buttons
            .shadow(color: ElaraStyle.isActive && backgroundColor != .clear && isEnabled ? backgroundColor.opacity(0.35) : .clear, radius: 8, y: 4)
            .contentShape(Rectangle())
    }
}
