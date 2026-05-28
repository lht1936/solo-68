import SwiftUI

struct EnergyRankingRow: View {
    let app: AppEnergyData
    let rank: Int
    let category: RankingCategory
    let energyPercentage: Double
    
    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            rankBadge
            
            appIcon
            
            VStack(alignment: .leading, spacing: 4) {
                appName
                energyBar
            }
            
            Spacer()
            
            valueDisplay
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(rowBackground)
        .cornerRadius(10)
    }
    
    private var rankBadge: some View {
        ZStack {
            Circle()
                .fill(rankColor)
                .frame(width: 32, height: 32)
            
            Text("\(rank)")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
        }
    }
    
    private var appIcon: some View {
        Group {
            if let icon = app.icon {
                Image(nsImage: icon)
                    .resizable()
                    .frame(width: 40, height: 40)
            } else {
                Image(systemName: "app.dashed")
                    .resizable()
                    .frame(width: 40, height: 40)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var appName: some View {
        HStack(spacing: 4) {
            Text(app.displayName)
                .font(.system(size: 14, weight: .semibold))
            
            if app.isOwnProcess {
                Text("(本应用)")
                    .font(.system(size: 10))
                    .foregroundColor(.blue)
            }
        }
    }
    
    private var energyBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 8)
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(barColor)
                    .frame(width: geometry.size.width * CGFloat(min(energyPercentage / 100, 1.0)), height: 8)
                    .animation(.easeInOut(duration: 0.3), value: energyPercentage)
            }
        }
        .frame(height: 8)
    }
    
    private var valueDisplay: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(formattedValue)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.primary)
            
            Text(subtitle)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .frame(minWidth: 100, alignment: .trailing)
    }
    
    private var formattedValue: String {
        switch category {
        case .totalEnergy, .cpuEnergy, .gpuEnergy:
            let value = category == .totalEnergy ? app.totalEnergy :
                       category == .cpuEnergy ? app.averageCpuEnergy : app.averageGpuEnergy
            return String(format: "%.1f mW", value)
        case .energyImpact:
            return String(format: "%.1f", app.averageEnergyImpact)
        case .networkWakeups, .packageWakeups:
            let count = category == .networkWakeups ? app.networkWakeups : app.packageWakeups
            return "\(count)"
        }
    }
    
    private var subtitle: String {
        switch category {
        case .totalEnergy:
            return String(format: "%.1f%%", energyPercentage)
        case .cpuEnergy:
            return String(format: "CPU: %.0f ms", app.cpuTime)
        case .gpuEnergy:
            return String(format: "GPU: %.0f ms", app.gpuTime)
        case .energyImpact:
            return "能耗影响"
        case .networkWakeups:
            return String(format: "↓%.1fMB ↑%.1fMB",
                         Double(app.bytesReceived) / 1024 / 1024,
                         Double(app.bytesSent) / 1024 / 1024)
        case .packageWakeups:
            return "Package唤醒"
        }
    }
    
    private var rankColor: Color {
        switch rank {
        case 1: return .red
        case 2: return .orange
        case 3: return .yellow
        default: return .gray.opacity(0.6)
        }
    }
    
    private var barColor: Color {
        if energyPercentage > 50 {
            return .red
        } else if energyPercentage > 25 {
            return .orange
        } else if energyPercentage > 10 {
            return .yellow
        } else {
            return .green
        }
    }
    
    private var rowBackground: Color {
        app.isOwnProcess ? Color.blue.opacity(0.05) : Color.clear
    }
}
