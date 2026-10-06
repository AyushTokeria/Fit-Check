import Testing
@testable import Fit_Check

struct OnboardingStepTests {

    @Test func flowStartsAtWelcomeAndEndsAtAvatarPreview() {
        #expect(OnboardingStep.allCases.first == .welcome)
        #expect(OnboardingStep.allCases.last == .avatarPreview)
    }

    @Test func onlyFirstStepHasNoPrevious() {
        for step in OnboardingStep.allCases {
            #expect((step.previous == nil) == (step == .welcome))
        }
    }

    @Test func onlyLastStepHasNoNext() {
        for step in OnboardingStep.allCases {
            #expect((step.next == nil) == (step == .avatarPreview))
        }
    }

    @Test func nextAndPreviousAreInverses() {
        for step in OnboardingStep.allCases {
            if let next = step.next {
                #expect(next.previous == step)
            }
        }
    }

    @Test func walkingForwardVisitsEveryStepOnce() {
        var visited = [OnboardingStep.welcome]
        while let next = visited.last?.next {
            visited.append(next)
        }
        #expect(visited == OnboardingStep.allCases)
    }

    @Test func onlyMeasurementsAndFacePhotoAreSkippable() {
        let skippable = OnboardingStep.allCases.filter(\.isSkippable)
        #expect(skippable == [.measurements, .facePhoto])
    }

    @Test func skippingMeasurementsFinishesOnboarding() {
        #expect(OnboardingStep.measurements.skipFinishesOnboarding)
        #expect(!OnboardingStep.facePhoto.skipFinishesOnboarding)
        for step in OnboardingStep.allCases where step.skipFinishesOnboarding {
            #expect(step.isSkippable)
        }
    }

    @Test func introPagesComeFirstThenTheAvatarChoice() {
        #expect(OnboardingStep.welcome.next == .tagline)
        #expect(OnboardingStep.tagline.next == .avatarChoice)
        #expect(OnboardingStep.avatarChoice.next == .personalise)
        #expect(OnboardingStep.personalise.next == .region)
    }

    @Test func setupStepsFollowTheIntro() {
        #expect(OnboardingStep.region.next == .units)
        #expect(OnboardingStep.units.next == .height)
        #expect(OnboardingStep.height.next == .weight)
        #expect(OnboardingStep.weight.next == .measurements)
    }

    @Test func fitPreferenceHasItsOwnStepAfterMeasurements() {
        #expect(OnboardingStep.measurements.next == .fitPreference)
        #expect(OnboardingStep.fitPreference.next == .facePhoto)
    }

    @Test func textPagesAdvanceOnTapAndTheAvatarPageOnSelection() {
        let tapPages = OnboardingStep.allCases.filter { $0.navigation == .tapAnywhere }
        #expect(tapPages == [.welcome, .tagline, .personalise])
        let selectionPages = OnboardingStep.allCases.filter { $0.navigation == .selection }
        #expect(selectionPages == [.avatarChoice])
    }

    @Test func everyOtherPageUsesButtons() {
        let others: [OnboardingStep] = [
            .region, .units, .height, .weight, .measurements, .fitPreference, .facePhoto, .avatarPreview,
        ]
        for step in others {
            #expect(step.navigation == .buttons)
        }
    }

    @Test func introPagesHaveNoProgressAndSetupPagesDo() {
        for step in [OnboardingStep.welcome, .tagline, .avatarChoice, .personalise] {
            #expect(step.progress == nil)
        }
        for step in OnboardingStep.allCases where step.rawValue >= OnboardingStep.region.rawValue {
            let progress = step.progress
            #expect(progress != nil && progress! > 0 && progress! <= 1)
        }
    }

    @Test func progressStartsAtTheRegionStepAndEndsAtOne() throws {
        let first = try #require(OnboardingStep.region.progress)
        #expect(first < 0.2)
        #expect(OnboardingStep.avatarPreview.progress == 1)
    }

    @Test func progressNeverGoesBackwards() {
        let values = OnboardingStep.allCases.compactMap(\.progress)
        #expect(values == values.sorted())
    }

    @Test func firstStepIsTheOnlyOneWithoutABackButton() {
        for step in OnboardingStep.allCases {
            #expect((step.previous == nil) == (step == .welcome))
        }
    }

}
