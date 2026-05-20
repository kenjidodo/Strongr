//
//  ContentView.swift
//  Dice Roller
//
//  Created by Kenji Dodobara on 4/28/26.
//

import SwiftUI

struct ContentView: View {
    
    let myList: [String] = ["rock", "paper", "scissors"]
    @State private var myPick: String = ""
    @State private var cPick: String = ""
    @State private var winCount: Int = 0
    @State private var loseCount: Int = 0
    @State private var result: String = ""


    var body: some View {
        VStack {
            Text("RPS Game")
                .font(Font.largeTitle.bold())
            Spacer()
            Text(result)
                .font(Font.largeTitle.bold())
            Spacer()
            Text("User Score: \(winCount)")
                .font(Font.largeTitle.bold())
            Text("CPU Score: \(loseCount)")
                .font(Font.largeTitle.bold())
            Spacer()
            if !result.isEmpty {
                Text("You picked \(myPick); Computer picked \(cPick)")
                    .font(.title)
            }
            
            Spacer()
            HStack{
                Button("Rock"){
                    cPick = myList.randomElement()!
                    myPick = "rock"
                    if myPick == cPick {
                        result = "It's a Tie!"
                    }
                    else if cPick == "paper" {
                        result = "You Lose!"
                        loseCount += 1
                    }
                    else {
                        result = "You Win!"
                        winCount += 1
                    }
                }.buttonStyle(.bordered)
                    .font(Font.largeTitle.bold())
                Button("Paper"){
                    cPick = myList.randomElement()!
                    myPick = "paper"
                    if myPick == cPick {
                        result = "It's a Tie!"
                    }
                    else if cPick == "scissors" {
                        result = "You Lose!"
                        loseCount += 1
                    }
                    else {
                        result = "You Win!"
                        winCount += 1
                    }
                }.buttonStyle(.bordered)
                    .font(Font.largeTitle.bold())
                Button("Scis"){
                    cPick = myList.randomElement()!
                    myPick = "scissors"
                    if myPick == cPick {
                        result = "It's a Tie!"
                    }
                    else if cPick == "rock" {
                        result = "You Lose!"
                        loseCount += 1
                    }
                    else {
                        result = "You Win!"
                        winCount += 1
                    }
                }.buttonStyle(.bordered)
                    .font(Font.largeTitle.bold())


            }
            Button("Reset Score"){
                winCount = 0
                loseCount = 0
                
            }


        }
        .padding()
    }
}

#Preview {
    ContentView()
}
