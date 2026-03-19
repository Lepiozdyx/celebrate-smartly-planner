import SwiftUI

struct GuestsView: View {

    @Binding var isPresented: Bool
    @Binding var guests: [GuestDraft]
    @State private var isGuestEditorPresented: Bool = false
    @State private var selectedGuest: GuestDraft?

    var body: some View {
        ZStack
        {
            Color(.black)
            VStack
            {
                TabHeader()
                    .overlay{
                        VStack{
                            Spacer()
                            ZStack
                            {
                                BackButton(title: "Guests", action: {
                                    isPresented = false
                                })
                                HStack{
                                    Spacer()
                                    AppText(text: "Confirmed: \(getConfirmed()) / \(getTotal())", fontSize: 16, fontWeight: .bold, color: .white, alignment: .trailing)
                                }
                            }
                        }
                        .padding(.bottom, 10)
                        .padding(.horizontal, 16)
                    }
                Spacer()
            }
            VStack
            {
                Spacer().frame(height: 88)
                ScrollView
                {
                    Spacer().frame(height: 16)
                    VStack(spacing: 12)
                    {
                        ForEach($guests)
                        { $guest in
                            GuestItem(data: $guest, openEditor: showEditor, deleteCallback: deleteGuest)
                                .frame(height: 70)
                                .onTapGesture
                                {
                                    if guest.confirmationStatus == .Invited
                                    {
                                        guest.confirmationStatus = .Confirmed
                                    }
                                    else if guest.confirmationStatus == .Confirmed
                                    {
                                        guest.confirmationStatus = .Declined
                                    }
                                    else
                                    {
                                        guest.confirmationStatus = .Invited
                                    }
                                }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                }
            }
            VStack
            {
                Spacer()
                Button(action: {
                    selectedGuest = nil
                    isGuestEditorPresented = true
                }) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.uiBlue)
                        .overlay(
                            AppText(text: "+ Add Guest", fontSize: 16, fontWeight: .bold, color: .white, alignment: .center)
                        )
                }
                .frame(width: 154, height: 46)
            }
            .padding(.bottom, 16)
            if isGuestEditorPresented
            {
                GuestsEditorView(isPresented: $isGuestEditorPresented, guest: selectedGuest, saveGuestCallback: saveGuest)
            }
        }
        .ignoresSafeArea()
    }

    func saveGuest(draft: GuestDraft) {
        if let index = guests.firstIndex(where: { $0.id == draft.id }) {
            guests[index] = draft
        } else {
            guests.append(draft)
        }
    }

    func getConfirmed() -> Int {
        guests.filter { $0.confirmationStatus == .Confirmed }.reduce(0) { $0 + $1.amount }
    }

    func getTotal() -> Int {
        guests.reduce(0) { $0 + $1.amount }
    }

    func deleteGuest(draft: GuestDraft) {
        guests.removeAll { $0.id == draft.id }
    }

    func showEditor(draft: GuestDraft?) {
        selectedGuest = draft
        isGuestEditorPresented = true
    }
}

struct GuestItem: View {
    @Binding var data: GuestDraft
    private let revealWidth: CGFloat = 120

    @State private var horizontalOffset: CGFloat = 0
    @State private var isOpen: Bool = false

    var openEditor: ((GuestDraft) -> Void)?
    var deleteCallback: ((GuestDraft) -> Void)?

