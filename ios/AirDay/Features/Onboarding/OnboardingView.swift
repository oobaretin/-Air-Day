import SwiftUI
import AirDayCore

struct OnboardingView: View {
    @Environment(OnboardingViewModel.self) private var model

    var body: some View {
        @Bindable var model = model

        VStack(spacing: 0) {
            TabView(selection: $model.page) {
                welcomePage.tag(0)
                profilePage.tag(1)
                locationPage.tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .onChange(of: model.page) { _, _ in
                model.onPageChanged()
            }

            primaryCTA
                .successPulse(trigger: model.finishSuccessTick)
        }
        .onAppear {
            model.onAppear()
        }
    }

    private var primaryCTA: some View {
        Button {
            if model.page < 2 {
                model.advancePage()
            } else {
                Task { await model.finishOnboarding() }
            }
        } label: {
            Group {
                if model.isSettingUp {
                    ProgressView()
                } else {
                    Text(model.primaryCTATitle)
                        .font(.headline)
                }
            }
            .frame(maxWidth: .infinity, minHeight: AirDayDesign.Layout.primaryCTAHeight)
        }
        .buttonStyle(.borderedProminent)
        .tint(AirDayTheme.accent)
        .disabled(model.isSettingUp)
        .padding(.horizontal, AirDayTheme.Spacing.lg)
        .padding(.vertical, AirDayTheme.Spacing.md)
        .accessibilityHint(model.page < 2 ? "Shows the next onboarding step" : "Sets up your first place and opens Today")
    }

    // MARK: - Welcome

    private var welcomePage: some View {
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.md) {
            onboardingLogo(size: 88)
                .onboardingStagedFocus(stage: 0, activeStage: model.revealStage)
                .onboardingMaskReveal(model.revealStage >= 0, axis: .vertical)

            Text("Know before you go")
                .font(.largeTitle.bold())
                .onboardingStagedFocus(stage: 1, activeStage: model.revealStage)
                .onboardingMaskReveal(model.revealStage >= 1, axis: .horizontal)

            Text("One screen tells you if today is a good time to run, walk, or play outside—using weather and US air quality near you.")
                .foregroundStyle(.secondary)
                .onboardingStagedFocus(stage: 2, activeStage: model.revealStage)
                .onboardingMaskReveal(model.revealStage >= 2, axis: .horizontal)

            samplePreview
                .onboardingStagedFocus(stage: 3, activeStage: model.revealStage)
                .onboardingMaskReveal(model.revealStage >= 3, axis: .vertical)

            Spacer(minLength: 0)
        }
        .padding(AirDayTheme.Spacing.lg)
    }

    private func onboardingLogo(size: CGFloat) -> some View {
        Image("AirDayLogo")
            .resizable()
            .aspectRatio(1, contentMode: .fit)
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
            .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
            .accessibilityLabel("Air Day")
    }

    private var samplePreview: some View {
        HStack {
            Image(systemName: "figure.run")
                .font(.title)
                .foregroundStyle(AirDayTheme.go)
                .contentTransition(.symbolEffect(.replace))
            VStack(alignment: .leading, spacing: 4) {
                Text("Go")
                    .font(.title.bold())
                    .foregroundStyle(AirDayTheme.go)
                Text("Example for a clear morning")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(AirDayTheme.Spacing.md)
        .background(AirDayTheme.go.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.cardRadius, style: .continuous))
    }

    // MARK: - Profile

    private var profilePage: some View {
        VStack(alignment: .leading, spacing: AirDayTheme.Spacing.md) {
            onboardingLogo(size: 56)
                .onboardingStagedFocus(stage: 0, activeStage: model.revealStage)
                .onboardingMaskReveal(model.revealStage >= 0)

            Text("Who are you planning for?")
                .font(.largeTitle.bold())
                .onboardingStagedFocus(stage: 1, activeStage: model.revealStage)
                .onboardingMaskReveal(model.revealStage >= 1, axis: .horizontal)

            Text("We’ll tune air-quality and weather thresholds to match.")
                .foregroundStyle(.secondary)
                .onboardingStagedFocus(stage: 2, activeStage: model.revealStage)
                .onboardingMaskReveal(model.revealStage >= 2, axis: .horizontal)

            ForEach(Array(SensitivityProfile.allCases.enumerated()), id: \.element.id) { index, profile in
                let stage = 3 + index
                profileRow(profile)
                    .onboardingStagedFocus(stage: stage, activeStage: model.revealStage)
                    .onboardingMaskReveal(model.revealStage >= stage, axis: .horizontal)
            }

            Spacer(minLength: 0)
        }
        .padding(AirDayTheme.Spacing.lg)
    }

    private func profileRow(_ profile: SensitivityProfile) -> some View {
        Button {
            model.setProfile(profile)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(profile.displayName)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(profile.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if model.selectedProfile == profile {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(AirDayTheme.accent)
                        .symbolEffect(.bounce, value: model.selectedProfile == profile)
                }
            }
            .padding(AirDayTheme.Spacing.sm)
            .background(
                model.selectedProfile == profile
                    ? AirDayTheme.accent.opacity(0.12)
                    : Color(.secondarySystemBackground)
            )
            .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .frame(minHeight: AirDayDesign.Layout.minTapTarget)
    }

    // MARK: - Location

    private var locationPage: some View {
        @Bindable var model = model

        return VStack(alignment: .leading, spacing: AirDayTheme.Spacing.md) {
            onboardingLogo(size: 56)
                .onboardingStagedFocus(stage: 0, activeStage: model.revealStage)
                .onboardingMaskReveal(model.revealStage >= 0)

            Text("Your location")
                .font(.largeTitle.bold())
                .onboardingStagedFocus(stage: 1, activeStage: model.revealStage)
                .onboardingMaskReveal(model.revealStage >= 1, axis: .horizontal)

            Text("We only use coordinates to fetch Open-Meteo data. You can add saved places later.")
                .foregroundStyle(.secondary)
                .onboardingStagedFocus(stage: 2, activeStage: model.revealStage)
                .onboardingMaskReveal(model.revealStage >= 2, axis: .horizontal)

            Toggle("Remind me about big air-quality changes", isOn: $model.enableNotifications)
                .tint(AirDayTheme.accent)
                .onboardingStagedFocus(stage: 3, activeStage: model.revealStage)
                .onboardingMaskReveal(model.revealStage >= 3, axis: .vertical)

            if let setupError = model.setupError {
                Text(setupError)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .onboardingMaskReveal(true, axis: .vertical)
            }

            #if DEBUG
            Button("Use demo location (Austin)") {
                Task { await model.finishWithDemoLocation() }
            }
            .font(.footnote)
            .onboardingStagedFocus(stage: 3, activeStage: model.revealStage)
            #endif

            Spacer(minLength: 0)
        }
        .padding(AirDayTheme.Spacing.lg)
    }
}