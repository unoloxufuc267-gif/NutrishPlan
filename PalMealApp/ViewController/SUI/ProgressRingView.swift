// MARK: - ProgressRingView.swift

import SwiftUI

struct ProgressRingView: View {
    let title: String
    let progress: Double
    let goal: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(lineWidth: 10.0)
                    .opacity(0.1)
                    .foregroundColor(color)
                
                Circle()
                    .trim(from: 0.0, to: CGFloat(min(self.progress, 1.0)))
                    .stroke(style: StrokeStyle(lineWidth: 10.0, lineCap: .round, lineJoin: .round))
                    .foregroundColor(color)
                    .rotationEffect(Angle(degrees: 270.0))
                    .animation(.spring(response: 0.8, dampingFraction: 0.8), value: progress)
                
                Text(String(format: "%.0f%%", min(self.progress, 1.0) * 100.0))
                    .font(.caption)
                    .fontWeight(.bold)
            }
            .frame(width: 70, height: 70)
            
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondaryText)
            
            Text(goal)
                .font(.caption2)
                .foregroundColor(.secondaryText)
        }
    }
}
