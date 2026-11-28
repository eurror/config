import Foundation
import IOKit
import Metal

struct Metric: Encodable {
    let title: String
    let formattedValue: String
    let normalizedValue: Double?
}

struct Snapshot: Encodable {
    let title: String
    let symbol: String
    let metricsBarValue: String
    let metrics: [Metric]
    let lastUpdatedDate: String
}

struct PerformanceStatistics {
    let deviceUtilizationPercent: Double
    let rendererUtilizationPercent: Double
    let tilerUtilizationPercent: Double
    let inUseMemoryBytes: Double
    let allocatedMemoryBytes: Double
}

struct AppleGPU {
    let chipDescription: String
    let workingSetBudgetBytes: Double
    private let service: io_service_t

    init?() {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AGXAccelerator"))
        guard service != IO_OBJECT_NULL, let device = MTLCreateSystemDefaultDevice() else { return nil }
        self.service = service
        workingSetBudgetBytes = Double(device.recommendedMaxWorkingSetSize)
        if let coreCount = AppleGPU.registryProperty(service, "gpu-core-count") as? NSNumber {
            chipDescription = "\(device.name) · \(coreCount) cores"
        } else {
            chipDescription = device.name
        }
    }

    func readPerformanceStatistics() -> PerformanceStatistics? {
        guard let statistics = AppleGPU.registryProperty(service, "PerformanceStatistics") as? [String: Any] else { return nil }
        func number(_ key: String) -> Double? { (statistics[key] as? NSNumber)?.doubleValue }
        guard
            let deviceUtilization = number("Device Utilization %"),
            let rendererUtilization = number("Renderer Utilization %"),
            let tilerUtilization = number("Tiler Utilization %"),
            let inUseMemory = number("In use system memory"),
            let allocatedMemory = number("Alloc system memory")
        else { return nil }
        return PerformanceStatistics(
            deviceUtilizationPercent: deviceUtilization,
            rendererUtilizationPercent: rendererUtilization,
            tilerUtilizationPercent: tilerUtilization,
            inUseMemoryBytes: inUseMemory,
            allocatedMemoryBytes: allocatedMemory
        )
    }

    private static func registryProperty(_ service: io_service_t, _ key: String) -> Any? {
        IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue()
    }
}

func formatPercent(_ percent: Double) -> String {
    "\(Int(percent.rounded()))%"
}

func formatGigabytes(_ bytes: Double) -> String {
    String(format: "%.1f", bytes / 1_073_741_824)
}

func percentMetric(_ title: String, _ percent: Double) -> Metric {
    Metric(title: title, formattedValue: formatPercent(percent), normalizedValue: percent / 100)
}

func makeSnapshot(gpu: AppleGPU, statistics: PerformanceStatistics, date: String) -> Snapshot {
    let budget = gpu.workingSetBudgetBytes
    return Snapshot(
        title: "GPU",
        symbol: "memorychip.fill",
        metricsBarValue: formatPercent(statistics.deviceUtilizationPercent),
        metrics: [
            percentMetric("Utilization", statistics.deviceUtilizationPercent),
            percentMetric("Renderer", statistics.rendererUtilizationPercent),
            percentMetric("Tiler", statistics.tilerUtilizationPercent),
            Metric(
                title: "Memory in use",
                formattedValue: "\(formatGigabytes(statistics.inUseMemoryBytes)) / \(formatGigabytes(budget)) GB",
                normalizedValue: statistics.inUseMemoryBytes / budget
            ),
            Metric(
                title: "Memory allocated",
                formattedValue: "\(formatGigabytes(statistics.allocatedMemoryBytes)) GB",
                normalizedValue: statistics.allocatedMemoryBytes / budget
            ),
            Metric(title: "Chip", formattedValue: gpu.chipDescription, normalizedValue: nil),
        ],
        lastUpdatedDate: date
    )
}

func printError(_ message: String) {
    FileHandle.standardError.write(Data("runcat-gpu: \(message)\n".utf8))
}

let refreshIntervalSeconds = CommandLine.arguments.dropFirst().first.flatMap(Double.init) ?? 2
guard refreshIntervalSeconds > 0 else {
    printError("refresh interval must be a positive number of seconds")
    exit(64)
}

guard let gpu = AppleGPU() else {
    printError("no Apple Silicon GPU (AGXAccelerator) found")
    exit(1)
}

let outputURL = ProcessInfo.processInfo.environment["RUNCAT_OUT_FILE"].map { URL(fileURLWithPath: $0) }
    ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".runcat/gpu.json")

do {
    try FileManager.default.createDirectory(at: outputURL.deletingLastPathComponent(), withIntermediateDirectories: true)
} catch {
    printError("cannot create \(outputURL.deletingLastPathComponent().path): \(error.localizedDescription)")
    exit(1)
}

let encoder = JSONEncoder()
let dateFormatter = ISO8601DateFormatter()

while true {
    if let statistics = gpu.readPerformanceStatistics() {
        let snapshot = makeSnapshot(gpu: gpu, statistics: statistics, date: dateFormatter.string(from: Date()))
        do {
            try encoder.encode(snapshot).write(to: outputURL, options: .atomic)
        } catch {
            printError("cannot write \(outputURL.path): \(error.localizedDescription)")
        }
    } else {
        printError("PerformanceStatistics unavailable")
    }
    Thread.sleep(forTimeInterval: refreshIntervalSeconds)
}
