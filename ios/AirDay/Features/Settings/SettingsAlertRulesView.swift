import SwiftUI
import AirDayCore

struct SettingsAlertRulesView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showPaywall = false
    @State private var expandedRuleID: UUID?
    @State private var saveTick = 0

    var body: some View {
        Group {
            if appState.isPro {
                proEditor
            } else {
                lockedState
            }
        }
        .navigationTitle("Alert rules")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    private var lockedState: some View {
        ContentUnavailableView {
            Label("Pro alert rules", systemImage: "bell.badge")
        } description: {
            Text("Get notified when air quality crosses your threshold.")
        } actions: {
            Button("Upgrade to Pro") { showPaywall = true }
                .buttonStyle(.borderedProminent)
                .tint(AirDayTheme.accent)
                .frame(minHeight: AirDayDesign.Layout.primaryCTAHeight)
        }
    }

    private var proEditor: some View {
        List {
            Section {
                Text("Choose a rule to tune it. Alerts run on device when you refresh Today.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .listRowBackground(Color.clear)
            }

            Section {
                ForEach(appState.alertRules.indices, id: \.self) { index in
                    ruleCard(at: index)
                }
                .onDelete(perform: deleteRules)
            }

            if let aqi = appState.forecastCache?.snapshot.usAQI {
                Section {
                    statusSection(aqi: aqi)
                }
                .listRowBackground(Color.clear)
                .opacity(0.8)
            }
        }
        .listStyle(.insetGrouped)
        .safeAreaInset(edge: .bottom) {
            Button {
                addRule()
            } label: {
                Text("Add alert rule")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: AirDayDesign.Layout.primaryCTAHeight)
            }
            .buttonStyle(.borderedProminent)
            .tint(AirDayTheme.accent)
            .padding(.horizontal, AirDayTheme.Spacing.md)
            .padding(.vertical, AirDayTheme.Spacing.sm)
            .background(.ultraThinMaterial)
            .successPulse(trigger: saveTick)
        }
    }

    private func ruleCard(at index: Int) -> some View {
        let rule = appState.alertRules[index]
        let expanded = expandedRuleID == rule.id

        return VStack(alignment: .leading, spacing: AirDayTheme.Spacing.sm) {
            Button {
                withAnimation(AirDayDesign.Motion.preferred(AirDayDesign.Motion.snappy)) {
                    expandedRuleID = expanded ? nil : rule.id
                }
                AirDayHaptics.selection()
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(rule.name)
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Text(expanded ? "Tap to collapse" : "AQI above \(rule.aqiThreshold)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Toggle("", isOn: binding(\.enabled, at: index))
                        .labelsHidden()
                    Image(systemName: "chevron.down")
                        .rotationEffect(.degrees(expanded ? 180 : 0))
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.tertiary)
                }
                .frame(minHeight: AirDayDesign.Layout.minTapTarget)
            }
            .buttonStyle(.plain)

            if expanded {
                Stepper(
                    "Notify when AQI exceeds \(rule.aqiThreshold)",
                    value: binding(\.aqiThreshold, at: index),
                    in: 50...300,
                    step: 5
                )
                .font(.subheadline)
                .transition(.opacity.combined(with: .move(edge: .top)))

                TextField(
                    "Rule name",
                    text: binding(\.name, at: index)
                )
                .textFieldStyle(.roundedBorder)
            }
        }
        .padding(AirDayTheme.Spacing.sm)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
    }

    private func statusSection(aqi: Int) -> some View {
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.xs) {
            Text("Preview")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
            ForEach(appState.alertRules.filter(\.enabled), id: \.id) { rule in
                let fired = AlertRuleLogic.shouldTrigger(rule: rule, currentAQI: aqi)
                Label(
                    fired ? "Would alert now (AQI \(aqi))" : "OK for now",
                    systemImage: fired ? "exclamationmark.triangle.fill" : "checkmark.circle"
                )
                .font(.footnote)
                .foregroundStyle(fired ? AirDayTheme.caution : AirDayTheme.accent)
            }
        }
        .padding(AirDayTheme.Spacing.sm)
        .background(Color(.tertiarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
        .accessibilityHint("Secondary status only")
    }

    private func addRule() {
        appState.alertRules.append(AlertRule(name: "Custom rule", aqiThreshold: 100))
        appState.updateAlertRules(appState.alertRules)
        expandedRuleID = appState.alertRules.last?.id
        saveTick += 1
        AirDayHaptics.success()
    }

    private func deleteRules(at offsets: IndexSet) {
        appState.alertRules.remove(atOffsets: offsets)
        appState.updateAlertRules(appState.alertRules)
        AirDayHaptics.light()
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