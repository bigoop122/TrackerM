import Foundation
import SwiftUI

class HabitManager: ObservableObject {
    @Published var habits: [Habit] = []
    
    private let saveKey = "SavedHabits"
    
    init() {
        loadHabits()
        
        // Seed initial data if empty to match the user's spreadsheet
        if habits.isEmpty {
            seedInitialHabits()
        }
    }
    
    func addHabit(name: String, colorHex: String) {
        let newHabit = Habit(name: name, colorHex: colorHex)
        habits.append(newHabit)
        saveHabits()
    }
    
    func toggleHabitCompletion(habitID: UUID, date: Date) {
        if let index = habits.firstIndex(where: { $0.id == habitID }) {
            // Must use a temporary local copy to mutate the set
            var tempHabit = habits[index]
            tempHabit.toggleCompletion(for: date)
            habits[index] = tempHabit
            saveHabits()
        }
    }
    
    func deleteHabits(at offsets: IndexSet) {
        habits.remove(atOffsets: offsets)
        saveHabits()
    }
    
    // MARK: - Weekly/Daily Stats
    
    func completedTodayCount() -> Int {
        let today = Date().startOfDay
        return habits.filter { $0.isCompleted(on: today) }.count
    }
    
    func totalHabitsCount() -> Int {
        return habits.count
    }
    
    // MARK: - Persistence
    
    private func saveHabits() {
        if let encoded = try? JSONEncoder().encode(habits) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
    
    private func loadHabits() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([Habit].self, from: data) {
            habits = decoded
        }
    }
    
    private func seedInitialHabits() {
        let initialHabits = [
            Habit(name: "NO FAP", colorHex: "#FF3B30"),      // Red
            Habit(name: "CHEMISTRY", colorHex: "#0A84FF"),   // Blue
            Habit(name: "MATHEMATICS", colorHex: "#30D158"), // Green
            Habit(name: "PHYSICS", colorHex: "#BF5AF2")      // Purple
        ]
        habits = initialHabits
        saveHabits()
    }
}
