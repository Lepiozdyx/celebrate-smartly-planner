//
//  ContentView.swift
//  Celebrate Smartly Planner
//
//  Created by User on 30.01.2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Query(sort: \EventData.date) private var events: [EventData]
    @State var currentTabIndex: Int = 0
    @AppStorage("hasSeenTutorial") private var isTutorialPresented: Bool = !UserDefaults.standard.bool(forKey: "hasSeenTutorial")
    
    var body: some View {
        ZStack
        {
            Color(.black)
            VStack(spacing: 0)
            {
                if currentTabIndex == 0
                {
                    EventsView()
                }
                else if currentTabIndex == 1
                {
                    CalendarView(events: events)
                }
                else if currentTabIndex == 2
                {
                    StatsView()
                }
                NavBar(currentTabIndex: $currentTabIndex)
            }
            if isTutorialPresented
            {
                TutorialView(isPresented: $isTutorialPresented)
            }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    ContentView()
}