    var body: some View {
        ZStack
        {
            HStack(spacing: 8)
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
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .frame(width: 50, height: 50)

                Button()
                {
                    openEditor?(data)
                } label: {
                    Color.uiYellow.overlay{
                        Image(systemName: "pencil")
                            .resizable()
                            .foregroundColor(.uiGray)
                            .frame(width: 25, height: 25)
                    }
                }
                .background(Color.uiYellow)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .frame(width: 50, height: 50)
            }
            ZStack
            {
                ItemBackground(strokeColor: .uiBlue)
                VStack(spacing: 8)
                {
                    HStack
                    {
                        AppText(text: data.title, fontSize: 16, fontWeight: .bold, color: .white, alignment: .leading)
                        Spacer()
                        AppText(text: "(\(data.amount))", fontSize: 16, fontWeight: .regular, color: .uiGreen, alignment: .trailing)
                    }
                    HStack
                    {
                        AppText(text: Utils.guestTypeToString(data.type), fontSize: 14, fontWeight: .regular, color: Utils.GuestTypeToColor(data.type), alignment: .leading)
                        Spacer()
                        AppText(text: Utils.ConfirmationStatusToString(data.confirmationStatus), fontSize: 14, fontWeight: .regular, color: Utils.ConfirmationStatusToColor(data.confirmationStatus), alignment: .trailing)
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

private enum GuestField { case name, quantity }

struct GuestsEditorView: View {
    @Binding var isPresented: Bool
    @State var guest: GuestDraft?
    var saveGuestCallback: ((GuestDraft) -> Void)?

    @State private var title: String = ""
    @State private var quantity: String = ""
    @State private var type: GuestType = .Null

    @FocusState private var focus: GuestField?

    @State private var isTypePickerPresented: Bool = false

    var body: some View {
        ZStack
        {
            Color(.black)
                .ignoresSafeArea()
                .onTapGesture { focus = nil }

            VStack(spacing: 0)
            {
                TabHeader()
                    .overlay{
                        VStack
                        {
                            Spacer()
                            BackButton(title: guest == nil ? "Add Guest" : "Edit Guest") {
                                isPresented = false
                            }
                        }
                        .padding(.bottom, 10)
                        .padding(.horizontal, 16)
                    }
                VStack(spacing: 16)
                {
                    VStack(alignment: .leading, spacing: 8)
                    {
                        AppText(text: "Name", fontSize: 20, fontWeight: .bold, color: .white, alignment: .leading)
                        VStack(spacing: 4)
                        {
                            TextField("Enter a name", text: $title, prompt: Text("Enter a name").foregroundColor(.uiGrayLight).font(.system(size: 16)))
                                .foregroundColor(.white)
                                .font(.system(size: 16))
                                .focused($focus, equals: .name)
                            Divider()
                                .background(Color.uiGrayLight)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8)
                    {
                        AppText(text: "Quantity", fontSize: 20, fontWeight: .bold, color: .white, alignment: .leading)
                        VStack(spacing: 4)
                        {
                            TextField("Enter a quantity", text: $quantity, prompt: Text("Enter a quantity").foregroundColor(.uiGrayLight).font(.system(size: 16)))
                                .foregroundColor(.white)
                                .font(.system(size: 16))
                                .keyboardType(.numberPad)
                                .focused($focus, equals: .quantity)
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

                    VStack(alignment: .leading, spacing: 8)
                    {
                        AppText(text: "Category", fontSize: 20, fontWeight: .bold, color: .white, alignment: .leading)
                        VStack(spacing: 4)
                        {
                            HStack
                            {
                                AppText(text: type == .Null ? "Choose" : Utils.guestTypeToString(type), fontSize: 16, fontWeight: .regular, color: type == .Null ? .uiGrayLight : .white, alignment: .leading)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .resizable()
                                    .foregroundColor(.white)
                                    .frame(width: 10, height: 5)
                            }
                            .onTapGesture
                            {
                                focus = nil
                                isTypePickerPresented = true
                            }
                            Divider()
                                .background(Color.uiGrayLight)
                        }
                    }
                    Spacer()
                    let saveEnabled = !title.isEmpty && !quantity.isEmpty && type != .Null
                    Button(action: {
                        guard saveEnabled else { return }
                        var draft = guest ?? GuestDraft()
                        draft.title = title
                        draft.amount = Int(quantity) ?? 1
                        draft.type = type
                        saveGuestCallback?(draft)
                        isPresented = false
                    }) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(saveEnabled ? Color.uiYellow : Color.uiGrayLight)
                            .overlay(
                                AppText(text: "Save", fontSize: 20, fontWeight: .bold, color: .black, alignment: .center)
                            )
                    }
                    .frame(width: 170, height: 46)
                }
                .padding(16)
            }
        }
        .onAppear
        {
            if let guest
            {
                title = guest.title
                quantity = String(guest.amount)
                type = guest.type
            }
            else
            {
                title = ""
                quantity = ""
                type = .Null
            }
        }
        .onChange(of: quantity) { newValue in
            let filtered = Utils.filterStringForNumbers(newValue)
            if filtered != newValue { quantity = filtered }
        }
        .sheet(isPresented: $isTypePickerPresented) {
            Rectangle()
                .fill(Color(.uiGray))
                .overlay(
                    VStack(spacing: 24)
                    {
                        Rectangle()
                            .frame(width: 48, height: 1)
                            .foregroundColor(.uiGrayLight)
                        VStack(spacing: 16)
                        {
                            ForEach(GuestType.allCases.filter { $0 != .Null }, id: \.self) { guestType in
                                AppText(text: Utils.guestTypeToString(guestType), fontSize: 24, fontWeight: .bold, color: .white, alignment: .center)
                                    .onTapGesture
                                    {
                                        type = guestType
                                        isTypePickerPresented = false
                                    }
                            }
                        }
                        Spacer()
                    }
                    .padding()
                )
                .ignoresSafeArea()
                .presentationDetents([.height(198)])
        }
    }
}
