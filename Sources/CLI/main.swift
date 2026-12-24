import Foundation
import TurnCheck

func stop(_ message: String) -> Never {
  FileHandle.standardError.write(Data(("turncheck: " + message + "\n").utf8))
  exit(2)
}

struct ResultRow: Encodable {
  let id: String
  let violations: [Violation]
}

let args = Array(CommandLine.arguments.dropFirst())
let usage = "usage: turncheck [--json] <file.jsonl | ->"
if args == ["--help"] {
  print(usage)
  exit(0)
}
let json = args.first == "--json"
guard args.count == (json ? 2 : 1), let file = args.last,
  file == "-" || !file.hasPrefix("-")
else { stop(usage) }

let data: Data
do {
  data =
    try file == "-"
    ? FileHandle.standardInput.readToEnd() ?? Data()
    : Data(contentsOf: URL(fileURLWithPath: file))
} catch { stop("cannot read input") }
guard let input = String(data: data, encoding: .utf8) else { stop("expected UTF-8") }

var ids = Set<String>()
var rows = [ResultRow]()
let decoder = JSONDecoder()
for (index, line) in input.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
  .enumerated()
{
  if line.allSatisfy(\.isWhitespace) { continue }
  guard let turn = try? decoder.decode(Turn.self, from: Data(line.utf8)) else {
    stop("line \(index + 1): invalid turn, check required fields and enum values")
  }
  guard turn.id.range(of: #"^[a-zA-Z0-9._-]{1,80}\z"#, options: .regularExpression) != nil,
    ids.insert(turn.id).inserted
  else {
    stop("line \(index + 1): invalid or duplicate id")
  }
  rows.append(ResultRow(id: turn.id, violations: check(turn)))
}
guard !rows.isEmpty else { stop("no turns found") }
let failed = rows.filter { !$0.violations.isEmpty }.count
if json {
  let encoder = JSONEncoder()
  encoder.outputFormatting = [.sortedKeys]
  print(String(decoding: try encoder.encode(rows), as: UTF8.self))
} else {
  for row in rows {
    let messages = row.violations.map(\.rawValue).joined(separator: ", ")
    print(messages.isEmpty ? "PASS  \(row.id)" : "FAIL  \(row.id)  \(messages)")
  }
  print("\(rows.count - failed) passed, \(failed) failed")
}
exit(failed == 0 ? 0 : 1)
