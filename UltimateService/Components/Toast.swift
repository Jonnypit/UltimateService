//  Toast.swift
//  UltimateServices
//
//  Created by Jon Henry on 8/26/25.
//
//  Lightweight toast component for inline success/info messages.

///
/// Lightweight, reusable toast UI for brief status feedback.
///
/// Provides a small banner that animates in/out from the top or bottom edge
/// and auto-dismisses after a short duration. Styles support info, success,
/// warning, and error states.
///

import SwiftUI

/// A small, unobtrusive toast view that sits above content.
struct Toast: View {
    /// Visual style variants for the toast.
    enum Style { case info, success, warning, error }

    /// Message text displayed in the toast.
    let text: String
    /// Visual style applied to colors and background.
    var style: Style = .info
    /// Optional SF Symbol name to show to the left of the text.
    var icon: String? = nil

    /// Background fill for the toast capsule based on the current `style`.
    private var bg: AnyShapeStyle {
        switch style {
        case .info:    return AnyShapeStyle(.ultraThinMaterial)
        case .success: return AnyShapeStyle(Color.green.opacity(0.25))
        case .warning: return AnyShapeStyle(Color.yellow.opacity(0.25))
        case .error:   return AnyShapeStyle(Color.red.opacity(0.25))
        }
    }

    /// Foreground (text/icon) color based on the current `style`.
    private var fg: Color {
        switch style {
        case .info:    return .primary
        case .success: return Color.green
        case .warning: return Color.yellow
        case .error:   return Color.red
        }
    }

    var body: some View {
        HStack(spacing: 8) {
            if let icon { Image(systemName: icon) }
            Text(text).font(.callout).bold()
        }
        .foregroundStyle(fg)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(bg, in: Capsule())
        .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
        .accessibilityLabel(text)
    }
}

// MARK: - View Modifier
///
/// A view modifier that overlays a toast at the specified screen edge and auto-hides it.
///
/// - Parameters:
///   - show: Binding that controls toast visibility.
///   - text: Message to display.
///   - style: Visual style of the toast.
///   - icon: Optional SF Symbol name.
///   - duration: Time in seconds before auto-dismiss.
///   - edge: Top or bottom alignment where the toast appears.
struct ToastModifier: ViewModifier {
    /// Controls whether the toast is visible.
    @Binding var show: Bool
    /// Message text to display.
    let text: String
    /// Visual style to apply.
    var style: Toast.Style = .info
    /// Optional SF Symbol to show.
    var icon: String? = nil
    /// Auto-hide delay in seconds.
    var duration: TimeInterval = 1.6
    /// Screen edge used for presentation.
    var edge: Alignment = .bottom

    func body(content: Content) -> some View {
        ZStack(alignment: edge) {
            content
            if show {
                Toast(text: text, style: style, icon: icon)
                    .transition(.move(edge: edge == .bottom ? .bottom : .top).combined(with: .opacity))
                    .padding(.bottom, edge == .bottom ? 24 : 0)
                    .padding(.top, edge == .top ? 24 : 0)
                    .onAppear {
                        // Schedule dismissal on the main queue after the configured duration
                        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) { show = false }
                        }
                    }
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.9), value: show)
    }
}

extension View {
    /// Attach a toast to any view.
    ///
    /// - Parameters:
    ///   - show: Binding that controls toast visibility.
    ///   - text: Message to display.
    ///   - style: Visual style of the toast (default: `.info`).
    ///   - icon: Optional SF Symbol name (default: `nil`).
    ///   - duration: Auto-hide delay in seconds (default: `1.6`).
    ///   - edge: Edge alignment for presentation (default: `.bottom`).
    func toast(show: Binding<Bool>,
               text: String,
               style: Toast.Style = .info,
               icon: String? = nil,
               duration: TimeInterval = 1.6,
               edge: Alignment = .bottom) -> some View {
        self.modifier(ToastModifier(show: show, text: text, style: style, icon: icon, duration: duration, edge: edge))
    }
}

// MARK: - Previews
#Preview {
    VStack {
        Spacer()
        PrimaryButton(title: "Trigger Toast") {}
    }
    .toast(show: .constant(true), text: "Job added", style: .success, icon: "checkmark.circle.fill")
    .preferredColorScheme(.dark)
    .padding()
    .background(Color.black)
}

