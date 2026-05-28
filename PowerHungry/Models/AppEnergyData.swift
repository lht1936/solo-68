import Foundation
import SwiftUI

struct AppEnergyData: Identifiable, Codable, Equatable {
    let id = UUID()
    let pid: Int32
    let name: String
    let displayName: String
    let bundleIdentifier: String?
    var cpuEnergy: Double
    var gpuEnergy: Double
    var networkWakeups: Int
    var packageWakeups: Int
    var cpuTime: Double
    var gpuTime: Double
    var bytesReceived: UInt64
    var bytesSent: UInt64
    var energyImpact: Double
    var sampleCount: Int
    var isOwnProcess: Bool
    var icon: NSImage?
    
    enum CodingKeys: String, CodingKey {
        case pid, name, displayName, bundleIdentifier, cpuEnergy, gpuEnergy
        case networkWakeups, packageWakeups, cpuTime, gpuTime
        case bytesReceived, bytesSent, energyImpact, sampleCount, isOwnProcess
    }
    
    static func == (lhs: AppEnergyData, rhs: AppEnergyData) -> Bool {
        lhs.id == rhs.id
    }
    
    var totalEnergy: Double {
        cpuEnergy + gpuEnergy + Double(networkWakeups) * 0.1 + Double(packageWakeups) * 0.5
    }
    
    mutating func accumulate(from sample: TaskSample) {
        cpuEnergy += sample.cpuEnergy
        gpuEnergy += sample.gpuEnergy
        networkWakeups += sample.networkWakeups
        packageWakeups += sample.packageWakeups
        cpuTime += sample.cpuTime
        gpuTime += sample.gpuTime
        bytesReceived += sample.bytesReceived
        bytesSent += sample.bytesSent
        energyImpact += sample.energyImpact
        sampleCount += 1
    }
    
    var averageEnergyImpact: Double {
        sampleCount > 0 ? energyImpact / Double(sampleCount) : 0
    }
    
    var averageCpuEnergy: Double {
        sampleCount > 0 ? cpuEnergy / Double(sampleCount) : 0
    }
    
    var averageGpuEnergy: Double {
        sampleCount > 0 ? gpuEnergy / Double(sampleCount) : 0
    }
}

struct TaskSample {
    let pid: Int32
    let name: String
    let cpuEnergy: Double
    let gpuEnergy: Double
    let networkWakeups: Int
    let packageWakeups: Int
    let cpuTime: Double
    let gpuTime: Double
    let bytesReceived: UInt64
    let bytesSent: UInt64
    let energyImpact: Double
}

enum RankingCategory: String, CaseIterable, Identifiable {
    case totalEnergy
    case cpuEnergy
    case gpuEnergy
    case networkWakeups
    case packageWakeups
    case energyImpact
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .totalEnergy: return "综合能耗"
        case .cpuEnergy: return "CPU能耗"
        case .gpuEnergy: return "GPU能耗"
        case .networkWakeups: return "网络唤醒"
        case .packageWakeups: return "Package唤醒"
        case .energyImpact: return "能耗影响"
        }
    }
    
    var systemImage: String {
        switch self {
        case .totalEnergy: return "bolt.fill"
        case .cpuEnergy: return "cpu.fill"
        case .gpuEnergy: return "display.trianglebadge.exclamationmark"
        case .networkWakeups: return "network"
        case .packageWakeups: return "wake"
        case .energyImpact: return "flame.fill"
        }
    }
}
