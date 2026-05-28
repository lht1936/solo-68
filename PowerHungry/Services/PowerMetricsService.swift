import Foundation
import AppKit
import Combine

class PowerMetricsService: ObservableObject {
    static let shared = PowerMetricsService()
    
    @Published var isRunning = false
    @Published var samples: [TaskSample] = []
    @Published var lastError: String?
    @Published var sampleCount = 0
    
    private var process: Process?
    private var outputPipe: Pipe?
    private var outputData = Data()
    private let sampleQueue = DispatchQueue(label: "com.powerhungry.sampling", qos: .userInitiated)
    
    private init() {}
    
    func startSampling(sampleInterval: Int = 2000) {
        guard !isRunning else { return }
        
        outputData = Data()
        sampleCount = 0
        samples.removeAll()
        
        process = Process()
        process?.executableURL = URL(fileURLWithPath: "/usr/bin/powermetrics")
        
        process?.arguments = [
            "-s", "tasks,gpu_power,network,cpu_power",
            "-i", "\(sampleInterval)",
            "-f", "plist",
            "-b", "1",
            "--show-process-gpu",
            "--show-process-netstats",
            "--show-process-energy",
            "--show-process-io"
        ]
        
        outputPipe = Pipe()
        process?.standardOutput = outputPipe
        
        outputPipe?.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            self?.handleOutputData(data)
        }
        
        NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.stopSampling()
        }
        
        do {
            try process?.run()
            isRunning = true
            lastError = nil
        } catch {
            lastError = "启动powermetrics失败: \(error.localizedDescription)\n请确保已授予管理员权限。"
            isRunning = false
        }
    }
    
    func stopSampling() {
        process?.terminate()
        process?.waitUntilExit()
        process = nil
        outputPipe = nil
        isRunning = false
    }
    
    private func handleOutputData(_ data: Data) {
        outputData.append(data)
        
        while let range = outputData.range(of: Data([0])) {
            let plistData = outputData.subdata(in: 0..<range.lowerBound)
            outputData.removeSubrange(0...range.lowerBound)
            
            if !plistData.isEmpty {
                parsePlistData(plistData)
            }
        }
    }
    
    private func parsePlistData(_ data: Data) {
        sampleQueue.async { [weak self] in
            do {
                let plist = try PropertyListSerialization.propertyList(
                    from: data,
                    options: [],
                    format: nil
                )
                
                guard let dict = plist as? [String: Any] else { return }
                
                var newSamples: [TaskSample] = []
                
                if let tasks = dict["tasks"] as? [[String: Any]] {
                    for task in tasks {
                        if let sample = self?.parseTask(task) {
                            newSamples.append(sample)
                        }
                    }
                }
                
                DispatchQueue.main.async {
                    self?.samples.append(contentsOf: newSamples)
                    self?.sampleCount += 1
                }
            } catch {
                DispatchQueue.main.async {
                    self?.lastError = "解析数据失败: \(error.localizedDescription)"
                }
            }
        }
    }
    
    private func parseTask(_ task: [String: Any]) -> TaskSample? {
        guard let pid = task["pid"] as? Int32,
              let name = task["name"] as? String else {
            return nil
        }
        
        let cpuEnergy = (task["cpu_energy"] as? Double) ?? 0
        let gpuEnergy = (task["gpu_energy"] as? Double) ?? 0
        let networkWakeups = (task["network_wakeups"] as? Int) ?? 0
        let packageWakeups = (task["package_wakeups"] as? Int) ?? 0
        let cpuTime = (task["cpu_time_ms"] as? Double) ?? 0
        let gpuTime = (task["gpu_time_ms"] as? Double) ?? 0
        let bytesReceived = (task["bytes_received"] as? UInt64) ?? 0
        let bytesSent = (task["bytes_sent"] as? UInt64) ?? 0
        let energyImpact = (task["energy_impact"] as? Double) ?? 0
        
        return TaskSample(
            pid: pid,
            name: name,
            cpuEnergy: cpuEnergy,
            gpuEnergy: gpuEnergy,
            networkWakeups: networkWakeups,
            packageWakeups: packageWakeups,
            cpuTime: cpuTime,
            gpuTime: gpuTime,
            bytesReceived: bytesReceived,
            bytesSent: bytesSent,
            energyImpact: energyImpact
        )
    }
}
