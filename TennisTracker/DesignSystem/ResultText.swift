import SwiftUI

// Text in the color of a win or a loss, e.g. the score of a match
struct ResultText: View {
    var text: String
    var isWin: Bool

    var body: some View {
        Text(text)
            .foregroundStyle(isWin ? AppColors.win : AppColors.loss)
    }
}

#Preview {
    VStack {
        ResultText(text: "6:4, 6:3", isWin: true)
        ResultText(text: "3:6, 4:6", isWin: false)
    }
}
