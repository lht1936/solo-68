import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var rankingManager: EnergyRankingManager
    @EnvironmentObject private var metricsService: PowerMetricsService
    
    @State private var selectedApp: AppEnergyData?
    
    var body: some View {
        HSplitView {
            VStack(spacing: 0) {
                PowerHungryListView()
                    .frame(minWidth: 500)
            }
            .layoutPriority(1)
            
            VStack(spacing: 0) {
                ControlPanelView()
                    .frame(maxHeight: .infinity)
                    .padding()
                
                if selectedApp != nil {
                    detailPanel
                }
            }
            .frame(minWidth: 380, maxWidth: 500)
        }
        .onChange(of: rankingManager.sortedApps) { _, newValue in
            if selectedApp == nil {
                selectedApp = newValue.first
            }
        }
    }
    
    @ViewBuilder
    private var detailPanel: some View {
        if let app = selectedApp {
            VStack(spacing: 0) {
                Divider()
                
                HStack {
                    Text("应用详情")
                        .font(.headline)
                    
                    Spacer()
                    
                    Button(action: { selectedApp = nil }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                
                Divider()
                
                AppDetailView(
                    app: app,
                    energyPercentage: rankingManager.energyPercentage(for: app)
                )
            }
            .background(Color(nsColor: .windowBackgroundColor))
        }
    }
}
