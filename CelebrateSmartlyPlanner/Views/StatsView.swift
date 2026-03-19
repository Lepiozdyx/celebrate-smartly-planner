
import SwiftUI
import SwiftData

struct StatsView: View
{
    @Query(sort: \EventData.date) private var events: [EventData]
    @State private var selectedEvent: EventData?
    @State private var isEventListShown: Bool = false
    
    var body: some View
    {
        ZStack(alignment: .top)
        {
            Color(.black).ignoresSafeArea()
            
            VStack
            {
                StatsHeader(
                    title: selectedEvent?.title ?? "Select Event",
                    isExpanded: isEventListShown,
                    toggleAction: { isEventListShown.toggle() }
                )
                if selectedEvent != nil
                {
                    ScrollView
                    {
                        VStack(spacing: 16)
                        {
                            StatsGuestsSection(
                                confirmed: confirmedGuests,
                                total: totalGuests,
                                family: guestCount(.Family),
                                friends: guestCount(.Friends),
                                colleagues: guestCount(.Colleagues)
                            )
                            StatsBudgetSection(
                                budgets: selectedEvent?.budgetItems ?? []
                            )
                        }
                        .padding(.top, 12)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 16)
                    }
                }
            }
            
            if isEventListShown
            {
                StatsEventDropdown(
                    events: events,
                    selectAction: { event in
                        selectedEvent = event
                        isEventListShown = false
                    }
                )
            }
        }
        .onAppear
        {
            if selectedEvent == nil
            {
                selectedEvent = events.first
            }
        }
    }
    
    private var totalGuests: Int
    {
        selectedEvent?.guests.reduce(0) { $0 + $1.amount } ?? 0
    }
    
    private var confirmedGuests: Int
    {
        selectedEvent?.guests.filter { $0.confirmationStatus == .Confirmed }.reduce(0) { $0 + $1.amount } ?? 0
    }
    
    private func guestCount(_ type: GuestType) -> Int
    {
        selectedEvent?.guests.filter { $0.type == type }.reduce(0) { $0 + $1.amount } ?? 0
    }
}

struct StatsHeader: View
{
    var title: String
    var isExpanded: Bool
    var toggleAction: () -> Void

    var body: some View
    {
        TabHeader()
            .overlay
            {
                VStack
                {
                    Spacer()
                    HStack(spacing: 8)
                    {
                        AppText(text: title,
                                fontSize: 20,
                                fontWeight: .bold,
                                color: .white,
                                alignment: .leading)
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .resizable()
                            .foregroundColor(.white)
                            .frame(width: 14, height: 7)
                        Spacer()
                    }
                }
                .padding(.bottom, 10)
                .padding(.leading, 16)
            }
            .onTapGesture
            {
                toggleAction()
            }
    }
}

struct StatsEventDropdown: View
{
    var events: [EventData]
    var selectAction: (EventData) -> Void

    var body: some View
    {
        VStack
        {
            Spacer().frame(height: 88)
            HStack
            {
                VStack(alignment: .leading, spacing: 22)
                {
                    ForEach(events)
                    { event in
                        AppText(text: event.title,
                                fontSize: 20,
                                fontWeight: .bold,
                                color: .white,
                                alignment: .leading)
                            .onTapGesture
                            {
                                selectAction(event)
                            }
                    }
                }
                .padding(.vertical, 18)
                .padding(.horizontal, 16)
                .background(Color(.uiGray))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                Spacer()
            }
            .padding(.leading, 16)
            Spacer()
        }
    }
}

struct StatsGuestsSection: View
{
    var confirmed: Int
    var total: Int
    var family: Int
    var friends: Int
    var colleagues: Int

    var body: some View
    {
        ZStack(alignment: .topLeading)
        {
            ItemBackground(strokeColor: .uiBlue)
            VStack(alignment: .leading, spacing: 16)
            {
                VStack(alignment: .leading, spacing: 8){
                    AppText(text: "Guests", fontSize: 20, fontWeight: .bold, color: .white, alignment: .leading)
                    AppText(text: "✅ \(confirmed) / \(total) confirmed",
                            fontSize: 16,
                            fontWeight: .regular,
                            color: .uiGreen,
                            alignment: .leading)
                }
                VStack(alignment: .leading, spacing: 8)
                {
                    AppText(text: "Family: \(family)", fontSize: 16, fontWeight: .regular, color: .uiBlue, alignment: .leading)
                    AppText(text: "Friends: \(friends)", fontSize: 16, fontWeight: .regular, color: .uiYellow, alignment: .leading)
                    AppText(text: "Colleagues: \(colleagues)", fontSize: 16, fontWeight: .regular, color: .uiRed, alignment: .leading)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct StatsBudgetSection: View
{
    var budgets: [BudgetData]

    var body: some View
    {
        ZStack(alignment: .topLeading)
        {
            ItemBackground(strokeColor: .uiBlue)
            VStack(alignment: .leading, spacing: 16)
            {
                VStack(alignment: .leading, spacing: 8)
                {
                    AppText(text: "Budget", fontSize: 20, fontWeight: .bold, color: .white, alignment: .leading)
                    AppText(text: "💰\(totalPaid.formatted()) / \(totalLimit.formatted())",
                            fontSize: 16,
                            fontWeight: .regular,
                            color: .uiYellow,
                            alignment: .leading)
                }

                VStack(alignment: .leading, spacing: 8)
                {
                    AppText(text: "Top expense:", fontSize: 16, fontWeight: .bold, color: .white, alignment: .leading)
                    if let top = topBudget
                    {
                        HStack
                        {
                            AppText(text: top.title,
                                    fontSize: 14,
                                    fontWeight: .regular,
                                    color: Utils.BudgetColorByID(top.colorID),
                                    alignment: .leading)
                            Spacer()
                            AppText(text: "Paid: \(top.paid.formatted())",
                                    fontSize: 14,
                                    fontWeight: .regular,
                                    color: .uiGreen,
                                    alignment: .trailing)
                        }
                    }
                }

                Divider()
                    .background(LinearGradient(
                        gradient: Gradient(colors: [Color.clear, Color.uiBlue, Color.clear]),
                        startPoint: .leading,
                        endPoint: .trailing
                    ))
                VStack(alignment: .leading, spacing: 16)
                {
                    ForEach(budgets)
                    { item in
                        VStack(alignment: .leading, spacing: 8)
                        {
                            AppText(text: item.title,
                                    fontSize: 18,
                                    fontWeight: .bold,
                                    color: Utils.BudgetColorByID(item.colorID),
                                    alignment: .leading)
                            HStack
                            {
                                AppText(text: "Limit: \(item.limit.formatted())",
                                        fontSize: 14,
                                        fontWeight: .regular,
                                        color: .uiYellow,
                                        alignment: .leading)
                                Spacer()
                                AppText(text: "Paid: \(item.paid.formatted())",
                                        fontSize: 14,
                                        fontWeight: .regular,
                                        color: .uiGreen,
                                        alignment: .trailing)
                            }
                        }
                    }
                }
                HStack
                {
                    Spacer()
                    BudgetChart(data: budgets)
                        .frame(width: 220, height: 220)
                    Spacer()
                }
            }
            .padding(12)
        }
    }

    private var totalLimit: Int
    {
        budgets.reduce(0) { $0 + $1.limit }
    }

    private var totalPaid: Int
    {
        budgets.reduce(0) { $0 + $1.paid }
    }

    private var topBudget: BudgetData?
    {
        budgets.max(by: { $0.limit < $1.limit })
    }
}

#Preview {
    StatsView()
        .modelContainer(for: EventData.self, inMemory: true)
}
