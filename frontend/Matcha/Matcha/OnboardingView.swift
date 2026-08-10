//
//  OnboardingView.swift
//  Matcha
//
//  Onboarding screens — Value Prop, Swipe Tutorial, Preferences, Location.
//  Design reference: Match Prototype.pen (OnboardingSection).
//

import SwiftUI
import CoreLocationUI

// MARK: - Onboarding Pages

private enum OnboardingPage: Int, CaseIterable {
    case valueProp = 0
    case swipeTutorial = 1
    case preferences = 2
    case location = 3
}

// MARK: - Main View

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var currentPage: OnboardingPage = .valueProp

    private let bgColor = Color(red: 254/255, green: 249/255, blue: 242/255)

    var body: some View {
        TabView(selection: $currentPage) {
            ValuePropPage(advance: advanceToNext)
                .tag(OnboardingPage.valueProp)
            SwipeTutorialPage(currentPage: $currentPage, advance: advanceToNext)
                .tag(OnboardingPage.swipeTutorial)
            PreferencesPage(currentPage: $currentPage, advance: advanceToNext)
                .tag(OnboardingPage.preferences)
            LocationPage(currentPage: $currentPage, complete: { hasCompletedOnboarding = true })
                .tag(OnboardingPage.location)
        }
        #if os(iOS)
        .tabViewStyle(.page(indexDisplayMode: .never))
        #endif
        .background(bgColor)
        .ignoresSafeArea()
    }

    private func advanceToNext() {
        guard let nextRaw = OnboardingPage(rawValue: currentPage.rawValue + 1) else { return }
        currentPage = nextRaw
    }
}

// MARK: - Shared Components

/// Step indicator bar that maps pages 1–3 (swipeTutorial, preferences, location) to 3 dots.
/// Page 0 (valueProp) has no stepper.
private struct StepIndicator: View {
    @Binding var currentPage: OnboardingPage

    private let activeColor = Color(red: 255/255, green: 75/255, blue: 0)
    private let visitedColor = Color(red: 255/255, green: 75/255, blue: 0, opacity: 0.32)
    private let inactiveColor = Color(red: 217/255, green: 217/255, blue: 217/255)

    /// Which of the 3 steps (0, 1, 2) this page represents.
    private var stepIndex: Int { currentPage.rawValue - 1 }

    var body: some View {
        HStack(spacing: 20) {
            ForEach(0..<3, id: \.self) { index in
                RoundedRectangle(cornerRadius: 10)
                    .fill(colorForStep(index))
                    .frame(height: 13)
                    .frame(maxWidth: index == stepIndex ? .infinity : 77)
                    .animation(.none, value: stepIndex)
            }
        }
        .padding(.horizontal, 46)
    }

    private func colorForStep(_ index: Int) -> Color {
        if index == stepIndex { return activeColor }
        if index < stepIndex { return visitedColor }
        return inactiveColor
    }
}

private struct PrimaryButton: View {
    let title: String
    let action: () -> Void

    private let orange = Color(red: 255/255, green: 75/255, blue: 0)

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(title)
                    .font(.custom("Nunito", size: 20).weight(.black))
                    .foregroundStyle(.white)
                Image(systemName: "arrow.right")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(orange)
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .shadow(color: orange.opacity(0.32), radius: 0, x: 0, y: 7)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 28)
    }
}

private struct DecorativeEllipse: View {
    let color: Color
    var body: some View {
        Ellipse()
            .fill(color.opacity(0.5))
            .frame(width: 118, height: 118)
    }
}

private struct DecorativeRectangle: View {
    let color: Color
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(color.opacity(0.3))
            .frame(width: 150, height: 150)
            .rotationEffect(.degrees(-20))
    }
}

// MARK: - Card Illustration

private struct CardIllustration: View {
    let rotation: Double

    private let orange = Color(red: 255/255, green: 75/255, blue: 0)
    private let yellow = Color(red: 255/255, green: 238/255, blue: 70/255)

