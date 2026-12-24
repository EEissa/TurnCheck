# TurnCheck

**Replay structured AI tutor responses in Swift. Catch the wrong exercise, language tag or answer format before it reaches a learner.**

A tutor can return valid JSON and still solve the wrong exercise. TurnCheck compares each recorded reply with the request your app actually made. Run a small fixture suite in CI or use the same rules inside an iOS app. No network, model, API key or third-party dependencies.

## Try it in a minute

With Swift 6 on macOS, run these from the repository root.

```sh
swift test
swift run turncheck Examples/passing.jsonl
swift run turncheck Examples/regressions.jsonl
```

The second fixture deliberately fails with exit code 1.

```text
PASS  egyptian-hint
FAIL  stale-page  exercise_mismatch, language_mismatch
FAIL  premature-solution  unexpected_move, unexpected_steps
1 passed, 2 failed
```

For machine-readable results use `swift run turncheck --json Examples/passing.jsonl`. Use `-` as the file name to read standard input.

## One case, two separate sources of truth

Capture the request **before calling the model**. Use the exercise ID and help language from your app, even if the interface is in a different language. Map the model output into the reply fields. If you take both sides from the model, a stale response can agree with itself.

```json
{
  "id": "stale-page",
  "request": { "exercise": "sum-4", "language": "fr", "intent": "explain" },
  "reply": {
    "exercise": "sum-3",
    "language": "en",
    "move": "explain",
    "text": "Start with the tens.",
    "steps": []
  }
}
```

The example is expanded for readability. Put each case on one line in a UTF-8 JSONL file. Use unique IDs of 1–80 ASCII letters, digits, dots, underscores or hyphens. All fields are required. Unknown extra fields are ignored. Use synthetic or de-identified examples, never raw learner logs.

## Rules

| Check | Expected behavior |
| --- | --- |
| Exercise | Nonblank ID matching the selected exercise. |
| Language | Nonblank declared help language. Case is ignored, region is preserved. |
| Intent | A hint, explanation or solution (`hint`, `explain`, `solve`) matches the requested intent. A `clarify` reply is always allowed. |
| Text | At least one non-whitespace character. |
| Steps | Only an explicitly requested solution may include steps. It needs at least one step and every step must contain text. |

Input errors stop the run with exit code **2** and no partial report. Valid input returns **0** if all cases pass or **1** if any contract fails. Output contains case IDs and rule names only. The CLI reads the batch into memory and is meant for small regression suites.

## Use the library

In Xcode add this package and select the **TurnCheck** library product. The library targets iOS 16+ and macOS 13+. The CLI and library use the same pure function.

```swift
import TurnCheck

let turn = Turn(
    id: "hint-1",
    request: .init(exercise: "p1", language: "en", intent: .hint),
    reply: .init(exercise: "p1", language: "en", move: .solve,
                 text: "Here is the result.", steps: ["12 + 4 = 16"])
)
let failures = check(turn) // [.unexpectedMove, .unexpectedSteps]
```

## Where this check stops

A reply tagged as a hint could say “The answer is 42.” That passes if its metadata and shape are valid. The [test suite](Tests/TurnCheckTests/RulesTests.swift) includes that counterexample. Semantic evaluation needs separate labeled examples and human judgment. TurnCheck does not identify spoken language, grade correctness or run a model on the device.

All fixtures are synthetic. This is an independent demonstration built for this repository.
