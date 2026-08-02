import SwiftUI

struct ContentView: View {
    @EnvironmentObject var habitManager: HabitManager
    @State private var showingAddHabit = false
    @State private var newHabitName = ""
    @State private var selectedColor = "#FFFFFF"
    
    let colors = ["#FFFFFF", "#FF3B30", "#FF9500", "#FFCC00", "#30D158", "#5AC8FA", "#0A84FF", "#BF5AF2", "#FF2D55"]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 32) {
                        
                        // Header section
                        HStack {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("TODAY")
                                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                                    .foregroundColor(.gray)
                                
                                Text("\(habitManager.completedTodayCount()) / \(habitManager.totalHabitsCount())")
                                    .font(.system(size: 48, weight: .black, design: .rounded))
                                    .foregroundColor(.white)
                                    + Text(" COMPLETED")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                            
                            Button(action: { showingAddHabit.toggle() }) {
                                Image(systemName: "plus")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.black)
                                    .frame(width: 44, height: 44)
                                    .background(Color.white)
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.top, 20)
                        
                        // Habits Grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            ForEach(habitManager.habits) { habit in
                                NavigationLink(destination: HabitDetailView(habit: habit)) {
                                    HabitCard(habit: habit)
                                }
                                .buttonStyle(PlainButtonStyle()) // prevents blue tint on text
                            }
                        }
                    }
                    .padding(24)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingAddHabit) {
                addHabitSheet
            }
        }
        .accentColor(.white) // Back button color
    }
    
    // Add Habit Sheet
    var addHabitSheet: some View {
        NavigationView {
            ZStack {
                Color(white: 0.05).ignoresSafeArea()
                
                VStack(spacing: 32) {
                    TextField("Habit Name", text: $newHabitName)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding()
                        .background(Color(white: 0.15))
                        .cornerRadius(12)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Color")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 16) {
                            ForEach(colors, id: \.self) { hex in
                                Circle()
                                    .fill(Color(hex: hex))
                                    .frame(width: 44, height: 44)
                                    .overlay(
                                        Circle().stroke(Color.white, lineWidth: selectedColor == hex ? 3 : 0)
                                    )
                                    .onTapGesture {
                                        selectedColor = hex
                                    }
                            }
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        if !newHabitName.isEmpty {
                            habitManager.addHabit(name: newHabitName, colorHex: selectedColor)
                            newHabitName = ""
                            selectedColor = "#FFFFFF"
                            showingAddHabit = false
                        }
                    }) {
                        Text("Add Habit")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(newHabitName.isEmpty ? Color.gray : Color.white)
                            .cornerRadius(12)
                    }
                    .disabled(newHabitName.isEmpty)
                }
                .padding(24)
                .navigationTitle("New Habit")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Cancel") { showingAddHabit = false }
                            .foregroundColor(.white)
                    }
                }
            }
        }
    }
}

// Custom Card View for each Habit
struct HabitCard: View {
    let habit: Habit
    @EnvironmentObject var habitManager: HabitManager
    
    var body: some View {
        let isCompleted = habit.isCompleted(on: Date())
        let hColor = Color(hex: habit.colorHex)
        
        VStack(alignment: .leading, spacing: 16) {
            // Icon / Checkbox
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    habitManager.toggleHabitCompletion(habitID: habit.id, date: Date())
                }
            }) {
                ZStack {
                    Circle()
                        .strokeBorder(isCompleted ? hColor : Color(white: 0.3), lineWidth: 2)
                        .background(Circle().fill(isCompleted ? hColor : Color.clear))
                        .frame(width: 40, height: 40)
                    
                    if isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.black)
                    }
                }
            }
            
            Spacer(minLength: 20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                Text("\(habit.currentStreak) Day Streak")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(hColor)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.08))
        .cornerRadius(20)
        // Add a subtle border or glow if completed
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(isCompleted ? hColor.opacity(0.3) : Color.clear, lineWidth: 1)
        )
    }
}