    var body: some View {
        ZStack {
            // Orange back card
            RoundedRectangle(cornerRadius: 37)
                .fill(orange)
                .frame(width: 245, height: 320)
                .rotationEffect(.degrees(rotation))
                .offset(x: 12, y: 15)

            // Yellow middle card
            RoundedRectangle(cornerRadius: 37)
                .fill(yellow)
                .frame(width: 245, height: 320)
                .rotationEffect(.degrees(rotation))

            // White content card
            VStack {
                RoundedRectangle(cornerRadius: 29)
                    .fill(.white)
                    .frame(width: 220, height: 175)
                    .overlay(
                        RoundedRectangle(cornerRadius: 29)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                    )
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 24))
                            .foregroundStyle(.gray)
                    )

                // Skeleton lines
                RoundedRectangle(cornerRadius: 18)
                    .fill(.black.opacity(0.3))
                    .frame(width: 163, height: 13)

                RoundedRectangle(cornerRadius: 18)
                    .fill(.black.opacity(0.2))
                    .frame(width: 87, height: 13)
            }
            .frame(width: 245, height: 320)
            .rotationEffect(.degrees(rotation))
        }
    }
}

// MARK: - Page 1: Value Prop

private struct ValuePropPage: View {
    let advance: () -> Void

    private let bgColor = Color(red: 254/255, green: 249/255, blue: 242/255)
    private let mintGreen = Color(red: 137/255, green: 214/255, blue: 196/255)
    private let yellowAccent = Color(red: 255/255, green: 238/255, blue: 70/255)

    var body: some View {
        ZStack {
            bgColor.ignoresSafeArea()

            // Decorative elements
            VStack {
                HStack {
                    Spacer()
                    DecorativeEllipse(color: mintGreen)
                        .offset(x: 40, y: 20)
                }
                Spacer()
                HStack {
                    DecorativeRectangle(color: yellowAccent)
                        .offset(x: -30)
                    Spacer()
                }
                Spacer()
            }

            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 60)

                // Card illustration
                CardIllustration(rotation: 5)
                    .frame(height: 340)

                Spacer()
                    .frame(height: 24)

                // Title
                Text("Discover Your Next Favourite Restaurant")
                    .font(.custom("Nunito", size: 36).weight(.black))
                    .multilineTextAlignment(.center)
                    .lineSpacing(36 * 0.11)
                    .foregroundStyle(.black)
                    .padding(.horizontal, 14)

                Spacer()
                    .frame(height: 16)

                // Subtitle
                Text("Join 50k+ foodies finding the best local eats in NYC.")
                    .font(.custom("Nunito", size: 16).weight(.heavy))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color(red: 72/255, green: 72/255, blue: 72/255))
                    .padding(.horizontal, 30)

                Spacer()

                PrimaryButton(title: "Get Started", action: advance)

                Spacer()
                    .frame(height: 60)
            }
        }
    }
}

// MARK: - Page 2: Swipe Tutorial

private struct SwipeTutorialPage: View {
    @Binding var currentPage: OnboardingPage
    let advance: () -> Void

    private let bgColor = Color(red: 254/255, green: 249/255, blue: 242/255)
    private let mintGreen = Color(red: 137/255, green: 214/255, blue: 196/255)
    private let yellowAccent = Color(red: 255/255, green: 238/255, blue: 70/255)
    private let orange = Color(red: 255/255, green: 75/255, blue: 0)

    var body: some View {
        ZStack {
            bgColor.ignoresSafeArea()

            // Decorative elements
            VStack {
                HStack {
                    Spacer()
                    DecorativeEllipse(color: mintGreen)
                        .offset(x: 40, y: 20)
                }
                Spacer()
                HStack {
                    DecorativeRectangle(color: yellowAccent)
                        .offset(x: -30)
                    Spacer()
                }
                Spacer()
            }

            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 30)

                // Step indicator
                StepIndicator(currentPage: $currentPage)

                Spacer()
                    .frame(height: 20)

                // Title
                Text("Swipe to\nFind Your Flavor")
                    .font(.custom("Nunito", size: 38).weight(.black))
                    .multilineTextAlignment(.center)
                    .lineSpacing(38 * 0.11)
                    .foregroundStyle(.black)

                Spacer()
                    .frame(height: 12)

                // Subtitle
                Text("Right to save a spot, left\nto see something else.")
                    .font(.custom("Nunito", size: 16).weight(.heavy))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color(red: 72/255, green: 72/255, blue: 72/255))

