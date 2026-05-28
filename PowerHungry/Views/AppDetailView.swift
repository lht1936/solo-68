import SwiftUI

struct AppDetailView: View {
    let app: AppEnergyData
    let energyPercentage: Double
    
    @EnvironmentObject private var rankingManager: EnergyRankingManager
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerSection
                
                Divider()
                
                energyBreakdownSection
                
                Divider()
                
                networkSection
                
                Divider()
                
                wakeupSection
                
                Divider()
                
                performanceSection
            }
            .padding(20)
        }
    }
    
    private var headerSection: some View {
        HStack(spacing: 16) {
            if let icon = app.icon {
                Image(nsImage: icon)
                    .resizable()
                    .frame(width: 64, height: 64)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(app.displayName)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    if app.isOwnProcess {
                        Text("本应用")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.2))
                            .foregroundColor(.blue)
                            .clipShape(Capsule())
                    }
                }
                
                Text("PID: \(app.pid)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if let bundleID = app.bundleIdentifier {
                    Text(bundleID)
                        .font(.caption2)
                        .foregroundColor(.secondary.opacity(0.5))
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(String(format: "%.1f%%", energyPercentage))
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(energyPercentage > 25 ? .red : .primary)
                
                Text("系统能耗占比")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var energyBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "bolt.fill")
                    .foregroundColor(.yellow)
                
                Text("能耗明细")
                    .font(.headline)
            }
            
            HStack(spacing: 16) {
                EnergyBarView(
                    label: "CPU能耗",
                    value: app.averageCpuEnergy,
                    maxValue: max(app.averageCpuEnergy, app.averageGpuEnergy, 1),
                    color: .red,
                    unit: "mW"
                )
                
                EnergyBarView(
                    label: "GPU能耗",
                    value: app.averageGpuEnergy,
                    maxValue: max(app.averageCpuEnergy, app.averageGpuEnergy, 1),
                    color: .blue,
                    unit: "mW"
                )
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("综合能耗")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(String(format: "%.1f mW", app.totalEnergy))
                        .font(.title2)
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("能耗影响系数")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(String(format: "%.1f", app.averageEnergyImpact))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
            }
            .padding()
            .background(Color.orange.opacity(0.1))
            .cornerRadius(10)
        }
    }
    
    private var networkSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "network")
                    .foregroundColor(.cyan)
                
                Text("网络活动")
                    .font(.headline)
            }
            
            HStack(spacing: 20) {
                NetworkStatView(
                    label: "网络唤醒次数",
                    value: Double(app.networkWakeups),
                    icon: "bell.fill",
                    color: .purple
                )
                
                NetworkStatView(
                    label: "下载数据",
                    value: Double(app.bytesReceived),
                    icon: "arrow.down.circle.fill",
                    color: .green,
                    unit: "MB"
                )
                
                NetworkStatView(
                    label: "上传数据",
                    value: Double(app.bytesSent),
                    icon: "arrow.up.circle.fill",
                    color: .blue,
                    unit: "MB"
                )
            }
        }
    }
    
    private var wakeupSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "alarm.fill")
                    .foregroundColor(.orange)
                
                Text("系统唤醒")
                    .font(.headline)
            }
            
            HStack(spacing: 20) {
                WakeupStatView(
                    label: "Package唤醒",
                    value: app.packageWakeups,
                    description: "导致CPU Package从低功耗状态唤醒",
                    color: .red
                )
                
                WakeupStatView(
                    label: "采样次数",
                    value: app.sampleCount,
                    description: "数据采集样本数",
                    color: .gray
                )
            }
        }
    }
    
    private var performanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "gauge")
                    .foregroundColor(.green)
                
                Text("性能数据")
                    .font(.headline)
            }
            
            HStack(spacing: 20) {
                PerformanceStatView(
                    label: "CPU时间",
                    value: app.cpuTime,
                    unit: "ms",
                    color: .red
                )
                
                PerformanceStatView(
                    label: "GPU时间",
                    value: app.gpuTime,
                    unit: "ms",
                    color: .blue
                )
            }
        }
    }
}

struct EnergyBarView: View {
    let label: String
    let value: Double
    let maxValue: Double
    let color: Color
    let unit: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color.opacity(0.2))
                        .frame(height: 24)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geometry.size.width * CGFloat(min(value / maxValue, 1.0)), height: 24)
                }
            }
            .frame(height: 24)
            
            Text(String(format: "%.1f %@", value, unit))
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
    }
}

struct NetworkStatView: View {
    let label: String
    let value: Double
    let icon: String
    let color: Color
    var unit: String = "次"
    
    var displayValue: String {
        if unit == "MB" {
            return String(format: "%.2f %@", value / 1024 / 1024, unit)
        }
        return String(format: "%.0f %@", value, unit)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .foregroundColor(color)
                
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(displayValue)
                .font(.title3)
                .fontWeight(.bold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct WakeupStatView: View {
    let label: String
    let value: Int
    let description: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("\(value)")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(description)
                .font(.caption2)
                .foregroundColor(.secondary.opacity(0.5))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PerformanceStatView: View {
    let label: String
    let value: Double
    let unit: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(String(format: "%.0f %@", value, unit))
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
