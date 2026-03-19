//
//  Molecules.swift
//  Celebrate Smartly Planner
//
//  Created by User on 30.01.2026.
//

import Foundation
import SwiftUI

struct AppText: View
{
    var text: String
    var fontSize: CGFloat
    var fontWeight: Font.Weight
    var color: Color
    var alignment: TextAlignment
    var lineLimit: Int = 0

    var body: some View
    {
        Text(text)
            .font(.system(size: fontSize))
            .fontWeight(fontWeight)
            .foregroundColor(color)
            .multilineTextAlignment(alignment)
            .lineLimit(lineLimit)
    }
    
    
}

struct TabHeader: View
{
    var body: some View
    {
        Rectangle()
            .fill(Color(.uiGray))
            .frame(height: 88)
    }
}

struct NavBar: View
{
    @Binding var currentTabIndex: Int

    var body: some View
    {
        Rectangle()
            .fill(Color(.uiGray))
            .overlay{
                VStack
                {
                    HStack(spacing: 45)
                    {
                        Spacer()
                        NavButton(id: 0, title: "Events", imageName: "Events", currentTabIndex: $currentTabIndex)
                        .frame(width: 60)
                        NavButton(id: 1, title: "Calendar", imageName: "Calendar", currentTabIndex: $currentTabIndex)
                        .frame(width: 60)
                        NavButton(id: 2, title: "Stats", imageName: "Stats", currentTabIndex: $currentTabIndex)
                        .frame(width: 60)
                        Spacer()
                    }
                    Spacer()
                }
                .padding(.top, 12)
            }
            .frame(height: 83)
    }
}

struct NavButton: View
{
    @State var id: Int
    @State var title: String
    @State var imageName: String
    @Binding var currentTabIndex: Int

    var body: some View
    {
        VStack
        {
            Image(imageName)
                .resizable()
                .colorMultiply(currentTabIndex == id ? .uiBlue : .uiGrayLight)
                .frame(width: 30, height: 30)
                .onTapGesture
                {
                    currentTabIndex = id
                }
            Text(title)
                .font(.system(size: 13))
                .foregroundColor(currentTabIndex == id ? .uiYellow : .uiGrayLight)
                .lineLimit(1)
        }
    }
}

struct EventItem: View
{
    var data: EventData
    var onDelete: () -> Void
    @State private var horizontalOffset: CGFloat = 0
    @State private var isOpen: Bool = false

    private let revealWidth: CGFloat = 62

    private var borderColor: Color
    {
        data.isPast ? .uiRed : .uiBlue
    }

    private var dateColor: Color
    {
        data.isPast ? .uiRed : .uiYellow
    }

    private var formattedDate: String
    {
        Utils.dateFormatter.string(from: data.date)
    }

    private var guestsText: String
    {
        var guestsConfirmed: Int = 0
        var guestsTotal: Int = 0
        for guest in data.guests
        {
            guestsTotal += guest.amount
            if guest.confirmationStatus == .Confirmed
            {
                guestsConfirmed += guest.amount
            }
        }
        return "\(guestsConfirmed) / \(guestsTotal) confirmed"
    }

    private var budgetText: String
    {
        var budgetSpent: Int = 0
        var budgetTotal: Int = 0
        for item in data.budgetItems
        {
            budgetTotal += item.limit
            budgetSpent += item.paid
        }
        return "\(Utils.numberFormatter.string(from: NSNumber(value: budgetSpent)) ?? "\(budgetSpent)") / \(Utils.numberFormatter.string(from: NSNumber(value: budgetTotal)) ?? "\(budgetTotal)")"
    }

