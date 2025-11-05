


// MARK: - CalendarView.swift

import SwiftUI

struct CalendarView: View {
    @Binding var selectedDate: Date
    let datesWithEntries: Set<Date>
    
    @State private var currentMonth: Date = Date()
    
    private let daysOfWeek = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    
    var body: some View {
        VStack {
            header
            daysOfWeekGrid
            calendarGrid
        }
        .padding()
        .background(Color.elementBackground)
        .cornerRadius(20)
        .padding(.horizontal)
    }
    
    private var header: some View {
        HStack {
            Button(action: { changeMonth(by: -1) }) {
                Image(systemName: "chevron.left")
            }
            Spacer()
            Text(monthAndYear(from: currentMonth))
                .font(.headline)
            Spacer()
            Button(action: { changeMonth(by: 1) }) {
                Image(systemName: "chevron.right")
            }
        }
        .padding(.bottom, 10)
    }
    
    private var daysOfWeekGrid: some View {
        HStack {
            ForEach(daysOfWeek, id: \.self) { day in
                Text(day)
                    .font(.caption)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity)
                    .foregroundColor(.secondaryText)
            }
        }
    }
    
    private var calendarGrid: some View {
        let days = generateDaysInMonth(for: currentMonth)
        let columns = Array(repeating: GridItem(.flexible()), count: 7)
        
        return LazyVGrid(columns: columns, spacing: 15) {
            ForEach(days.indices, id: \.self) { index in
                let date = days[index]
                if let date = date {
                    dayCell(for: date)
                } else {
                    Text("")
                        .frame(height: 45)
                }
            }
        }
    }
    
    private func dayCell(for date: Date) -> some View {
        let isSelected = Calendar.current.isDate(date, inSameDayAs: selectedDate)
        let hasEntry = datesWithEntries.contains(date.startOfDay)
        
        return Button(action: {
            selectedDate = date
        }) {
            VStack(spacing: 4) {
                Text(dayString(from: date))
                    .font(.body)
                    .frame(maxWidth: .infinity)
                    .padding(8)
                    .background(
                        Circle()
                            .fill(isSelected ? Color.accentColor : Color.clear)
                    )
                    .foregroundColor(isSelected ? .white : .primaryText)
                
                if hasEntry {
                    Circle()
                        .fill(Color.accentColor)
                        .frame(width: 5, height: 5)
                } else {
                    Spacer().frame(height: 5)
                }
            }
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Helper Functions
    
    private func changeMonth(by amount: Int) {
        if let newMonth = Calendar.current.date(byAdding: .month, value: amount, to: currentMonth) {
            currentMonth = newMonth
        }
    }
    
    private func monthAndYear(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
    
    private func dayString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    private func generateDaysInMonth(for date: Date) -> [Date?] {
        let calendar = Calendar.current
        guard let monthInterval = calendar.dateInterval(of: .month, for: date) else {
            return []
        }
        
        // dayOfWeek returns 1 for Sunday, 2 for Monday, etc.
        let firstDayOfMonthWeekday = calendar.component(.weekday, from: monthInterval.start)
        
        var days: [Date?] = []
        
        // Adjust to make Monday the first day of the week (0)
        // Sunday (1) -> 6, Monday (2) -> 0, Tuesday (3) -> 1, etc.
        let weekdayIndex = (firstDayOfMonthWeekday - 2 + 7) % 7
        
        days.append(contentsOf: Array(repeating: nil, count: weekdayIndex))
        
        let numberOfDays = calendar.range(of: .day, in: .month, for: date)?.count ?? 0
        for dayOffset in 0..<numberOfDays {
            if let newDate = calendar.date(byAdding: .day, value: dayOffset, to: monthInterval.start) {
                days.append(newDate)
            }
        }
        
        return days
    }
}

// We don't need the custom dayOfWeek extension anymore, using built-in component.
