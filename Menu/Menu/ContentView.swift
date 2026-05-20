//
//  ContentView.swift
//  Menu
//
//  Created by Kenji Dodobara on 4/30/26.
//

import SwiftUI

struct Item: Identifiable{
    let id = UUID()
    var name: String
    var isComplete: Bool = false
}

struct ContentView: View {
    
    @State var myList: [Item] = []
    @State var newHabit: String = ""
    @State var doneCount: Int = 0


    var body: some View {
        VStack {
            Text("Habit Tracker")
                .font(Font.largeTitle)
            Text("Progress: \(myList.filter { $0.isComplete }.count)/\(myList.count)")
            HStack{
                Spacer()
                TextField("Enter Habit", text: $newHabit)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                Button("Add"){
                    myList.append(Item(name: newHabit))
                                }                        .buttonStyle(.bordered)
                Spacer()

            }
            
            List{
                Section("My Habits"){
                ForEach($myList){ $habit in
                    HStack{
                        Button("") {
                            habit.isComplete.toggle()
                        }
                        Image(systemName: habit.isComplete ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(.blue)
                        TextField("Habit name", text: $habit.name)
                            .strikethrough(habit.isComplete)
                        
                    }
                }.onDelete{ currentSelection in
                    myList.remove(atOffsets: currentSelection)
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
