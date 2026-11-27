import {{KIT_NAME}}
import SwiftUI

/// The root of the navigation stack. Deliberately empty until the first feature slice lands: it
/// exists so the app launches into something real rather than into a preview stub.
struct HomeScreen: View {
    var body: some View {
        VStack(spacing: AppSpacing.s3) {
            Image(systemName: "sparkles")
                .font(.system(size: AppFont.brandMarkSize * 2, weight: .ultraLight))
                .foregroundStyle(AppColor.brand)

            Text("home.title")
                .font(AppFont.title)
                .foregroundStyle(AppColor.textPrimary)

            Text("home.subtitle")
                .font(AppFont.callout)
                .foregroundStyle(AppColor.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppSpacing.pageInset)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.background)
    }
}

#Preview {
    HomeScreen()
}
