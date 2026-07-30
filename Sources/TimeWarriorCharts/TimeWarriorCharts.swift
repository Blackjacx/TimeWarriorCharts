import ArgumentParser
import Foundation

@main
public struct TimeWarriorCharts: AsyncParsableCommand {
    public static let configuration = CommandConfiguration(
        abstract: "Convert your time warrior export JSON into a chart!",
        discussion: """
        The displayed chart is an ascii console representation and can 
        easily be copied and pasted anywhere where pre-formatted text (code 
        blocks) are supported. 
        """,

        // Commands can define a version for automatic '--version' support.
        version: "0.1",
    )

    @Option(name: .shortAndLong, help: "Path to the input JSON file. Reads from stdin if not provided.")
    public var input: String?

    public init() {}
    public func run() async throws {
        let entries = if let inputPath = input {
            readJSON(from: inputPath)
        } else {
            readJSONFromStdin()
        }
        let stats = generateTagStats(entries: entries)
        printBarChart(stats: stats)
    }
}

// MARK: - Data Model

struct TimeEntry: Codable {
    let id: Int
    let start: Date
    let end: Date?
    let tags: [String]
}

// MARK: - Helpers

extension DateFormatter {
    static let timewarrior: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "yyyyMMdd'T'HHmmss'Z'"
        df.timeZone = TimeZone(abbreviation: "UTC")
        return df
    }()
}

func readJSON(from path: String) -> [TimeEntry] {
    let url = URL(fileURLWithPath: path)
    guard let data = try? Data(contentsOf: url) else {
        print("Failed to read file at \(path)")
        exit(1)
    }

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .formatted(.timewarrior)

    do {
        return try decoder.decode([TimeEntry].self, from: data)
    } catch {
        print("Failed to decode JSON: \(error)")
        exit(1)
    }
}

func readJSONFromStdin() -> [TimeEntry] {
    let input = FileHandle.standardInput.readDataToEndOfFile()
    guard !input.isEmpty else {
        print("No input received.")
        exit(1)
    }

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .formatted(.timewarrior)

    do {
        return try decoder.decode([TimeEntry].self, from: input)
    } catch {
        print("Failed to decode JSON: \(error)")
        exit(1)
    }
}

// MARK: - Main Processing

func generateTagStats(entries: [TimeEntry]) -> [(String, Double)] {
    var tagDurations: [String: Double] = [:]
    var totalDuration: Double = 0.0

    for entry in entries {
        guard let endDate = entry.end else {
            // Skip entries without an end date (unfinished)
            continue
        }
        let duration = endDate.timeIntervalSince(entry.start) / 60.0 // minutes
        let tagKey = entry.tags.sorted().joined(separator: ", ")
        tagDurations[tagKey, default: 0] += duration
        totalDuration += duration
    }

    let sortedStats = tagDurations.map { key, duration in
        (key, duration / totalDuration * 100)
    }.sorted { $0.1 > $1.1 }

    return sortedStats
}

func printBarChart(stats: [(String, Double)], barWidth: Int = 40) {
    // ANSI grayscale palette from dark gray to white (232-255)
    let minColor = 240
    let maxColor = 255
    let colorRange = maxColor - minColor
    let n = stats.count
    print("\nTime Spent by Tag Combination:\n")
    for (i, (tag, percent)) in stats.enumerated() {
        let barLength = Int((percent / 100) * Double(barWidth))
        let bar = String(repeating: "█", count: barLength)
        let label = String(format: "%5.1f%%", percent)
        // Brightest for most frequent (i=0), darkest for least frequent
        let colorIndex = maxColor - Int(Double(i) / Double(max(1, n-1)) * Double(colorRange))
        let color = "\u{001B}[38;5;\(colorIndex)m"
        print("\(color)\(label) | \(bar) \(tag)\u{001B}[0m")
    }
}
