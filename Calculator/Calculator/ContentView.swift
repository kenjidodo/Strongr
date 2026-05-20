//
//  ContentView.swift
//  Calculator
//
//  Created by Kenji Dodobara on 4/27/26.
//


import SwiftUI

struct ContentView: View {
    @State private var num1: String = ""
    @State private var num2: String = ""
    @State private var answer: String = ""

    var body: some View {
        VStack {
            Spacer()
            TextField("First Number", text: $num1)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.decimalPad)
            TextField("Second Number", text: $num2)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.decimalPad)
            let first = Float(num1) ?? 0
            let second = Float(num2) ?? 0
            HStack{
                Button("+"){
                        answer = String(Float(first + second))
                    }.disabled(num1.isEmpty || num2.isEmpty)
                    .font(.largeTitle.bold())
                    .buttonStyle(.glassProminent)
                Button("-"){
                        answer = String(Float(first - second))
                    }.disabled(num1.isEmpty || num2.isEmpty)
                    .font(.largeTitle.bold())
                    .buttonStyle(.glassProminent)
                Button("x"){
                        answer = String(Float(first * second))
                    }.disabled(num1.isEmpty || num2.isEmpty)
                    .font(.largeTitle.bold())
                    .buttonStyle(.glassProminent)
                Button("÷"){
                    if second == 0{
                        Text("Error: Cannot divide by 0")
                    }
                    else{
                        answer = String(Float(first / second))
                        }
                    }.disabled(num1.isEmpty || num2.isEmpty)
                    .font(.largeTitle.bold())
                    .buttonStyle(.glassProminent)
                }
            Text("The Answer is: \(answer)")
                .font(.title.bold())
            Spacer()
            Button("Clear"){
                num1 = String(Float(0))
                num2 = String(Float(0))
                answer = ""
            }
            .font(.title.bold())
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
