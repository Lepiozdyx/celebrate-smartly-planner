//
//  CalendarViev.swift
//  Celebrate Smartly Planner
//
//  Created by User on 02.02.2026.
//

import SwiftUI

struct CalendarView: View
{
    var events: [EventData]
    @State private var currentMonth: Int
    @State private var currentYear: Int

    init(events: [EventData])
    {
        self.events = events
        let calendar = Calendar.current
        let today = Date()
        _currentMonth = State(initialValue: calendar.component(.month, from: today))
        _currentYear = State(initialValue: calendar.component(.year, from: today))
    }

    var body: some View
    {
        ZStack
        {
            Color(.black)
            VStack(spacing: 0)
            {
                TabHeader()
                    .overlay
                    {
                        VStack
                        {
                            Spacer()
                            HStack
                            {
                                AppText(text: "Calendar", fontSize: 20, fontWeight: .bold, color: .white, alignment: .leading)
                                Spacer()
                            }
                        }
                        .padding(.bottom, 10)
                        .padding(.leading, 16)
                    }

                ScrollView
                {
                    VStack(spacing: 16)
                    {
                        CalendarMonthView(
                            currentMonth: $currentMonth,
                            currentYear: $currentYear,
                            markedDates: events.map { $0.date },
                            onSelect: nil
                        )

                        VStack(alignment: .leading, spacing: 12)
                        {
                            AppText(text: "Upcoming events:", fontSize: 18, fontWeight: .bold, color: .white, alignment: .leading)
                            ForEach(upcomingEvents)
                            { event in
                                HStack
                                {
                                    AppText(text: event.title, fontSize: 16, fontWeight: .bold, color: .white, alignment: .leading)
                                    Spacer()
                                    AppText(text: Utils.dateFormatter.string(from: event.date), fontSize: 16, fontWeight: .regular, color: .uiYellow, alignment: .trailing)
                                }
                            }
                        }
                    }
                    .padding(.top, 12)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                }
            }
        }
        .ignoresSafeArea()
    }

    private var upcomingEvents: [EventData]
    {
        let today = Calendar.current.startOfDay(for: Date())
        return events
            .filter { $0.date >= today }
            .sorted(by: { $0.date < $1.date })
            .prefix(3)
            .map { $0 }
    }
}

#Preview {
    CalendarView(events: [])
}
