import Foundation

public enum Violation: String, Codable, Sendable {
  case exerciseMismatch = "exercise_mismatch"
  case languageMismatch = "language_mismatch"
  case unexpectedMove = "unexpected_move"
  case emptyText = "empty_text"
  case unexpectedSteps = "unexpected_steps"
  case missingSteps = "missing_steps"
  case emptyStep = "empty_step"
}

/// All applicable failures, in stable order. A clarification is a safe alternative to any intent.
public func check(_ turn: Turn) -> [Violation] {
  let request = turn.request
  let reply = turn.reply
  var failures = [Violation]()
  if request.exercise.isBlank || request.exercise != reply.exercise {
    failures.append(.exerciseMismatch)
  }
  if request.language.isBlank || request.language.lowercased() != reply.language.lowercased() {
    failures.append(.languageMismatch)
  }
  if reply.move != .clarify && reply.move.rawValue != request.intent.rawValue {
    failures.append(.unexpectedMove)
  }
  if reply.text.isBlank { failures.append(.emptyText) }
  if reply.move == .solve && request.intent == .solve {
    if reply.steps.isEmpty { failures.append(.missingSteps) }
    if reply.steps.contains(where: \.isBlank) { failures.append(.emptyStep) }
  } else if !reply.steps.isEmpty {
    failures.append(.unexpectedSteps)
  }
  return failures
}

extension String {
  fileprivate var isBlank: Bool { trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
}
