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

    @Test func unitsFollowRegionAndDimensionsFollowBodyType() {
        #expect(OnboardingStep.region.next == .units)
        #expect(OnboardingStep.units.next == .bodyType)
        #expect(OnboardingStep.bodyType.next == .height)
        #expect(OnboardingStep.height.next == .weight)
        #expect(OnboardingStep.weight.next == .measurements)
    }

    @Test func fitPreferenceHasItsOwnStepAfterMeasurements() {
        #expect(OnboardingStep.measurements.next == .fitPreference)
        #expect(OnboardingStep.fitPreference.next == .facePhoto)
    }

}
