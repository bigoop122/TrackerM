import SwiftUI

struct HabitDetailView: View {
    let habit: Habit
    @EnvironmentObject var habitManager: HabitManager
    
    // For a simple 30 day history view
    let daysToTrack = 30
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(habit.name)
                            .font(.system(size: 36, weight: .black, design: .rounded))
                            .foregroundColor(Color(hex: habit.colorHex))
                        
                        Text("Current Streak: \(habit.currentStreak) Days")
                            .font(.headline)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                }
                .padding(.top, 20)
                
                // Analytics Cards
                HStack(spacing: 16) {
                    StatCard(title: "Total", value: "\(habit.completedDates.count)", color: Color(hex: habit.colorHex))
                    StatCard(title: "Streak", value: "\(habit.currentStreak)", color: .white)
                }
                
                // Visual Grid
                VStack(alignment: .leading, spacing: 12) {
                    Text("Last \(daysToTrack) Days")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 8) {
                        ForEach((0..<daysToTrack).reversed(), id: \.self) { dayOffset in
                            let date = Calendar.current.date(byAdding: .day, value: -dayOffset, to: Date().startOfDay)!
                            let isCompleted = habit.isCompleted(on: date)
                            
                            RoundedRectangle(cornerRadius: 6)
                                .fill(isCompleted ? Color(hex: habit.colorHex) : Color(white: 0.15))
                                .aspectRatio(1, contentMode: .fit)
                                .overlay(
                                    Text(dateFormatter.string(from: date))
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(isCompleted ? .black : .gray)
                                )
                        }
                    }
                }
                .padding(20)
                .background(Color(white: 0.05))
                .cornerRadius(16)
                
                Spacer()
            }
            .padding(24)
        }
        .background(Color.black.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(.gray)
            
            Text(value)
                .font(.system(size: 32, weight: .black, design: .rounded))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(white: 0.05))
        .cornerRadius(16)
    }
}
