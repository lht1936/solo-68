import SwiftUI

struct PowerHungryListView: View {
    @EnvironmentObject private var rankingManager: EnergyRankingManager
    @EnvironmentObject private var metricsService: PowerMetricsService
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            
            if metricsService.lastError != nil {
                errorView
            }
            
            if rankingManager.sortedApps.isEmpty {
                emptyStateView
            } else {
                rankingListView
            }
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 12) {
            HStack {
                Label("耗电凶手榜", systemImage: "bolt.fill")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                statusBadge
            }
            
            categoryPicker
            
            if rankingManager.lastUpdate != nil {
                statsBar
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [Color.orange.opacity(0.1), Color.red.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
    
    private var statusBadge: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(metricsService.isRunning ? Color.green : Color.red)
                .frame(width: 8, height: 8)
                .shadow(color: metricsService.isRunning ? .green : .red, radius: 4)
            
            Text(metricsService.isRunning ? "采集中" : "已停止")
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(metricsService.isRunning ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
        )
    }
    
    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(RankingCategory.allCases) { category in
                    CategoryChip(
                        category: category,
                        isSelected: rankingManager.selectedCategory == category
                    )
                    .onTapGesture {
                        rankingManager.selectedCategory = category
                    }
                }
            }
        }
    }
    
    private var statsBar: some View {
        HStack(spacing: 16) {
            StatItem(
                icon: "flame.fill",
                label: "总能耗",
                value: String(format: "%.1f mW", rankingManager.totalSystemEnergy)
            )
            
            StatItem(
                icon: "number",
                label: "活跃进程",
                value: "\(rankingManager.sortedApps.count)"
            )
            
            StatItem(
                icon: "clock.fill",
                label: "采样次数",
                value: "\(metricsService.sampleCount)"
            )
            
            if let topOffender = rankingManager.topOffender {
                StatItem(
                    icon: "crown.fill",
                    label: "耗电冠军",
                    value: topOffender.displayName,
                    color: .orange
                )
            }
        }
        .font(.caption)
        .foregroundColor(.secondary)
    }
    
    private var errorView: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 40))
                .foregroundColor(.orange)
            
            Text(metricsService.lastError ?? "")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("重新授权") {
                metricsService.stopSampling()
                metricsService.startSampling()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "bolt.slash.fill")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("等待能耗数据...")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("点击「开始采集」按钮开始监控系统能耗")
                .font(.caption)
                .foregroundColor(.secondary)
            
            ProgressView()
                .progressViewStyle(.circular)
                .opacity(metricsService.isRunning ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var rankingListView: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(Array(rankingManager.sortedApps.enumerated()), id: \.element.id) { index, app in
                    EnergyRankingRow(
                        app: app,
                        rank: index + 1,
                        category: rankingManager.selectedCategory,
                        energyPercentage: rankingManager.energyPercentage(for: app)
                    )
                }
            }
            .padding(16)
        }
    }
}

struct CategoryChip: View {
    let category: RankingCategory
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: category.systemImage)
                .font(.caption)
            
            Text(category.title)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(isSelected ? Color.accentColor : Color.gray.opacity(0.2))
        )
        .foregroundColor(isSelected ? .white : .primary)
        .overlay(
            Capsule()
                .strokeBorder(isSelected ? Color.accentColor : Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
}

struct StatItem: View {
    let icon: String
    let label: String
    let value: String
    var color: Color = .secondary
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(color)
            
            Text("\(label): \(value)")
                .lineLimit(1)
        }
    }
}
