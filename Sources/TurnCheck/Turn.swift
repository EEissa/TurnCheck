import Foundation

/// A contract for a single recorded response. The expected side comes from trusted client state.
public struct Turn: Codable, Sendable {
  public enum Intent: String, Codable, Sendable {
    case hint, explain, solve
  }

  public enum Move: String, Codable, Sendable {
    case hint, explain, solve, clarify
  }

  public struct Request: Codable, Sendable {
    public let exercise: String
    public let language: String
    public let intent: Intent

    public init(exercise: String, language: String, intent: Intent) {
      self.exercise = exercise
      self.language = language
      self.intent = intent
    }
  }

  public struct Reply: Codable, Sendable {
    public let exercise: String
    public let language: String
    public let move: Move
    public let text: String
    public let steps: [String]

    public init(exercise: String, language: String, move: Move, text: String, steps: [String] = [])
    {
      self.exercise = exercise
      self.language = language
      self.move = move
      self.text = text
      self.steps = steps
    }
  }

  public let id: String
  public let request: Request
  public let reply: Reply

  public init(id: String, request: Request, reply: Reply) {
    self.id = id
    self.request = request
    self.reply = reply
  }
}
