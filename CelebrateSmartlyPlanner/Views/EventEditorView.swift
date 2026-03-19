import SwiftUI
import SwiftData

struct EventEditor: View
{
    @Environment(\.modelContext) private var modelContext

    var event: EventData?
    var onDismiss: () -> Void

    @State private var title: String = ""
    @State private var date: Date?

    @State private var checklist: [ChecklistCategoryDraft] = []
    @State private var guests: [GuestDraft] = []
    @State private var budgetItems: [BudgetDraft] = []

    @State private var isDatePickerPresented: Bool = false
    @State private var isChecklistShown: Bool = false
    @State private var isGuestsShown: Bool = false
    @State private var isBudgetShown: Bool = false

    @FocusState private var isTitleFocused: Bool

    var body: some View
    {
        ZStack
        {
            Color(.black)
            VStack(spacing: 0)
            {
                TabHeader()
                    .overlay{
                        VStack{
                            Spacer()
                            HStack{
                                AppText(text: event == nil ? "Create Event" : "Edit Event", fontSize: 20, fontWeight: .bold, color: .white, alignment: .center)
                                Spacer()
                            }
                        }
                        .padding(.bottom, 10)
                        .padding(.leading, 16)
                    }
                VStack(spacing: 16)
                {
                    VStack(spacing: 8)
                    {
                        HStack
                        {
                            AppText(text: "Event Name", fontSize: 20, fontWeight: .bold, color: .white, alignment: .leading)
                            Spacer()
                        }
                        VStack(spacing: 4)
                        {
                            TextField("Enter a name", text: $title, prompt: Text("Enter a name").foregroundColor(.uiGrayLight).font(.system(size: 14)))
                                .font(.system(size: 14))
                                .foregroundStyle(Color.white)
                                .focused($isTitleFocused)

                            Divider()
                                .background(Color.uiGrayLight)
                        }
                    }
                    VStack(spacing: 8)
                    {
                        HStack
                        {
                            AppText(text: "Date", fontSize: 20, fontWeight: .bold, color: .white, alignment: .leading)
                            Spacer()
                        }
                        VStack(spacing: 4)
                        {
                            HStack
                            {
                                AppText(text: date == nil ? "Select a date" : Utils.dateFormatter.string(from: date!), fontSize: 14, fontWeight: .regular, color: date == nil ? .uiGrayLight : .white, alignment: .leading)
                                Spacer()
                                Image(systemName: "calendar")
                                    .resizable()
                                    .foregroundColor(.uiYellow)
                                    .frame(width: 18, height: 20)
                            }
                            Divider()
                                .background(Color.uiGrayLight)
                        }
                    }
                    .onTapGesture
                    {
                        isTitleFocused = false
                        isDatePickerPresented = true
                    }
                    HStack(spacing: 12)
                    {
                        Button(action: {
                            isTitleFocused = false
                            isChecklistShown = true
                        }) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.uiBlue)
                                .overlay{
                                    AppText(text: "Checklist", fontSize: 16, fontWeight: .bold, color: .white, alignment: .center)
                                }
                        }
                        .frame(width: 139, height: 46)
                        Button(action: {
                            isTitleFocused = false
                            isGuestsShown = true
                        }) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.uiBlue)
                                .overlay{
                                    AppText(text: "Guests", fontSize: 16, fontWeight: .bold, color: .white, alignment: .center)
                                }
                        }
                        .frame(width: 139, height: 46)
                    }
                    Button(action: {
                        isTitleFocused = false
                        isBudgetShown = true
                    }) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.uiBlue)
                            .overlay{
                                AppText(text: "Budget", fontSize: 16, fontWeight: .bold, color: .white, alignment: .center)
                            }
                    }
                    .frame(width: 139, height: 46)
                    Spacer()
                    let saveEnabled = !title.isEmpty && date != nil
                    Button(action: {
                        guard saveEnabled, let selectedDate = date else { return }
                        save(date: selectedDate)
                    }) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(!saveEnabled ? Color.uiGrayLight : Color.uiYellow)
                            .overlay{
                                AppText(text: "Done", fontSize: 20, fontWeight: .bold, color: .black, alignment: .center)
                            }
                    }
                    .frame(width: 170, height: 50)
                }
                .padding(16)
            }

            if isChecklistShown
            {
                ChecklistView(isPresented: $isChecklistShown, checklistItems: $checklist)
            }

            if isGuestsShown
            {
                GuestsView(isPresented: $isGuestsShown, guests: $guests)
            }

            if isBudgetShown
            {
                BudgetView(isPresented: $isBudgetShown, budgets: $budgetItems)
            }

            if isDatePickerPresented
            {
                DatePickerOverlay(date: date ?? Date())
                {
                    selectedDate in
                    date = selectedDate
                    isDatePickerPresented = false
                }
            }
        }
        .ignoresSafeArea()
        .onTapGesture { isTitleFocused = false }
        .onAppear
        {
            if let event
            {
                title = event.title
                date = event.date
                checklist = event.checklistCategories.map { ChecklistCategoryDraft.from($0) }
                guests = event.guests.map { GuestDraft.from($0) }
                budgetItems = event.budgetItems.map { BudgetDraft.from($0) }
            }
            else
            {
                title = ""
                date = nil
                checklist = []
                guests = []
                budgetItems = []
            }
        }
    }

    // MARK: - Persistence

    private func save(date: Date)
    {
        if let existing = event
        {
            existing.title = title
            existing.date = date
            reconcileGuests(for: existing)
            reconcileBudget(for: existing)
            reconcileChecklist(for: existing)
        }
        else
        {
            let newEvent = EventData(title: title, date: date)
            modelContext.insert(newEvent)
            insertGuests(into: newEvent)
            insertBudget(into: newEvent)
            insertChecklist(into: newEvent)
        }
        try? modelContext.save()
        onDismiss()
    }

    // MARK: Insert helpers (new event)

    private func insertGuests(into event: EventData)
    {
        for draft in guests
        {
            let model = GuestData(title: draft.title, amount: draft.amount, type: draft.type, confirmationStatus: draft.confirmationStatus)
            modelContext.insert(model)
            event.guests.append(model)
        }
    }

    private func insertBudget(into event: EventData)
    {
        for draft in budgetItems
        {
            let model = BudgetData(title: draft.title, limit: draft.limit, paid: draft.paid, colorID: draft.colorID)
            modelContext.insert(model)
            event.budgetItems.append(model)
        }
    }

    private func insertChecklist(into event: EventData)
    {
        for catDraft in checklist
        {
            let catModel = ChecklistCategoryData(type: catDraft.type)
            modelContext.insert(catModel)
            for itemDraft in catDraft.items
            {
                let itemModel = ChecklistItemData(title: itemDraft.title, isCompleted: itemDraft.isCompleted)
                modelContext.insert(itemModel)
                catModel.items.append(itemModel)
            }
            event.checklistCategories.append(catModel)
        }
    }

    // MARK: Reconcile helpers (existing event)

    private func reconcileGuests(for event: EventData)
    {
        let draftIDs = Set(guests.compactMap { $0.modelID })
        for model in event.guests where !draftIDs.contains(model.persistentModelID)
        {
            modelContext.delete(model)
        }
        for draft in guests
        {
            if let mid = draft.modelID,
               let existing = event.guests.first(where: { $0.persistentModelID == mid })
            {
                draft.apply(to: existing)
            }
            else
            {
                let model = GuestData(title: draft.title, amount: draft.amount, type: draft.type, confirmationStatus: draft.confirmationStatus)
                modelContext.insert(model)
                event.guests.append(model)
            }
        }
    }

    private func reconcileBudget(for event: EventData)
    {
        let draftIDs = Set(budgetItems.compactMap { $0.modelID })
        for model in event.budgetItems where !draftIDs.contains(model.persistentModelID)
        {
            modelContext.delete(model)
        }
        for draft in budgetItems
        {
            if let mid = draft.modelID,
               let existing = event.budgetItems.first(where: { $0.persistentModelID == mid })
            {
                draft.apply(to: existing)
            }
            else
            {
                let model = BudgetData(title: draft.title, limit: draft.limit, paid: draft.paid, colorID: draft.colorID)
                modelContext.insert(model)
                event.budgetItems.append(model)
            }
        }
    }

    private func reconcileChecklist(for event: EventData)
    {
        let draftIDs = Set(checklist.compactMap { $0.modelID })
        for model in event.checklistCategories where !draftIDs.contains(model.persistentModelID)
        {
            modelContext.delete(model)
        }
        for catDraft in checklist
        {
            if let mid = catDraft.modelID,
               let catModel = event.checklistCategories.first(where: { $0.persistentModelID == mid })
            {
                reconcileChecklistItems(draft: catDraft, model: catModel)
            }
            else
            {
                let catModel = ChecklistCategoryData(type: catDraft.type)
                modelContext.insert(catModel)
                for itemDraft in catDraft.items
                {
                    let itemModel = ChecklistItemData(title: itemDraft.title, isCompleted: itemDraft.isCompleted)
                    modelContext.insert(itemModel)
                    catModel.items.append(itemModel)
                }
                event.checklistCategories.append(catModel)
            }
        }
    }

    private func reconcileChecklistItems(draft: ChecklistCategoryDraft, model: ChecklistCategoryData)
    {
        let draftIDs = Set(draft.items.compactMap { $0.modelID })
        for item in model.items where !draftIDs.contains(item.persistentModelID)
        {
            modelContext.delete(item)
        }
        for itemDraft in draft.items
        {
            if let mid = itemDraft.modelID,
               let existing = model.items.first(where: { $0.persistentModelID == mid })
            {
                itemDraft.apply(to: existing)
            }
            else
            {
                let itemModel = ChecklistItemData(title: itemDraft.title, isCompleted: itemDraft.isCompleted)
                modelContext.insert(itemModel)
                model.items.append(itemModel)
            }
        }
    }
}

struct DatePickerOverlay: View
{
    @State var date: Date
    @State var selectCallback: ((Date) -> Void)?

    var body: some View
    {
        ZStack
        {
            Color.black.opacity(0.5)
            EventDatePicker(date: date)
            {
                selectedDate in
                selectCallback?(selectedDate)
            }
                .frame(width: 350, height: 254)
        }
        .ignoresSafeArea()
    }
}
