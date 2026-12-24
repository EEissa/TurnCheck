import Foundation
import Testing

@testable import TurnCheck

private func evaluate(
  _ intent: Turn.Intent = .hint, _ move: Turn.Move = .hint,
  exercise: String = "p7", language: String = "ar-EG",
  text: String = "ابدأ بالعشرات", steps: [String] = []
) -> [Violation] {
  check(
    Turn(
      id: "probe",
      request: .init(exercise: "p7", language: "ar-EG", intent: intent),
      reply: .init(exercise: exercise, language: language, move: move, text: text, steps: steps)))
}

@Test func regionalLanguageTagsIgnoreCase() {
  #expect(evaluate(language: "ar-eg").isEmpty)
  #expect(evaluate(language: "ar") == [.languageMismatch])
}

@Test func staleExerciseAndWrongLocaleSurfaceTogether() {
  #expect(evaluate(exercise: "p6", language: "en") == [.exerciseMismatch, .languageMismatch])
}

@Test func aHintCannotContainWorkedSteps() {
  #expect(evaluate(steps: ["1"]) == [.unexpectedSteps])
  #expect(evaluate(.hint, .solve, steps: ["1"]) == [.unexpectedMove, .unexpectedSteps])
}

@Test func asksForClarityWithoutSolving() {
  for intent in [Turn.Intent.hint, .explain, .solve] {
    #expect(evaluate(intent, .clarify).isEmpty)
    #expect(evaluate(intent, .clarify, steps: ["1"]) == [.unexpectedSteps])
  }
}

@Test func solutionRequiresSubstantiveSteps() {
  #expect(evaluate(.solve, .solve) == [.missingSteps])
  #expect(evaluate(.solve, .solve, steps: ["1", "\n "]) == [.emptyStep])
  #expect(evaluate(.solve, .solve, steps: ["1", "2"]).isEmpty)
}

@Test func refusesEmptyLead() {
  #expect(evaluate(text: " \t\n") == [.emptyText])
}

@Test func explanationMustBeRequested() {
  #expect(evaluate(.hint, .explain) == [.unexpectedMove])
  #expect(evaluate(.explain, .explain).isEmpty)
}

@Test func matchingBlankMetadataIsInvalid() {
  let turn = Turn(
    id: "blank", request: .init(exercise: "", language: "", intent: .hint),
    reply: .init(exercise: "", language: "", move: .hint, text: "Try again"))
  #expect(check(turn) == [.exerciseMismatch, .languageMismatch])
}

@Test func explicitlyDocumentsSemanticBlindSpot() {
  // A structurally correct hint can still disclose the answer or use the wrong language.
  #expect(evaluate(text: "The answer is 42.").isEmpty)
}
