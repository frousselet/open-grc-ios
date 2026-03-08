//
//  Theme.swift
//  Open GRC
//
//  Created by François Rousselet on 08/03/2026.
//

import SwiftUI

// MARK: - Cross-Platform Colors

extension Color {
    /// Background color equivalent to UIColor.secondarySystemBackground (light gray on iOS, windowBackground on macOS)
    static var secondarySystemBackground: Color {
        #if os(macOS)
        Color(nsColor: .windowBackgroundColor)
        #else
        Color(uiColor: .secondarySystemBackground)
        #endif
    }

    /// Background color equivalent to UIColor.tertiarySystemBackground
    static var tertiarySystemBackground: Color {
        #if os(macOS)
        Color(nsColor: .controlBackgroundColor)
        #else
        Color(uiColor: .tertiarySystemBackground)
        #endif
    }

    /// Background color equivalent to UIColor.systemBackground
    static var systemBackground: Color {
        #if os(macOS)
        Color(nsColor: .windowBackgroundColor)
        #else
        Color(uiColor: .systemBackground)
        #endif
    }
}

// MARK: - Cross-Platform Image

#if os(macOS)
import AppKit
typealias PlatformImage = NSImage
#else
import UIKit
typealias PlatformImage = UIImage
#endif

/// Creates a SwiftUI Image from a PlatformImage (UIImage on iOS, NSImage on macOS)
func platformImage(_ image: PlatformImage) -> Image {
    #if os(macOS)
    Image(nsImage: image)
    #else
    Image(uiImage: image)
    #endif
}

/// Extension pour convertir les noms de couleur string en Color SwiftUI
extension Color {
    init(_ colorName: String) {
        switch colorName.lowercased() {
        case "red":
            self = .red
        case "orange":
            self = .orange
        case "yellow":
            self = .yellow
        case "green":
            self = .green
        case "blue":
            self = .blue
        case "purple":
            self = .purple
        case "gray", "grey":
            self = .gray
        default:
            self = .primary
        }
    }
}

/// Thème de l'application Open GRC
struct GRCTheme {
    
    // MARK: - Couleurs principales
    
    static let primaryBlue = Color(red: 0.0, green: 0.48, blue: 0.8)
    static let secondaryBlue = Color(red: 0.2, green: 0.6, blue: 0.86)
    
    static let success = Color.green
    static let warning = Color.orange
    static let danger = Color.red
    static let info = Color.blue
    
    // MARK: - Couleurs de risque
    
    struct Risk {
        static let negligible = Color.green
        static let low = Color.blue
        static let medium = Color.yellow
        static let high = Color.orange
        static let critical = Color.red
    }
    
    // MARK: - Couleurs DIC
    
    struct DIC {
        static let none = Color.gray
        static let low = Color.green
        static let medium = Color.yellow
        static let high = Color.orange
        static let critical = Color.red
    }
    
    // MARK: - Couleurs de statut
    
    struct Status {
        static let draft = Color.gray
        static let submitted = Color.blue
        static let approved = Color.green
        static let rejected = Color.red
        
        static let planned = Color.blue
        static let inProgress = Color.orange
        static let completed = Color.green
        static let cancelled = Color.gray
        
        static let active = Color.green
        static let deprecated = Color.orange
        static let endOfLife = Color.red
        static let retired = Color.gray
    }
    
    // MARK: - Couleurs de conformité
    
    struct Compliance {
        static let notEvaluated = Color.gray
        static let nonCompliant = Color.red
        static let partiallyCompliant = Color.orange
        static let compliant = Color.green
        static let notApplicable = Color.blue
    }
    
    // MARK: - Couleurs de module
    
    struct Module {
        static let governance = Color.blue
        static let assets = Color.purple
        static let risks = Color.orange
        static let compliance = Color.green
        static let dashboard = Color.cyan
    }
    
    // MARK: - Icônes par module
    
    struct Icons {
        // Governance
        static let scope = "building.columns.fill"
        static let site = "building.2.fill"
        static let issue = "exclamationmark.bubble.fill"
        static let stakeholder = "person.3.fill"
        static let objective = "target"
        static let activity = "flowchart.fill"
        
        // Assets
        static let essentialAsset = "star.fill"
        static let supportAsset = "cube.fill"
        static let dependency = "arrow.triangle.branch"
        static let assetGroup = "folder.fill"
        
        // Risks
        static let risk = "exclamationmark.shield.fill"
        static let threat = "person.fill.xmark"
        static let vulnerability = "shield.slash.fill"
        static let scenario = "questionmark.diamond.fill"
        static let treatment = "bandage.fill"
        static let acceptance = "checkmark.seal.fill"
        
        // Compliance
        static let framework = "doc.text.fill"
        static let section = "list.bullet.indent"
        static let requirement = "checkmark.circle.fill"
        static let assessment = "clipboard.fill"
        static let actionPlan = "list.bullet.clipboard.fill"
        static let mapping = "link.circle.fill"
        
        // General
        static let add = "plus.circle.fill"
        static let edit = "pencil.circle.fill"
        static let delete = "trash.circle.fill"
        static let filter = "line.3.horizontal.decrease.circle.fill"
        static let search = "magnifyingglass"
        static let refresh = "arrow.clockwise"
        static let export = "square.and.arrow.up.fill"
    }
    
    // MARK: - Typographie
    
    struct Typography {
        static let largeTitle = Font.largeTitle.weight(.bold)
        static let title = Font.title.weight(.semibold)
        static let title2 = Font.title2.weight(.semibold)
        static let title3 = Font.title3.weight(.semibold)
        static let headline = Font.headline
        static let subheadline = Font.subheadline
        static let body = Font.body
        static let callout = Font.callout
        static let caption = Font.caption
        static let caption2 = Font.caption2
    }
    
