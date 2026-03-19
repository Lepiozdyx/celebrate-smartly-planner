
import SwiftUI
import SwiftData

struct EventsView: View {
    @Query(sort: \EventData.date) private var events: [EventData]
    @Environment(\.modelContext) private var modelContext
    @State private var editingEvent: EventData?
    @State private var isEventEditorPresented: Bool = false

    var body: some View {
        VStack(spacing: 0)
        {
            ZStack
            {
                VStack
                {
                    TabHeader()
                        .overlay{
                            VStack{
                                Spacer()
                                HStack{
                                    AppText(text: "Events", fontSize: 20, fontWeight: .bold, color: .white,  alignment: .leading)
                                    Spacer()
                                }
                            }
                            .padding(.bottom, 10)
                            .padding(.leading, 16)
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
                        ForEach(events)
                        { event in
                            if !event.isPast
                            {
                                EventItem(data: event)
                                {
                                    delete(event)
                                }
                                .frame(height: 90)
                                .onTapGesture
                                {
                                    openEditor(event: event)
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
                        ForEach(events)
                        { event in
                            if event.isPast
                            {
                                EventItem(data: event)
                                {
                                    delete(event)
                                }
                                .frame(height: 90)
                                .onTapGesture
                                {
                                    openEditor(event: event)
                                }
                            }
                        }
                    }
                    
                }
                .padding(.horizontal, 16)
                
                VStack
                {
                    Spacer()
                    HStack
                    {
                        Spacer()
                        Button(action: {
                            addEvent()
                        }) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.uiYellow)
                                .overlay{
                                    AppText(text: "+ New Event", fontSize: 20, fontWeight: .bold, color: .black, alignment: .center)
                                }
                        }
                        .frame(width: 170, height: 50)
                    }
                }
                .padding(.bottom, 16)
                .padding(.trailing, 20)
            }
                
                if isEventEditorPresented
                {
                    EventEditor(event: editingEvent, onDismiss: {
                        isEventEditorPresented = false
                    })
                    .ignoresSafeArea()
                }
            }
            
        }
    }
    
    func openEditor(event: EventData?)
    {
        self.editingEvent = event
        isEventEditorPresented = true
    }

    private func addEvent()
    {
        self.editingEvent = nil
        isEventEditorPresented = true
    }

    private func delete(_ event: EventData)
    {
        modelContext.delete(event)
        try? modelContext.save()
    }
}

#Preview {
    EventsView()
        .modelContainer(for: EventData.self, inMemory: true)
}
