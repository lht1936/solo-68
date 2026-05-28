import SwiftUI
import AppKit

@main
struct PowerHungryApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    private let metricsService = PowerMetricsService.shared
    private let rankingManager = EnergyRankingManager.shared
    
    var body: some Scene {
        WindowGroup("耗电凶手榜 - Power Hungry") {
            ContentView()
                .environmentObject(metricsService)
                .environmentObject(rankingManager)
                .onAppear {
                    NSApp.windows.first?.minSize = NSSize(width: 1000, height: 600)
                }
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.automatic)
        .commands {
            CommandGroup(replacing: .newItem) {}
            
            CommandGroup(after: .appInfo) {
                Button("开始采集") {
                    metricsService.startSampling()
                }
                .keyboardShortcut("s", modifiers: .command)
                .disabled(metricsService.isRunning)
                
                Button("停止采集") {
                    metricsService.stopSampling()
                }
                .keyboardShortcut("p", modifiers: .command)
                .disabled(!metricsService.isRunning)
                
                Button("重置数据") {
                    metricsService.stopSampling()
                    rankingManager.resetData()
                }
                .keyboardShortcut("r", modifiers: [.command, .shift])
                
                Divider()
            }
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        PowerMetricsService.shared.stopSampling()
        return true
    }
}
