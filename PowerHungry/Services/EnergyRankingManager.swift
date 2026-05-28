import Foundation
import Combine
import AppKit

class EnergyRankingManager: ObservableObject {
    static let shared = EnergyRankingManager()
    
    @Published var appData: [String: AppEnergyData] = [:]
    @Published var sortedApps: [AppEnergyData] = []
    @Published var selectedCategory: RankingCategory = .totalEnergy
    @Published var lastUpdate: Date?
    @Published var totalSystemEnergy: Double = 0
    @Published var topOffender: AppEnergyData?
    
    private var cancellables: Set<AnyCancellable> = []
    private let metadataService = AppMetadataService.shared
    private let ownPID = ProcessInfo.processInfo.processIdentifier
    
    private init() {
        setupBindings()
    }
    
    private func setupBindings() {
        PowerMetricsService.shared.$samples
            .sink { [weak self] newSamples in
                self?.processNewSamples(newSamples)
            }
            .store(in: &cancellables)
        
        $selectedCategory
            .sink { [weak self] _ in
                self?.sortApps()
            }
            .store(in: &cancellables)
    }
    
    private func processNewSamples(_ samples: [TaskSample]) {
        guard !samples.isEmpty else { return }
        
        for sample in samples {
            let metadata = metadataService.getMetadata(for: sample.pid, processName: sample.name)
            
            let key = metadata.bundleID ?? sample.name
            
            if var existing = appData[key] {
                existing.accumulate(from: sample)
                appData[key] = existing
            } else {
                let isOwn = sample.pid == ownPID
                let newData = AppEnergyData(
                    pid: sample.pid,
                    name: sample.name,
                    displayName: metadata.displayName,
                    bundleIdentifier: metadata.bundleID,
                    cpuEnergy: sample.cpuEnergy,
                    gpuEnergy: sample.gpuEnergy,
                    networkWakeups: sample.networkWakeups,
                    packageWakeups: sample.packageWakeups,
                    cpuTime: sample.cpuTime,
                    gpuTime: sample.gpuTime,
                    bytesReceived: sample.bytesReceived,
                    bytesSent: sample.bytesSent,
                    energyImpact: sample.energyImpact,
                    sampleCount: 1,
                    isOwnProcess: isOwn,
                    icon: metadata.icon
                )
                appData[key] = newData
            }
        }
        
        lastUpdate = Date()
        calculateTotalEnergy()
        sortApps()
        updateTopOffender()
    }
    
    private func calculateTotalEnergy() {
        totalSystemEnergy = appData.values.reduce(0.0) { $0 + $1.totalEnergy }
    }
    
    private func sortApps() {
        sortedApps = appData.values.sorted { app1, app2 in
            switch selectedCategory {
            case .totalEnergy:
                return app1.totalEnergy > app2.totalEnergy
            case .cpuEnergy:
                return app1.averageCpuEnergy > app2.averageCpuEnergy
            case .gpuEnergy:
                return app1.averageGpuEnergy > app2.averageGpuEnergy
            case .networkWakeups:
                return app1.networkWakeups > app2.networkWakeups
            case .packageWakeups:
                return app1.packageWakeups > app2.packageWakeups
            case .energyImpact:
                return app1.averageEnergyImpact > app2.averageEnergyImpact
            }
        }
    }
    
    private func updateTopOffender() {
        topOffender = sortedApps.first { !$0.isOwnProcess }
    }
    
    func resetData() {
        appData.removeAll()
        sortedApps.removeAll()
        totalSystemEnergy = 0
        topOffender = nil
        lastUpdate = nil
        PowerMetricsService.shared.samples.removeAll()
        PowerMetricsService.shared.sampleCount = 0
        metadataService.clearCache()
    }
    
    func energyPercentage(for app: AppEnergyData) -> Double {
        guard totalSystemEnergy > 0 else { return 0 }
        return (app.totalEnergy / totalSystemEnergy) * 100
    }
    
    func getAppsForCategory(_ category: RankingCategory, limit: Int = 10) -> [AppEnergyData] {
        let sorted: [AppEnergyData]
        
        switch category {
        case .totalEnergy:
            sorted = appData.values.sorted { $0.totalEnergy > $1.totalEnergy }
        case .cpuEnergy:
            sorted = appData.values.sorted { $0.averageCpuEnergy > $1.averageCpuEnergy }
        case .gpuEnergy:
            sorted = appData.values.sorted { $0.averageGpuEnergy > $1.averageGpuEnergy }
        case .networkWakeups:
            sorted = appData.values.sorted { $0.networkWakeups > $1.networkWakeups }
        case .packageWakeups:
            sorted = appData.values.sorted { $0.packageWakeups > $1.packageWakeups }
        case .energyImpact:
            sorted = appData.values.sorted { $0.averageEnergyImpact > $1.averageEnergyImpact }
        }
        
        return Array(sorted.prefix(limit))
    }
}
