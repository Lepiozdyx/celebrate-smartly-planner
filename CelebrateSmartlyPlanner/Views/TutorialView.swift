import SwiftUI

struct TutorialView: View
{
    @Binding var isPresented: Bool
    @State private var currentIndex: Int = 0

    private let steps: [TutorialStep] =
    [
        TutorialStep(
            imageName: "tutorial_1",
            title: "Plan Your Event",
            body: "Choose one important day and build everything around it.\nFrom the first idea to the final moment keep your plans clear, structured, and always at hand.\n\nNo rush. No missed details. Just calm preparation for something that truly matters."
        ),
        TutorialStep(
            imageName: "tutorial_2",
            title: "Stay Organized",
            body: "Break a big celebration into simple, manageable steps.\nTrack invitations, venue, food, music, and every small detail along the way.\nSee what’s done, what’s in progress, and what still needs attention - all in one place."
        ),
        TutorialStep(
            imageName: "tutorial_3",
            title: "Balance Everything",
            body: "Know who’s coming and how your budget is shaping up.\nTrack confirmations, manage spending by categories, and stay within your limits.\n\nEnjoy the confidence of having everything balanced - guests, costs, and peace of mind."
        )
    ]

    var body: some View
    {
        let step = steps[currentIndex]

        GeometryReader
        { geometry in
            let side = min(geometry.size.width, geometry.size.height)
            ZStack
            {
                Color.black
                VStack(spacing: 16)
                {
                    Image(step.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: side, height: side)
                        .clipped()
                        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 0,
                                                          bottomLeadingRadius: 40,
                                                          bottomTrailingRadius: 40,
                                                          topTrailingRadius: 0))

                    VStack(spacing: 8)
                    {
                        AppText(text: step.title, fontSize: 32, fontWeight: .bold, color: .white, alignment: .center)
                        Text(step.body)
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                    }
                    Spacer()
                }
                VStack
                {
                    Spacer()
                    Button(action: advance)
                    {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.uiYellow)
                            .overlay(
                                AppText(text: isLastStep ? "Get Started" : "Next",
                                        fontSize: 32,
                                        fontWeight: .bold,
                                        color: .black,
                                        alignment: .center)
                            )
                    }
                    .frame(width: 276, height: 76)
                }
                .padding(.bottom, 30)
            }
        }
        .ignoresSafeArea()
    }

    private var isLastStep: Bool
    {
        currentIndex == steps.count - 1
    }

    private func advance()
    {
        if isLastStep
        {
            isPresented = false
        }
        else
        {
            currentIndex += 1
        }
    }
}

private struct TutorialStep
{
    let imageName: String
    let title: String
    let body: String
}