    // MARK: - Spacing
    
    struct Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }
    
    // MARK: - Corner Radius
    
    struct CornerRadius {
        static let small: CGFloat = 4
        static let medium: CGFloat = 8
        static let large: CGFloat = 12
        static let xLarge: CGFloat = 16
    }
    
    // MARK: - Shadows
    
    struct Shadow {
        static let small = (color: Color.black.opacity(0.05), radius: 2.0, x: 0.0, y: 1.0)
        static let medium = (color: Color.black.opacity(0.1), radius: 4.0, x: 0.0, y: 2.0)
        static let large = (color: Color.black.opacity(0.15), radius: 8.0, x: 0.0, y: 4.0)
    }
}

// MARK: - View Modifiers

struct CardStyle: ViewModifier {
    var backgroundColor: Color = .systemBackground
    
    func body(content: Content) -> some View {
        content
            .padding(GRCTheme.Spacing.md)
            .background(backgroundColor)
            .cornerRadius(GRCTheme.CornerRadius.large)
            .shadow(
                color: GRCTheme.Shadow.medium.color,
                radius: GRCTheme.Shadow.medium.radius,
                x: GRCTheme.Shadow.medium.x,
                y: GRCTheme.Shadow.medium.y
            )
    }
}

struct SectionHeaderStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(GRCTheme.Typography.headline)
            .foregroundStyle(.secondary)
            .textCase(.uppercase)
            .tracking(0.5)
    }
}

struct GlassCardStyle: ViewModifier {
    var tintColor: Color?

    func body(content: Content) -> some View {
        content
            .padding(GRCTheme.Spacing.md)
            .glassEffect(
                tintColor.map { .regular.tint($0) } ?? .regular,
                in: RoundedRectangle(cornerRadius: GRCTheme.CornerRadius.large)
            )
    }
}

extension View {
    /// Applique le style de carte classique
    func cardStyle(backgroundColor: Color = .systemBackground) -> some View {
        modifier(CardStyle(backgroundColor: backgroundColor))
    }

    /// Applique le style de carte Liquid Glass
    func glassCardStyle(tint: Color? = nil) -> some View {
        modifier(GlassCardStyle(tintColor: tint))
    }

    /// Applique le style d'en-tête de section
    func sectionHeaderStyle() -> some View {
        modifier(SectionHeaderStyle())
    }
}

// MARK: - Badge View

struct StatusBadge: View {
    let text: String
    let color: Color
    let icon: String?
    
    init(_ text: String, color: Color, icon: String? = nil) {
        self.text = text
        self.color = color
        self.icon = icon
    }
    
    var body: some View {
        HStack(spacing: 4) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.caption2)
            }
            Text(text)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.2))
        .foregroundStyle(color)
        .cornerRadius(6)
    }
}

// MARK: - Progress Circle

struct ProgressCircle: View {
    let progress: Double // 0-100
    let size: CGFloat
    let lineWidth: CGFloat
    let color: Color
    
    init(progress: Double, size: CGFloat = 60, lineWidth: CGFloat = 6, color: Color = .blue) {
        self.progress = max(0, min(100, progress))
        self.size = size
        self.lineWidth = lineWidth
        self.color = color
    }
    
    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .stroke(color.opacity(0.2), lineWidth: lineWidth)
            
            // Progress arc
            Circle()
                .trim(from: 0, to: progress / 100)
                .stroke(
                    color,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
            
            // Percentage text
            Text("\(Int(progress))%")
                .font(.system(size: size / 3, weight: .bold))
                .foregroundStyle(color)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Empty State View

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?
    
    init(
        icon: String,
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }
    
    var body: some View {
        VStack(spacing: GRCTheme.Spacing.lg) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            VStack(spacing: GRCTheme.Spacing.sm) {
                Text(title)
                    .font(GRCTheme.Typography.title2)
                    .foregroundStyle(.primary)
                
                Text(message)
                    .font(GRCTheme.Typography.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Label(actionTitle, systemImage: "plus.circle.fill")
                        .font(GRCTheme.Typography.headline)
                }
                .buttonStyle(.glassProminent)
                .tint(GRCTheme.primaryBlue)
            }
        }
        .padding(GRCTheme.Spacing.xl)
    }
}

#Preview("Status Badges") {
    VStack(spacing: 16) {
        StatusBadge("Brouillon", color: GRCTheme.Status.draft, icon: "doc")
        StatusBadge("Soumis", color: GRCTheme.Status.submitted, icon: "paperplane")
        StatusBadge("Approuvé", color: GRCTheme.Status.approved, icon: "checkmark")
        StatusBadge("Critique", color: GRCTheme.Risk.critical, icon: "exclamationmark.triangle.fill")
        StatusBadge("Conforme", color: GRCTheme.Compliance.compliant, icon: "checkmark.seal.fill")
    }
    .padding()
}

#Preview("Progress Circle") {
    HStack(spacing: 32) {
        ProgressCircle(progress: 25, color: .red)
        ProgressCircle(progress: 50, color: .orange)
        ProgressCircle(progress: 75, color: .blue)
        ProgressCircle(progress: 100, color: .green)
    }
    .padding()
}

#Preview("Empty State") {
    EmptyStateView(
        icon: "tray",
        title: "Aucun risque",
        message: "Commencez par créer votre premier risque pour suivre les menaces de votre organisation.",
        actionTitle: "Créer un risque",
        action: {}
    )
}
