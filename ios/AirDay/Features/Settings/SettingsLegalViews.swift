import SwiftUI

enum SettingsLegalCopy {
    static let privacy = """
    Air Day stores your saved places, sensitivity profile, and cached forecasts on your device. Location is sent only to Open-Meteo to fetch weather and air quality. We do not sell your data.
    """

    static let disclaimer = """
    Air Day helps you decide whether outdoor activity may be comfortable based on public weather and air quality data. It is not medical advice and does not replace guidance from a healthcare professional. Always use your own judgment, especially if you have asthma or other health conditions.
    """
}

struct SettingsLegalTextView: View {
    let title: String
    let text: String

    var body: some View {
        ScrollView {
            Text(text)
                .padding(AirDayTheme.Spacing.md)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}