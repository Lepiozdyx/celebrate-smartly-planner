import SwiftUI

struct BudgetView: View {
    @Binding var isPresented: Bool
    @Binding var budgets: [BudgetDraft]
    @State private var isBudgetEditorPresented: Bool = false
    @State private var editingBudget: BudgetDraft?

    var body: some View {
        ZStack
        {
            Color.black
            if budgets.count > 0
            {
                VStack(spacing: 16)
                {
                    Spacer().frame(height: 88)
                    ScrollView
                    {
                        Spacer().frame(height: 16)
                        VStack(spacing: 16)
                        {
                            ForEach(budgets) { budget in
                                BudgetItem(data: budget, deleteCallback: deleteBudget)
                                    .frame(height: 68)
                                    .onTapGesture {
                                        editingBudget = budget
                                        isBudgetEditorPresented = true
                                    }
                            }
                        }

                        Divider()
                            .overlay{
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.clear, Color.uiRed, Color.clear]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            }

                        BudgetChart(data: budgets)
                            .frame(width: 220, height: 220)
                            .padding(10)
                    }
                }
            }
            VStack(spacing: 16)
            {
                TabHeader()
                    .overlay{
                        VStack{
                            Spacer()
                            ZStack
                            {
                                HStack{
                                    BackButton(title: "Budget") {
                                        isPresented = false
                                    }
                                    Spacer()
                                }
                                HStack
                                {
                                    Spacer()
                                    AppText(text: "💰 \(getTotalPaid().formatted()) / \(getTotalLimit().formatted())", fontSize: 16, fontWeight: .bold, color: .white, alignment: .trailing)
                                }
                            }
                        }
                        .padding(.bottom, 10)
                        .padding(.leading, 16)
                    }
                Spacer()
            }

            VStack
            {
               Spacer()
               Button(action: {
                   editingBudget = nil
                   isBudgetEditorPresented = true
               }) {
                   RoundedRectangle(cornerRadius: 12)
                       .fill(Color.uiBlue)
                       .overlay{
                           AppText(text: "+ Add Category", fontSize: 16, fontWeight: .bold, color: .white, alignment: .center)
                       }
               }
                .frame(width: 154, height: 46)
            }
            .padding(.bottom, 16)

            if isBudgetEditorPresented {
                BudgetEditorView(
                    isPresented: $isBudgetEditorPresented,
                    budget: editingBudget,
                    saveCallback: { draft in
                        saveBudget(draft: draft)
                    }
                )
            }
        }
    }

    func getTotalLimit() -> Int {
        budgets.reduce(0) { $0 + $1.limit }
    }

    func getTotalPaid() -> Int {
        budgets.reduce(0) { $0 + $1.paid }
    }

    func saveBudget(draft: BudgetDraft) {
        if let index = budgets.firstIndex(where: { $0.id == draft.id }) {
            budgets[index] = draft
        } else {
            budgets.append(draft)
        }
    }

    func deleteBudget(draft: BudgetDraft) {
        budgets.removeAll { $0.id == draft.id }
    }
}

struct BudgetItem: View {
    var data: BudgetDraft
    var deleteCallback: ((BudgetDraft) -> Void)?

    @State private var horizontalOffset: CGFloat = 0
    private let revealWidth: CGFloat = 62
    @State private var isOpen: Bool = false

