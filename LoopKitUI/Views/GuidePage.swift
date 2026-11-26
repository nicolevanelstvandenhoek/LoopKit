//
//  GuidePage.swift
//  LoopKitUI
//
//  Created by Pete Schwamb on 2020-03-04.
//  Copyright © 2020 LoopKit Authors. All rights reserved.
//

import SwiftUI

public struct GuidePage<Content, ActionAreaContent>: View where Content: View, ActionAreaContent: View {
    let content: Content
    let actionAreaContent: ActionAreaContent

    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Environment(\.colorScheme) private var colorScheme

    public init(@ViewBuilder content: @escaping () -> Content,
         @ViewBuilder actionAreaContent: @escaping () -> ActionAreaContent)
    {
        self.content = content()
        self.actionAreaContent = actionAreaContent()
    }

    public var body: some View {
        VStack(spacing: 0) {
            List {
                Group {
                    if self.horizontalSizeClass == .compact {
                        Section(header: EmptyView(), footer: EmptyView()) {
                            self.content
                        }
                    } else {
                        self.content
                    }
                }
                .elaraRows()
            }
            .insetGroupedListStyle()
            VStack {
                self.actionAreaContent
            }
            .padding(self.horizontalSizeClass == .regular ? .bottom : [])
            .padding(.bottom, ElaraStyle.isActive ? 12 : 0)
            // Elara: the button floats on the gradient instead of a white bar
            .background(ElaraStyle.isActive ? AnyView(Color.clear) : AnyView(Color(UIColor.secondarySystemGroupedBackground).shadow(radius: 5)))
        }
        .background(ElaraStyle.isActive ? AnyView(ElaraStyle.background(colorScheme).ignoresSafeArea()) : AnyView(EmptyView()))
        .edgesIgnoringSafeArea(.bottom)
    }
}

struct GuidePage_Previews: PreviewProvider {
    static var previews: some View {
        GuidePage(content: {
            Text("content")
            Text("more content")
            Image(systemName: "circle")
        }) {
            Button(action: {
                print("Button tapped")
            }) {
                Text("Action Button")
                    .actionButtonStyle()
            }
        }
    }
}

