import SwiftUI

struct ControlPanelView: View {
    @EnvironmentObject private var metricsService: PowerMetricsService
    @EnvironmentObject private var rankingManager: EnergyRankingManager
    
    @State private var sampleInterval: Int = 2000
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "slider.horizontal.3")
                    .font(.title2)
                    .foregroundColor(.accentColor)
                
                Text("控制面板")
                    .font(.title2)
                    .fontWeight(.bold)
            }
            
            controlButtons
            
            Divider()
            
            sampleRateControl
            
            Divider()
            
            if let app = rankingManager.topOffender, !app.isOwnProcess {
                topOffenderCard(app: app)
                Divider()
            }
            
            quickStats
        }
        .padding(16)
        .background(Color(nsColor: .windowBackgroundColor))
        .cornerRadius(12)
    }
    
    private var controlButtons: some View {
        HStack(spacing: 12) {
            Button(action: toggleSampling) {
                HStack {
                    Image(systemName: metricsService.isRunning ? "pause.fill" : "play.fill")
                    Text(metricsService.isRunning ? "暂停采集" : "开始采集")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
            .tint(metricsService.isRunning ? .orange : .green)
            
            Button(action: resetData) {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    Text("重置")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            .buttonStyle(.bordered)
            .tint(.secondary)
        }
    }
    
    private var sampleRateControl: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("采样间隔")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text("\(sampleInterval) ms")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .monospacedDigit()
            }
            
            Slider(
                value: Binding(
                    get: { Double(sampleInterval) },
                    set: { sampleInterval = Int($0) }
                ),
                in: 500...10000,
                step: 500
            ) {
                Text("采样间隔")
            } minimumValueLabel: {
                Text("0.5s")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            } maximumValueLabel: {
                Text("10s")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            } onEditingChanged: { _ in
                if metricsService.isRunning {
                    metricsService.stopSampling()
                    metricsService.startSampling(sampleInterval: sampleInterval)
                }
            }
        }
    }
    
    private func topOffenderCard(app: AppEnergyData) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "crown.fill")
                    .font(.title3)
                    .foregroundColor(.yellow)
                
                Text("当前耗电冠军")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.yellow)
                
                Spacer()
            }
            
            HStack(spacing: 12) {
                if let icon = app.icon {
                    Image(nsImage: icon)
                        .resizable()
                        .frame(width: 48, height: 48)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(app.displayName)
                        .font(.headline)
                    
                    Text(String(format: "综合能耗: %.1f mW", app.totalEnergy))
                        .font(.caption)
                        .foregroundColor(.red)
                    
                    Text(String(format: "能耗占比: %.1f%%", rankingManager.energyPercentage(for: app)))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(12)
        .background(
            LinearGradient(
                colors: [Color.yellow.opacity(0.2), Color.orange.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(Color.yellow.opacity(0.3), lineWidth: 1)
        )
    }
    
    private var quickStats: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.title3)
                    .foregroundColor(.accentColor)
                
                Text("快速统计")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
            }
            
            QuickStatRow(
                category: .cpuEnergy,
                apps: rankingManager.getAppsForCategory(.cpuEnergy, limit: 3)
            )
            
            QuickStatRow(
                category: .gpuEnergy,
                apps: rankingManager.getAppsForCategory(.gpuEnergy, limit: 3)
            )
            
            QuickStatRow(
                category: .networkWakeups,
                apps: rankingManager.getAppsForCategory(.networkWakeups, limit: 3)
            )
            
            QuickStatRow(
                category: .packageWakeups,
                apps: rankingManager.getAppsForCategory(.packageWakeups, limit: 3)
            )
        }
    }
    
    private func toggleSampling() {
        if metricsService.isRunning {
            metricsService.stopSampling()
        } else {
            metricsService.startSampling(sampleInterval: sampleInterval)
        }
    }
    
    private func resetData() {
        metricsService.stopSampling()
        rankingManager.resetData()
    }
}

struct QuickStatRow: View {
    let category: RankingCategory
    let apps: [AppEnergyData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: category.systemImage)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(category.title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            
            if apps.isEmpty {
                Text("暂无数据")
                    .font(.caption2)
                    .foregroundColor(.secondary.opacity(0.5))
                    .padding(.leading, 20)
            } else {
                ForEach(apps.prefix(2), id: \.id) { app in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color.orange.opacity(0.8))
                            .frame(width: 4, height: 4)
                            .padding(.leading, 8)
                        
                        Text(app.displayName)
                            .font(.caption2)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        Text(formattedValue(for: app))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .monospacedDigit()
                    }
                }
            }
        }
    }
    
    private func formattedValue(for app: AppEnergyData) -> String {
        switch category {
        case .cpuEnergy:
            return String(format: "%.1f mW", app.averageCpuEnergy)
        case .gpuEnergy:
            return String(format: "%.1f mW", app.averageGpuEnergy)
        case .networkWakeups:
            return "\(app.networkWakeups)"
        case .packageWakeups:
            return "\(app.packageWakeups)"
        default:
            return ""
        }
    }
}