    var body: some View {
        ZStack
        {
            HStack()
            {
                Spacer()
                Button()
                {
                    deleteCallback?(data)
                } label: {
                    Color.uiRed.overlay{
                        Image(systemName: "trash")
                            .resizable()
                            .foregroundColor(.white)
                            .frame(width: 25, height: 25)
                    }
                }
                .frame(width: 50, height: 50)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            ZStack
            {
                ItemBackground(strokeColor: .uiBlue)
                VStack(spacing: 8)
                {
                    HStack
                    {
                        AppText(text: data.title, fontSize: 16, fontWeight: .bold, color: Utils.BudgetColorByID(data.colorID), alignment: .leading)
                        Spacer()
                    }
                    HStack
                    {
                        AppText(text: "Limit: \(data.limit.formatted())", fontSize: 14, fontWeight: .regular, color: .uiYellow, alignment: .leading)
                        Spacer()
                        AppText(text: "Paid: \(data.paid.formatted())", fontSize: 14, fontWeight: .regular, color: .uiGreen, alignment: .trailing)
                    }
                }
                .padding(12)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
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

private enum BudgetField { case name, limit, paid }

struct BudgetEditorView: View {
    @Binding var isPresented: Bool

    @State private var title: String = ""
    @State private var limit: String = ""
    @State private var paid: String = ""
    @State private var colorID: Int = 0

    var budget: BudgetDraft?
    var saveCallback: ((BudgetDraft) -> Void)?

    @FocusState private var focus: BudgetField?

    var body: some View {
        ZStack
        {
            Color.black
                .ignoresSafeArea()
                .onTapGesture { focus = nil }

            VStack(spacing: 16)
            {
                TabHeader()
                    .overlay{
                        VStack{
                            Spacer()
                            HStack{
                                BackButton(title: budget == nil ? "New Category" : "Edit Category") {
                                    isPresented = false
                                }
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
                            AppText(text: "Name", fontSize: 20, fontWeight: .bold, color: .white, alignment: .leading)
                            Spacer()
                        }
                        VStack(spacing: 4)
                        {
                            TextField("Enter title", text: $title, prompt: Text("Enter title").foregroundColor(.uiGrayLight).font(.system(size: 14)))
                                .font(.system(size: 14))
                                .foregroundStyle(Color.white)
                                .focused($focus, equals: .name)
                            Divider()
                                .background(Color.uiGrayLight)
                        }
                    }

                    VStack(spacing: 8)
                    {
                        HStack
                        {
                            AppText(text: "Limit", fontSize: 20, fontWeight: .bold, color: .white, alignment: .leading)
                            Spacer()
                        }
                        VStack(spacing: 4)
                        {
                            TextField("Enter a limit", text: $limit, prompt: Text("Enter a limit").foregroundColor(.uiGrayLight).font(.system(size: 14)))
                                .font(.system(size: 14))
                                .foregroundStyle(Color.white)
                                .keyboardType(.numberPad)
                                .focused($focus, equals: .limit)
                                .toolbar {
                                    ToolbarItemGroup(placement: .keyboard) {
                                        Spacer()
                                        Button("Done") { focus = nil }
                                    }
                                }
                            Divider()
                                .background(Color.uiGrayLight)
                        }
                    }
                    .onChange(of: limit) { newValue in
                        let filtered = Utils.filterStringForNumbers(newValue)
                        if filtered != newValue { limit = filtered }
                    }

                    VStack(spacing: 8)
                    {
                        HStack
                        {
                            AppText(text: "Paid", fontSize: 20, fontWeight: .bold, color: .white, alignment: .leading)
                            Spacer()
                        }
                        VStack(spacing: 4)
                        {
                            TextField("Paid amount", text: $paid, prompt: Text("Paid amount").foregroundColor(.uiGrayLight).font(.system(size: 14)))
                                .font(.system(size: 14))
                                .foregroundStyle(Color.white)
                                .keyboardType(.numberPad)
                                .focused($focus, equals: .paid)
                            Divider()
                                .background(Color.uiGrayLight)
                        }
                    }
                    .onChange(of: paid) { newValue in
                        let filtered = Utils.filterStringForNumbers(newValue)
                        if filtered != newValue { paid = filtered }
                    }

                    ZStack
                    {
                        ItemBackground(strokeColor: .uiBlue)
                        VStack(spacing: 6)
                        {
                            HStack(spacing: 6)
                            {
                                ForEach(0..<6, id: \.self) { index in
                                    Circle()
                                        .fill(Color(Utils.BudgetColorByID(index)))
                                        .frame(width: 50, height: 50)
                                        .overlay(
                                            Circle()
                                                .stroke(colorID == index ? Color.uiYellow : Color.clear, lineWidth: 2)
                                        )
                                        .onTapGesture {
                                            colorID = index
                                        }
                                }
                            }
                            HStack(spacing: 6)
                            {
                                ForEach(6..<12, id: \.self) { index in
                                    Circle()
                                        .fill(Color(Utils.BudgetColorByID(index)))
                                        .frame(width: 50, height: 50)
                                        .overlay(
                                            Circle()
                                                .stroke(colorID == index ? Color.uiYellow : Color.clear, lineWidth: 2)
                                        )
                                        .onTapGesture {
                                            colorID = index
                                        }
                                }
                            }
                        }
                        .padding(12)
                    }
                    .frame(height: 130)

                    Spacer()

                    let saveEnabled = !title.isEmpty && !limit.isEmpty && !paid.isEmpty
                    Button(action: {
                        guard saveEnabled else { return }
                        var draft = budget ?? BudgetDraft()
                        draft.title = title
                        draft.limit = Int(limit) ?? 0
                        draft.paid = Int(paid) ?? 0
                        draft.colorID = colorID
                        saveCallback?(draft)
                        isPresented = false
                    }) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(saveEnabled ? Color.uiYellow : Color.uiGrayLight)
                            .frame(height: 46)
                            .overlay{
                                AppText(text: "Save", fontSize: 16, fontWeight: .bold, color: .uiGray, alignment: .center)
                            }
                    }
                    .frame(width: 170, height: 50)
                }
                .padding(16)
            }
        }
        .onAppear {
            if let budget {
                title = budget.title
                limit = String(budget.limit)
                paid = String(budget.paid)
                colorID = budget.colorID
            } else {
                title = ""
                limit = ""
                paid = ""
                colorID = 0
            }
        }
    }
}
