import Foundation
import SwiftUI

struct Habit: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var colorHex: String
    var completedDates: Set<Date>
    var creationDate: Date
    
    // Default initializer
    init(id: UUID = UUID(), name: String, colorHex: String = "#FFFFFF", completedDates: Set<Date> = [], creationDate: Date = Date()) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.completedDates = completedDates
        self.creationDate = creationDate
    }
    
    // Check if habit is completed on a specific day
    func isCompleted(on date: Date) -> Bool {
        completedDates.contains(date.startOfDay)
    }
    
    // Toggle completion for a specific day
    mutating func toggleCompletion(for date: Date) {
        let normalizedDate = date.startOfDay
        if completedDates.contains(normalizedDate) {
            completedDates.remove(normalizedDate)
        } else {
            completedDates.insert(normalizedDate)
        }
    }
    
    // Calculate streak
    var currentStreak: Int {
        var streak = 0
        var currentDate = Date().startOfDay
        
        // If not completed today, check yesterday. If yesterday is not completed, streak is 0.
        if !isCompleted(on: currentDate) {
            if !isCompleted(on: Calendar.current.date(byAdding: .day, value: -1, to: currentDate)!) {
                return 0
            }
            currentDate = Calendar.current.date(byAdding: .day, value: -1, to: currentDate)!
        }
        
        while isCompleted(on: currentDate) {
            streak += 1
            guard let previous = Calendar.current.date(byAdding: .day, value: -1, to: currentDate) else { break }
            currentDate = previous
        }
        
        return streak
    }
}

// Extension to help normalize dates (ignoring time)
extension Date {
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
}