                Spacer()
                    .frame(height: 24)

                // Card illustration (no rotation for swipe page)
                CardIllustration(rotation: 0)
                    .frame(height: 340)

                Spacer()
                    .frame(height: 20)

                // Action buttons (dislike / like)
                HStack(spacing: 80) {
                    // Dislike button
                    ZStack {
                        Circle()
                            .fill(Color(red: 75/255, green: 75/255, blue: 75/255))
                            .frame(width: 72, height: 72)
                            .offset(y: 7)
                        Circle()
                            .fill(.white)
                            .frame(width: 72, height: 72)
                            .overlay(
                                Circle()
                                    .stroke(Color(red: 203/255, green: 203/255, blue: 203/255), lineWidth: 4)
                            )
                            .overlay(
                                Image(systemName: "xmark")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundStyle(.gray)
                            )
                    }

                    // Like button
                    ZStack {
                        Circle()
                            .fill(orange.opacity(0.32))
                            .frame(width: 72, height: 72)
                            .offset(y: 7)
                        Circle()
                            .fill(.white)
                            .frame(width: 72, height: 72)
                            .overlay(
                                Circle()
                                    .stroke(orange, lineWidth: 4)
                            )
                            .overlay(
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundStyle(orange)
                            )
                    }
                }

                Spacer()

                PrimaryButton(title: "Got it!", action: advance)

                Spacer()
                    .frame(height: 60)
            }
        }
    }
}

// MARK: - Page 3: Preferences

private struct PreferencesPage: View {
    @Binding var currentPage: OnboardingPage
    let advance: () -> Void

    @State private var selectedCuisines: Set<String> = []
    @State private var selectedDietary: Set<String> = []

    private let bgColor = Color(red: 254/255, green: 249/255, blue: 242/255)
    private let mintGreen = Color(red: 137/255, green: 214/255, blue: 196/255)
    private let yellowAccent = Color(red: 255/255, green: 238/255, blue: 70/255)

    private let cuisines = ["Italian", "Mexican", "Japanese", "Thai", "Indian", "American", "Chinese", "Mediterranean"]
    private let dietary = ["Vegetarian", "Vegan", "Gluten-Free", "Dairy-Free", "Halal", "Kosher"]

    var body: some View {
        ZStack {
            bgColor.ignoresSafeArea()

            // Decorative elements
            VStack {
                HStack {
                    Spacer()
                    DecorativeEllipse(color: mintGreen)
                        .offset(x: 40, y: 20)
                }
                Spacer()
                HStack {
                    DecorativeRectangle(color: yellowAccent)
                        .offset(x: -30)
                    Spacer()
                }
                Spacer()
            }

            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 30)

                // Step indicator
                StepIndicator(currentPage: $currentPage)

                Spacer()
                    .frame(height: 20)

                // Title
                Text("What are you craving?")
                    .font(.custom("Nunito", size: 38).weight(.black))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.black)

                Spacer()
                    .frame(height: 8)

                // Subtitle
                Text("Help us personalise your feed by picking favorites")
                    .font(.custom("Nunito", size: 16).weight(.heavy))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color(red: 72/255, green: 72/255, blue: 72/255))
                    .padding(.horizontal, 29)

                Spacer()
                    .frame(height: 16)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        // Cuisines section
                        Text("Cuisines")
                            .font(.custom("Nunito", size: 20).weight(.black))
                            .foregroundStyle(.black)
                            .padding(.horizontal, 29)

                        FlowLayout(spacing: 10) {
                            ForEach(cuisines, id: \.self) { cuisine in
                                ChipButton(
                                    title: cuisine,
                                    isSelected: selectedCuisines.contains(cuisine)
                                ) {
                                    toggleCuisine(cuisine)
                                }
                            }
                        }
                        .padding(.horizontal, 28)

                        Spacer().frame(height: 8)

                        // Dietary section
                        Text("Dietary")
                            .font(.custom("Nunito", size: 20).weight(.black))
                            .foregroundStyle(.black)
                            .padding(.horizontal, 29)

                        FlowLayout(spacing: 10) {
                            ForEach(dietary, id: \.self) { item in
                                ChipButton(
                                    title: item,
                                    isSelected: selectedDietary.contains(item)
                                ) {
                                    toggleDietary(item)
                                }
                            }
                        }
                        .padding(.horizontal, 28)
                    }
                }

                Spacer()

                PrimaryButton(title: "Looks Good!", action: advance)

                Spacer()
                    .frame(height: 60)
            }
        }
    }

    private func toggleCuisine(_ cuisine: String) {
        if selectedCuisines.contains(cuisine) {
            selectedCuisines.remove(cuisine)
        } else {
            selectedCuisines.insert(cuisine)
        }
    }

    private func toggleDietary(_ item: String) {
        if selectedDietary.contains(item) {
            selectedDietary.remove(item)
        } else {
            selectedDietary.insert(item)
        }
    }
}