    var body: some View
    {
        ZStack
        {
            HStack
            {
                Spacer()
                ZStack
                {
                    Button(role: .destructive)
                    {
                        onDelete()
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 50, height: 50)
                    }
                    .background(Color.red)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .frame(width: revealWidth)
            }

            ItemBackground(strokeColor: borderColor)
                .overlay(
                    VStack(alignment: .leading, spacing: 12)
                    {
                        HStack
                        {
                            AppText(text: data.title, fontSize: 12, fontWeight: .semibold, color: .white, alignment: .leading)
                            Spacer()
                            AppText(text: formattedDate, fontSize: 12, fontWeight: .regular, color: dateColor, alignment: .trailing)
                        }

                        HStack
                        {
                            AppText(text: "Guests", fontSize: 12, fontWeight: .regular, color: .white, alignment: .leading)
                            Spacer()
                            HStack(spacing: 6)
                            {
                                Image(systemName: "checkmark.square.fill")
                                    .foregroundColor(.green)
                                AppText(text: guestsText, fontSize: 12, fontWeight: .regular, color: .green, alignment: .trailing)
                            }
                        }

                        HStack
                        {
                            AppText(text: "Budget", fontSize: 12, fontWeight: .regular, color: .white, alignment: .leading)
                            Spacer()
                            HStack(spacing: 6)
                            {
                                Image(systemName: "dollarsign.circle.fill")
                                    .foregroundColor(.yellow)
                                AppText(text: budgetText, fontSize: 12, fontWeight: .regular, color: .yellow, alignment: .trailing)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 12)
                )
                .offset(x: horizontalOffset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            if value.translation.width < 0
                            {
                                horizontalOffset = max(value.translation.width, -revealWidth)
                            }
                            else if isOpen
                            {
                                horizontalOffset = min(value.translation.width - revealWidth, 0)
                            }
                        }
                        .onEnded { value in
                            if value.translation.width <= -revealWidth * 0.5
                            {
                                horizontalOffset = -revealWidth
                                isOpen = true
                            }
                            else
                            {
                                horizontalOffset = 0
                                isOpen = false
                            }
                        }
                )
        }
    }
}

struct ItemBackground: View
{
    @State var strokeColor: Color
    var body: some View
    {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(.uiGray)
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(strokeColor, lineWidth: 1)
            )
    }
}

struct EventDatePicker: View
{
    @State private var currentMonth: Int
    @State private var currentYear: Int
    var pickDateCallback: (Date) -> Void

    init(date: Date? = nil, pickDateCallback: @escaping (Date) -> Void)
    {
        let calendar = Calendar.current
        let today = Date()
        let baseDate = date ?? today
        _currentMonth = State(initialValue: calendar.component(.month, from: baseDate))
        _currentYear = State(initialValue: calendar.component(.year, from: baseDate))
        self.pickDateCallback = pickDateCallback
    }

    var body: some View
    {
        CalendarMonthView(
            currentMonth: $currentMonth,
            currentYear: $currentYear,
            markedDates: [],
            onSelect: pickDateCallback
        )
    }
}

struct CalendarMonthView: View
{
    @Binding var currentMonth: Int
    @Binding var currentYear: Int
    var markedDates: [Date]
    var onSelect: ((Date) -> Void)?

    private let weekdaySymbols: [String] = ["m", "t", "w", "t", "f", "s", "s"]
    private let columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    private var markedSet: Set<Date>
    {
        Set(markedDates.map { Calendar.current.startOfDay(for: $0) })
    }

