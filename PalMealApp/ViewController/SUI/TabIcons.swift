// MARK: - TabIcons.swift

import SwiftUI

struct HomeIcon: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY + 2))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY - 2))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY - 2))
        path.closeSubpath()
        return path
    }
}

struct PawIcon: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        // Main pad
        path.addEllipse(in: CGRect(x: rect.width * 0.2, y: rect.height * 0.4, width: rect.width * 0.6, height: rect.height * 0.5))
        // Toes
        path.addEllipse(in: CGRect(x: rect.width * 0.1, y: rect.height * 0.1, width: rect.width * 0.25, height: rect.height * 0.25))
        path.addEllipse(in: CGRect(x: rect.width * 0.375, y: rect.height * 0.0, width: rect.width * 0.25, height: rect.height * 0.25))
        path.addEllipse(in: CGRect(x: rect.width * 0.65, y: rect.height * 0.1, width: rect.width * 0.25, height: rect.height * 0.25))
        return path
    }
}
