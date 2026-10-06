import Testing
@testable import Fit_Check

struct OnboardingStepTests {

    private let selfie = OnboardingFlow(faceSource: .selfie)
    private let custom = OnboardingFlow(faceSource: .custom)
    private let undecided = OnboardingFlow(faceSource: nil)

    @Test func theIntroPagesComeFirstThenTheSetupSteps() {
        let steps = selfie.steps
        #expect(Array(steps.prefix(11)) == [
            .welcome, .tagline, .avatarChoice, .personalise,
            .region, .units, .height, .weight, .measurements, .fitPreference,
            .faceChoice,
        ])
    }

    @Test func theOwnFaceBranchGoesThroughTheSelfie() {
        #expect(Array(selfie.steps.suffix(4)) == [.selfie, .skinTone, .ready, .finale])
        #expect(!selfie.steps.contains(.faceCustomiser))
    }

    @Test func theDesignBranchGoesThroughTheCustomiser() {
        #expect(Array(custom.steps.suffix(4)) == [.faceCustomiser, .skinTone, .ready, .finale])
        #expect(!custom.steps.contains(.selfie))
    }

    @Test func untilTheFaceIsChosenTheFlowStopsAtTheFaceChoice() {
        #expect(undecided.steps.last == .faceChoice)
        #expect(undecided.next(after: .faceChoice) == nil)
    }

    @Test func everyStepAppearsInSomeFlowOnlyOncePerFlow() {
        for flow in [selfie, custom, undecided] {
            #expect(Set(flow.steps).count == flow.steps.count)
        }
        let all = Set(selfie.steps).union(custom.steps)
        #expect(all == Set(OnboardingStep.allCases))
    }

    @Test func choosingADifferentFaceChangesWhatComesNext() {
        #expect(selfie.next(after: .faceChoice) == .selfie)
        #expect(custom.next(after: .faceChoice) == .faceCustomiser)
        #expect(selfie.next(after: .selfie) == .skinTone)
        #expect(custom.next(after: .faceCustomiser) == .skinTone)
    }

    @Test func backGoesToTheStepYouCameFromOnEitherBranch() {
        #expect(selfie.previous(before: .skinTone) == .selfie)
        #expect(custom.previous(before: .skinTone) == .faceCustomiser)
        #expect(selfie.previous(before: .selfie) == .faceChoice)
        #expect(custom.previous(before: .faceCustomiser) == .faceChoice)
    }

    @Test func nextAndPreviousAreInverses() {
        for flow in [selfie, custom] {
            for step in flow.steps {
                if let next = flow.next(after: step) {
                    #expect(flow.previous(before: next) == step)
                }
            }
        }
    }

    @Test func onlyWelcomeHasNoBackAndOnlyTheFinaleHasNoNext() {
        for flow in [selfie, custom] {
            for step in flow.steps {
                #expect((flow.previous(before: step) == nil) == (step == .welcome))
                #expect((flow.next(after: step) == nil) == (step == .finale))
            }
        }
    }

    @Test func walkingForwardVisitsEveryStepOfAFlow() {
        for flow in [selfie, custom, undecided] {
            var visited = [OnboardingStep.welcome]
            while let next = flow.next(after: visited.last!) {
                visited.append(next)
            }
            #expect(visited == flow.steps)
        }
    }

    @Test func aStepOutsideTheFlowHasNoNeighbours() {
        #expect(selfie.next(after: .faceCustomiser) == nil)
        #expect(custom.previous(before: .selfie) == nil)
    }

    @Test func textPagesAdvanceOnTapAndTheChoicePagesOnSelection() {
        let tap = OnboardingStep.allCases.filter { $0.navigation == .tapAnywhere }
        #expect(Set(tap) == [.welcome, .tagline, .personalise, .ready])
        let selection = OnboardingStep.allCases.filter { $0.navigation == .selection }
        #expect(Set(selection) == [.avatarChoice, .faceChoice])
        #expect(OnboardingStep.finale.navigation == .automatic)
    }

    @Test func everyOtherPageUsesButtons() {
        let others: [OnboardingStep] = [
            .region, .units, .height, .weight, .measurements, .fitPreference,
            .selfie, .faceCustomiser, .skinTone,
        ]
        for step in others {
            #expect(step.navigation == .buttons)
        }
    }

    @Test func onlyMeasurementsCanBeSkippedAndSkippingEndsOnboarding() {
        let skippable = OnboardingStep.allCases.filter(\.isSkippable)
        #expect(skippable == [.measurements])
        #expect(OnboardingStep.measurements.skipFinishesOnboarding)
        for step in OnboardingStep.allCases where step.skipFinishesOnboarding {
            #expect(step.isSkippable)
        }
    }

    @Test func introAndEndingPagesHaveNoProgress() {
        for step in [OnboardingStep.welcome, .tagline, .avatarChoice, .personalise, .ready, .finale] {
            #expect(selfie.progress(for: step) == nil)
            #expect(custom.progress(for: step) == nil)
        }
    }

    @Test func progressRisesThroughTheSetupAndEndsAtOne() throws {
        for flow in [selfie, custom] {
            let values = flow.steps.compactMap { flow.progress(for: $0) }
            #expect(values.count == OnboardingFlow.progressTotal)
            #expect(values == values.sorted())
            #expect(Set(values).count == values.count)
            #expect(flow.progress(for: .skinTone) == 1)
            #expect(try #require(flow.progress(for: .region)) > 0)
        }
    }

    @Test func bothBranchesShowTheSameProgressAtTheirOwnStep() {
        #expect(selfie.progress(for: .selfie) == custom.progress(for: .faceCustomiser))
        #expect(undecided.progress(for: .faceChoice) == selfie.progress(for: .faceChoice))
        #expect(undecided.progress(for: .skinTone) == nil)
    }

    @Test func everyStepHasADistinctTitle() {
        let titles = OnboardingStep.allCases.map(\.title)
        #expect(titles.allSatisfy { !$0.isEmpty })
        #expect(Set(titles).count == titles.count)
    }

}
