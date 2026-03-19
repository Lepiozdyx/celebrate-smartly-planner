import SwiftUI

struct ChecklistView: View
{
    @Binding var isPresented: Bool
    @Binding var checklistItems: [ChecklistCategoryDraft]
    @State private var isCategorySheetShown: Bool = false

    var body: some View
    {
        ZStack
        {
            Color(.black)
            ScrollView
            {
                VStack(spacing: 16)
                {
                    Spacer().frame(height: 88)
                    ForEach($checklistItems) { $category in
                        ChecklistCategoryItem(data: $category, deleteCallback: {
                            checklistItems.removeAll { $0.id == category.id }
                        })
                    }
                }
                .padding(.horizontal, 16)
            }
            VStack
            {
                TabHeader()
                    .overlay{
                        VStack{
                            Spacer()
                            BackButton(title: "Checklist", action: {
                                isPresented = false
                            })
                        }
                        .padding(.bottom, 10)
                        .padding(.leading, 16)
                    }
                Spacer()
            }
            VStack{
                Spacer()
                Button(action: {
                    isCategorySheetShown = true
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
        }
        .ignoresSafeArea()
        .sheet(isPresented: $isCategorySheetShown)
        {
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
                            ForEach(ChecklistType.allCases.filter { $0 != .Null }, id: \.self) { type in
                                AppText(text: Utils.checklistTypeToString(type), fontSize: 24, fontWeight: .bold, color: .white, alignment: .center)
                                    .onTapGesture
                                    {
                                        checklistItems.append(ChecklistCategoryDraft(type: type))
                                        isCategorySheetShown = false
                                    }
                            }
                        }
                        Spacer()
                    }
                    .padding()
                )
                .ignoresSafeArea()
                .presentationDetents([.height(348)])
        }
    }
}

struct ChecklistCategoryItem: View
{
    @Binding var data: ChecklistCategoryDraft

    var deleteCallback: (() -> Void)?
    @State private var horizontalOffset: CGFloat = 0

    @State private var newItemTitle: String = ""

    private let revealWidth: CGFloat = 62

    @State private var isAddingItem: Bool = false
    @State private var isOpen: Bool = false

    @FocusState private var isItemFocused: Bool

    var body: some View
    {
        ZStack
        {
            HStack
            {
                Spacer()
                ZStack
                {
                    HStack()
                    {
                        Button()
                        {
                            deleteCallback?()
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
                    }
                }
                .frame(width: revealWidth)
            }

            ZStack
            {
                ItemBackground(strokeColor: .uiBlue)
                ZStack
                {
                    VStack(alignment: .leading, spacing: 16)
                    {
                        HStack
                        {
                            AppText(text: Utils.checklistTypeToString(data.type), fontSize: 20, fontWeight: .bold, color: .white, alignment: .leading)
                            Spacer()
                        }
                        ForEach($data.items) { $item in
                            ChecklistItem(data: $item, deleteCallback: {
                                data.items.removeAll { $0.id == item.id }
                            })
                        }
                        if isAddingItem
                        {
                            VStack(alignment: .leading, spacing: 8)
                            {
                                AppText(text: "Name", fontSize: 16, fontWeight: .bold, color: .white, alignment: .leading)

                                VStack(spacing: 4)
                                {
                                    TextField("Enter item name", text: $newItemTitle, prompt: Text("Enter a name").foregroundColor(.uiGrayLight).font(.system(size: 14)))
                                        .font(.system(size: 14))
                                        .foregroundStyle(Color.white)
                                        .focused($isItemFocused)

                                    Divider()
                                        .background(Color.uiGrayLight)
                                }
                            }
                        }
                    }
                    VStack
                    {
                        HStack
                        {
                            Spacer()
                            if isAddingItem
                            {
                                AppText(text: "Add", fontSize: 16, fontWeight: .bold, color: newItemTitle.isEmpty ? .uiGrayLight : .uiYellow, alignment: .trailing)
                                    .onTapGesture
                                    {
                                        guard !newItemTitle.isEmpty else { return }
                                        data.items.append(ChecklistItemDraft(title: newItemTitle))
                                        newItemTitle = ""
                                        isAddingItem = false
                                    }
                            }
                            else
                            {
                                AppText(text: "+ Add Item", fontSize: 16, fontWeight: .bold, color: .uiYellow, alignment: .trailing)
                                    .onTapGesture
                                    {
                                        isAddingItem = true
                                    }
                            }
                        }
                        Spacer()
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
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
        .onChange(of: isAddingItem) { newValue in
            if newValue { isItemFocused = true }
        }
    }
}

struct ChecklistItem: View
{
    @Binding var data: ChecklistItemDraft
    var deleteCallback: (() -> Void)?

    var body: some View
    {
        HStack(spacing: 8)
        {
            Circle()
                .stroke(data.isCompleted ? Color.clear : Color.uiYellow, lineWidth: 1)
                .fill(data.isCompleted ? Color.uiGreen : Color.clear)
                .frame(width: 17, height: 17)
                .onTapGesture
                {
                    data.isCompleted.toggle()
                }
            AppText(text: data.title, fontSize: 16, fontWeight: .regular, color: .white, alignment: .leading)
            Spacer()
            Button(action: {
                deleteCallback?()
            }) {
                Image(systemName: "trash")
                    .resizable()
                    .foregroundColor(.white)
                    .frame(width: 15, height: 15)
            }
        }
    }
}
