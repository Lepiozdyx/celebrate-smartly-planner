import SwiftUI

struct LoadingView: View
{
    var topImageName: String = "icon"
    var bottomImageName: String = "moto"
    var textureImageName: String = "texture"
    var textureSize: CGSize = CGSize(width: 390, height: 210)

    var body: some View
    {
        ZStack
        {
            Image("texture")
                .resizable()
                .ignoresSafeArea()
            VStack(spacing: 0)
            {
                Image(topImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 274, height: 274)

                Image(bottomImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 390, height: 210)

                LoadingBar()
                    .frame(width: 354, height: 28)
            }
            .padding(16)
        }
        .ignoresSafeArea()
    }
}
