import SwiftUI
import AirDayCore

/// Alert rules — reachable from Settings (not a top-level tab).
struct AlertRulesView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showPaywall = false

    var body: some View {
        Group {
            if appState.isPro {
                List {
                    ForEach(appState.alertRules.indices, id: \.self) { index in
                        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.xs) {
                            Toggle(
                                appState.alertRules[index].name,
                                isOn: binding(\.enabled, at: index)
                            )
                            Stepper(
                                "When US AQI exceeds \(appState.alertRules[index].aqiThreshold)",
                                value: binding(\.aqiThreshold, at: index),
                                in: 50...300,
                                step: 5
                            )
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete { indexSet in
                        appState.alertRules.remove(atOffsets: indexSet)
                        appState.updateAlertRules(appState.alertRules)
                    }

                    if let aqi = appState.forecastCache?.snapshot.usAQI {
                        Section("Status") {
                            ForEach(appState.alertRules.filter(\.enabled), id: \.id) { rule in
                                let fired = AlertRuleLogic.shouldTrigger(rule: rule, currentAQI: aqi)
                                Label(
                                    fired ? "Would alert now (AQI \(aqi))" : "OK for now",
                                    systemImage: fired ? "exclamationmark.triangle.fill" : "checkmark.circle"
                                )
                                .foregroundStyle(fired ? AirDayTheme.caution : AirDayTheme.accent)
                            }
                        }
                    }
                }
            } else {
                ContentUnavailableView {
                    Label("Pro alert rules", systemImage: "bell.badge")
                } description: {
                    Text("Get notified when air quality crosses your threshold, e.g. AQI above 100.")
                } actions: {
                    Button("Upgrade to Pro") { showPaywall = true }
                        .buttonStyle(.borderedProminent)
                        .tint(AirDayTheme.accent)
                }
            }
        }
        .navigationTitle("Alert rules")
        .toolbar {
            if appState.isPro {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") {
                        appState.alertRules.append(AlertRule(name: "Custom rule", aqiThreshold: 100))
                        appState.updateAlertRules(appState.alertRules)
                    }
                }
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    private func binding<T>(_ keyPath: WritableKeyPath<AlertRule, T>, at index: Int) -> Binding<T> {
        Binding(
            get: { appState.alertRules[index][keyPath: keyPath] },
            set: { newValue in
                appState.alertRules[index][keyPath: keyPath] = newValue
                appState.updateAlertRules(appState.alertRules)
            }
        )
    }
}