// MARK: - Chip Button

private struct ChipButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    private let orange = Color(red: 255/255, green: 75/255, blue: 0)

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.custom("Nunito", size: 16).weight(.black))
                .foregroundStyle(isSelected ? .white : .black)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(isSelected ? orange : .white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.black, lineWidth: 3)
                )
                .shadow(color: .black.opacity(isSelected ? 0 : 1), radius: 0, x: 2, y: 4)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Flow Layout

private struct FlowLayout: Layout {
    var spacing: CGFloat = 10

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                proposal: .unspecified
            )
        }
    }

    private func arrangeSubviews(proposal: ProposedViewSize, subviews: Subviews) -> (positions: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x - spacing)
        }

        return (positions, CGSize(width: maxX, height: y + rowHeight))
    }
}

// MARK: - Page 4: Location Permission

private struct LocationPage: View {
    @Binding var currentPage: OnboardingPage
    let complete: () -> Void

    private let bgColor = Color(red: 254/255, green: 249/255, blue: 242/255)
    private let mintGreen = Color(red: 137/255, green: 214/255, blue: 196/255)
    private let yellowAccent = Color(red: 255/255, green: 238/255, blue: 70/255)
    private let orange = Color(red: 255/255, green: 75/255, blue: 0)

    var body: some View {
        ZStack {
            bgColor.ignoresSafeArea()

            // Decorative elements
            VStack {
                HStack {
                    Spacer()
                    DecorativeEllipse(color: mintGreen)
                        .offset(x: 40, y: 20)
                }
                Spacer()
                HStack {
                    DecorativeRectangle(color: yellowAccent)
                        .offset(x: -30)
                    Spacer()
                }
                Spacer()
            }

            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 30)

                // Step indicator
                StepIndicator(currentPage: $currentPage)

                Spacer()
                    .frame(height: 20)

                // Title
                Text("Where are you hungry?")
                    .font(.custom("Nunito", size: 38).weight(.black))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.black)

                Spacer()
                    .frame(height: 8)

                // Subtitle
                Text("Set your location so we\ncan find the best bites near you.")
                    .font(.custom("Nunito", size: 16).weight(.heavy))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color(red: 72/255, green: 72/255, blue: 72/255))

                Spacer()
                    .frame(height: 24)

                // Map placeholder
                RoundedRectangle(cornerRadius: 16)
                    .fill(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 400)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.black, lineWidth: 5)
                    )
                    .overlay(
                        Image(systemName: "map")
                            .font(.system(size: 48))
                            .foregroundStyle(.gray.opacity(0.5))
                    )
                    .padding(.horizontal, 34)

                Spacer()
                    .frame(height: 24)

                // Location permission row
                HStack(spacing: 10) {
                    // Location icon
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(yellowAccent)
                            .frame(width: 40, height: 40)
                        Image(systemName: "location.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(orange)
                    }

                    Text("Use my current location")
                        .font(.custom("Nunito", size: 15).weight(.black))
                        .foregroundStyle(.black)

                    Spacer()

                    // Allow button
                    Button(action: {}) {
                        Text("ALLOW")
                            .font(.custom("Nunito", size: 15).weight(.black))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .frame(height: 86)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(.black, lineWidth: 3)
                )
                .padding(.horizontal, 49)

                Spacer()

                PrimaryButton(title: "Lets Eat!", action: complete)

                Spacer()
                    .frame(height: 60)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}
