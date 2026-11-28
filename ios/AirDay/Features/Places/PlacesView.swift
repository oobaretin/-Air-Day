import SwiftUI

struct PlacesView: View {
    @Environment(PlacesViewModel.self) private var places
    @State private var showPaywall = false
    @State private var showZipSheet = false
    @State private var topOverscroll: CGFloat = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AirDayTheme.Spacing.md) {
                    overscrollIndicator
                    headerCard
                    if places.savedLocations.isEmpty {
                        emptyState
                    } else {
                        placeList
                    }
                    proUpsell
                    if let addError = places.addError {
                        errorCard(addError)
                    }
                }
                .padding(AirDayTheme.Spacing.md)
                .background(
                    GeometryReader { geo in
                        Color.clear.preference(
                            key: ScrollMinYPreferenceKey.self,
                            value: geo.frame(in: .named("placesScroll")).minY
                        )
                    }
                )
            }
            .coordinateSpace(name: "placesScroll")
            .onPreferenceChange(ScrollMinYPreferenceKey.self) { y in
                let overscroll = max(0, y)
                let banded = RubberBand.displacement(overscroll)
                if abs(banded - topOverscroll) > 0.5 {
                    withAnimation(AirDayDesign.Motion.preferred(AirDayDesign.Motion.rubberBand)) {
                        topOverscroll = banded
                    }
                } else if overscroll <= 0, topOverscroll != 0 {
                    withAnimation(AirDayDesign.Motion.preferred(AirDayDesign.Motion.rubberBand)) {
                        topOverscroll = 0
                    }
                }
            }
            .offset(y: topOverscroll * 0.12)
            .navigationTitle("Places")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Add current location") {
                            Task { await places.addCurrentLocation(switchToToday: false) }
                        }
                        .disabled(places.isAdding || !places.canAddMore)
                        Button("Add by ZIP code…") {
                            showZipSheet = true
                        }
                        .disabled(places.isAdding || !places.canAddMore)
                    } label: {
                        Image(systemName: "plus")
                            .frame(minWidth: AirDayDesign.Layout.minTapTarget, minHeight: AirDayDesign.Layout.minTapTarget)
                    }
                    .disabled(places.isAdding)
                    .accessibilityLabel("Add place")
                }
            }
            .sheet(isPresented: $showZipSheet) {
                PlacesAddZipSheet()
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .onChange(of: places.addError) { _, message in
                if message == LocationError.limitReached.localizedDescription {
                    showPaywall = true
                }
            }
        }
    }

    private var overscrollIndicator: some View {
        Group {
            if topOverscroll > 2 {
                Capsule()
                    .fill(AirDayDesign.Colors.accent.opacity(0.45))
                    .frame(width: 40, height: 5)
                    .scaleEffect(x: 1 + topOverscroll / 100, y: 1)
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
            }
        }
        .frame(height: topOverscroll > 2 ? 10 : 0)
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(places.savedCountLabel)
                .font(.headline)
            Text("Free: 1 place (GPS or ZIP). Pro: up to 5.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var placeList: some View {
        VStack(spacing: AirDayTheme.Spacing.sm) {
            ForEach(places.savedLocations) { location in
                Button {
                    places.selectPlace(location.id, switchToToday: true)
                } label: {
                    PlacesPlaceRow(
                        location: location,
                        isSelected: places.selectedLocationID == location.id,
                        isRefreshing: places.refreshingLocationID == location.id,
                        pulseTrigger: places.saveSuccessTick,
                        pulseActive: places.lastSavedPlaceID == location.id
                    )
                    .padding(.horizontal, AirDayTheme.Spacing.sm)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button(role: .destructive) {
                        places.remove(location)
                    } label: {
                        Label("Remove", systemImage: "trash")
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No places yet", systemImage: "mappin.slash")
        } description: {
            Text("Add your current location or a US ZIP code.")
        } actions: {
            Button("Add current location") {
                Task { await places.addCurrentLocation(switchToToday: false) }
            }
            .buttonStyle(.borderedProminent)
            .disabled(places.isAdding)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AirDayTheme.Spacing.lg)
    }

    @ViewBuilder
    private var proUpsell: some View {
        if !places.isPro {
            Button {
                showPaywall = true
            } label: {
                Text("Unlock up to 5 places with Pro")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: AirDayDesign.Layout.primaryCTAHeight)
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private func errorCard(_ message: String) -> some View {
        HStack(alignment: .top, spacing: AirDayTheme.Spacing.sm) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(AirDayTheme.caution)
            Text(message)
                .font(.footnote)
            Spacer()
        }
        .padding(AirDayTheme.Spacing.sm)
        .background(AirDayTheme.caution.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: AirDayTheme.metricRadius, style: .continuous))
    }
}