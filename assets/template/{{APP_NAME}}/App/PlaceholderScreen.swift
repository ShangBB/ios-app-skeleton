import {{KIT_NAME}}
import SwiftUI

/// Where a route lands before its real screen exists. It lives in the assembly layer rather than in
/// `Features/` because it belongs to no feature slice.
struct PlaceholderScreen: View {
    var body: some View {
        VStack(spacing: AppSpacing.s3) {
            Image(systemName: "rectangle.dashed")
                .font(.system(size: AppFont.brandMarkSize, weight: .light))
                .foregroundStyle(AppColor.textSecondary)

            Text("placeholder.title")
                .font(AppFont.headline)
                .foregroundStyle(AppColor.textPrimary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.background)
    }
}