    var body: some View
    {
        VStack(spacing: 12)
        {
            header
            weekdayRow
            separator
            daysGrid
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(white: 0.12))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.uiBlue, lineWidth: 1)
        )
    }

    private var header: some View
    {
        HStack
        {
            AppText(text: headerTitle,
                    fontSize: 20,
                    fontWeight: .semibold,
                    color: .white,
                    alignment: .leading)
            Spacer()
            HStack(spacing: 28)
            {
                Button(action: { shiftMonth(by: -1) })
                {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.uiYellow)
                }
                .frame(width: 9, height: 18)
                Button(action: { shiftMonth(by: 1) })
                {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.uiYellow)
                }
                .frame(width: 9, height: 18)
            }
        }
    }

    private var weekdayRow: some View
    {
        LazyVGrid(columns: columns, spacing: 12)
        {
            ForEach(Array(weekdaySymbols.enumerated()), id: \.offset)
            { item in
                AppText(text: item.element,
                        fontSize: 16,
                        fontWeight: .semibold,
                        color: .white,
                        alignment: .center)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var separator: some View
    {
        Rectangle()
            .fill(Color(white: 0.3))
            .frame(height: 1)
    }

    private var daysGrid: some View
    {
        LazyVGrid(columns: columns, spacing: 14)
        {
            ForEach(makeDays())
            { item in
                CalendarDayCell(
                    day: item.day,
                    isCurrentMonth: item.isCurrentMonth,
                    isToday: item.isToday,
                    showsDot: item.hasEvent
                )
                .onTapGesture
                {
                    onSelect?(item.date)
                }
            }
        }
    }

    private var headerTitle: String
    {
        let calendar = Calendar.current
        var components = DateComponents()
        components.year = currentYear
        components.month = currentMonth
        let date = calendar.date(from: components) ?? Date()
        return CalendarMonthView.headerFormatter.string(from: date)
    }

    private func shiftMonth(by value: Int)
    {
        var month = currentMonth + value
        var year = currentYear

        if month < 1
        {
            month = 12
            year -= 1
        }
        else if month > 12
        {
            month = 1
            year += 1
        }

        currentMonth = month
        currentYear = year
    }

    private func makeDays() -> [CalendarDayItem]
    {
        let calendar = Calendar.current.mondayFirst
        let monthStart = calendar.startOfMonth(month: currentMonth, year: currentYear)
        let daysInMonth = calendar.range(of: .day, in: .month, for: monthStart)?.count ?? 30
        let firstWeekdayIndex = (calendar.component(.weekday, from: monthStart) - calendar.firstWeekday + 7) % 7
        let today = Date()

        var items: [CalendarDayItem] = []

        if let prevMonthDate = calendar.date(byAdding: .month, value: -1, to: monthStart),
           let prevCount = calendar.range(of: .day, in: .month, for: prevMonthDate)?.count
        {
            for i in 0..<firstWeekdayIndex
            {
                let day = prevCount - firstWeekdayIndex + 1 + i
                let date = calendar.date(bySetting: .day, value: day, of: prevMonthDate) ?? prevMonthDate
                items.append(makeItem(day: day, date: date, isCurrentMonth: false, today: today))
            }
        }

        for day in 1...daysInMonth
        {
            let date = calendar.date(bySetting: .day, value: day, of: monthStart) ?? monthStart
            items.append(makeItem(day: day, date: date, isCurrentMonth: true, today: today))
        }

        while items.count < 42
        {
            let nextIndex = items.count - (firstWeekdayIndex + daysInMonth) + 1
            if let nextMonthDate = calendar.date(byAdding: .month, value: 1, to: monthStart),
               let date = calendar.date(bySetting: .day, value: nextIndex, of: nextMonthDate)
            {
                items.append(makeItem(day: nextIndex, date: date, isCurrentMonth: false, today: today))
            }
            else
            {
                break
            }
        }

        return items
    }

    private func makeItem(day: Int, date: Date, isCurrentMonth: Bool, today: Date) -> CalendarDayItem
    {
        let isToday = Calendar.current.isDate(today, inSameDayAs: date)
        let hasEvent = markedSet.contains(Calendar.current.startOfDay(for: date))
        return CalendarDayItem(id: UUID(), day: day, date: date, isCurrentMonth: isCurrentMonth, isToday: isToday, hasEvent: hasEvent)
    }

    private struct CalendarDayItem: Identifiable
    {
        let id: UUID
        let day: Int
        let date: Date
        let isCurrentMonth: Bool
        let isToday: Bool
        let hasEvent: Bool
    }

    private static let headerFormatter: DateFormatter =
    {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        return formatter
    }()
}

private struct CalendarDayCell: View
{
    var day: Int
    var isCurrentMonth: Bool
    var isToday: Bool
    var showsDot: Bool

    var body: some View
    {
        let textColor: Color = isCurrentMonth ? (isToday ? .uiYellow : .white) : Color(white: 0.4)
        let underlineColor: Color = isToday ? .uiYellow : .clear

        return VStack(spacing: 4)
        {
            AppText(text: "\(day)",
                    fontSize: 16,
                    fontWeight: .regular,
                    color: textColor,
                    alignment: .center)
            Circle()
                .fill(showsDot ? Color.uiYellow : Color.clear)
                .frame(width: 6, height: 6)
            Rectangle()
                .fill(underlineColor)
                .frame(height: 1)
                .padding(.horizontal, 6)
        }
        .frame(maxWidth: .infinity)
    }
}

private extension Calendar
{
    var mondayFirst: Calendar
    {
        var calendar = self
        calendar.firstWeekday = 2
        return calendar
    }

    func startOfMonth(month: Int, year: Int) -> Date
    {
        let components = DateComponents(year: year, month: month)
        return date(from: components) ?? Date()
    }
}

struct BudgetChart<T: BudgetChartItem>: View
{
    var data: [T]

    var body: some View
    {
        GeometryReader
        { geometry in
            ZStack
            {
                ForEach(slices, id: \.index)
                { slice in
                    PieSlice(startAngle: slice.startAngle, endAngle: slice.endAngle)
                        .fill(slice.color)
                }
                Circle()
                    .stroke(Color.uiYellow, lineWidth: 2)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private var slices: [Slice]
    {
        let total = data.reduce(0) { $0 + max($1.limit, 0) }
        guard total > 0 else { return [] }

        var runningTotal = 0
        var result: [Slice] = []

        for (index, item) in data.enumerated()
        {
            let value = max(item.limit, 0)
            let startFraction = Double(runningTotal) / Double(total)
            runningTotal += value
            let endFraction = Double(runningTotal) / Double(total)

            let startAngle = Angle(degrees: -90 + startFraction * 360)
            let endAngle = Angle(degrees: -90 + endFraction * 360)

            result.append(
                Slice(
                    index: index,
                    startAngle: startAngle,
                    endAngle: endAngle,
                    color: Utils.BudgetColorByID(item.colorID)
                )
            )
        }

        return result
    }

    private struct Slice
    {
        let index: Int
        let startAngle: Angle
        let endAngle: Angle
        let color: Color
    }
}

private struct PieSlice: Shape
{
    var startAngle: Angle
    var endAngle: Angle

    func path(in rect: CGRect) -> Path
    {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2

        path.move(to: center)
        path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        path.closeSubpath()

        return path
    }
}

struct BackButton: View
{
    var title: String = "Back"
    var action: () -> Void

    var body: some View
    {
        Button(action: action)
        {
            HStack(spacing: 6)
            {
                Image(systemName: "chevron.left")
                    .resizable()
                    .foregroundColor(.white)
                    .frame(width: 7, height: 14)
                AppText(text: title, fontSize: 20, fontWeight: .bold, color: .white, alignment: .leading)
                Spacer()
            }
        }
    }
}

struct LoadingBar: View
{
    @State private var progress: CGFloat = 0
    var duration: Double = 3.0

    var body: some View
    {
        GeometryReader
        { geometry in
            ZStack(alignment: .leading)
            {
                RoundedRectangle(cornerRadius: geometry.size.height / 2, style: .continuous)
                    .fill(Color(white: 0.12))
                    .overlay(
                        RoundedRectangle(cornerRadius: geometry.size.height / 2, style: .continuous)
                            .stroke(Color.uiBlue, lineWidth: 2)
                    )

                RoundedRectangle(cornerRadius: geometry.size.height / 2, style: .continuous)
                    .fill(Color.uiYellow)
                    .frame(width: geometry.size.width * progress)
                    .overlay(
                        AppText(text: "Loading...",
                                fontSize: 16,
                                fontWeight: .bold,
                                color: .uiBlue,
                                alignment: .center)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    )
                    .mask(
                        RoundedRectangle(cornerRadius: geometry.size.height / 2, style: .continuous)
                    )
            }
        }
        .frame(height: 24)
        .onAppear
        {
            progress = 0
            withAnimation(.linear(duration: duration))
            {
                progress = 1
            }
        }
    }
}
