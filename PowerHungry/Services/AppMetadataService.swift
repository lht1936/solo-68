import Foundation
import AppKit
import UniformTypeIdentifiers

class AppMetadataService {
    static let shared = AppMetadataService()
    
    private var metadataCache: [Int32: (displayName: String, bundleID: String?, icon: NSImage)] = [:]
    private let workspace = NSWorkspace.shared
    
    private init() {}
    
    func getMetadata(for pid: Int32, processName: String) -> (displayName: String, bundleID: String?, icon: NSImage) {
        if let cached = metadataCache[pid] {
            return cached
        }
        
        let app = getApp(for: pid)
        let bundleID = app?.bundleIdentifier
        
        let displayName = app?.localizedName ?? processName
        
        let icon = app?.icon ?? NSWorkspace.shared.icon(for: .data)
        icon.size = NSSize(width: 32, height: 32)
        
        let result = (displayName, bundleID, icon)
        metadataCache[pid] = result
        
        return result
    }
    
    private func getApp(for pid: Int32) -> NSRunningApplication? {
        return workspace.runningApplications.first { $0.processIdentifier == pid }
    }
    
    func getAppName(for pid: Int32) -> String {
        return getMetadata(for: pid, processName: "").displayName
    }
    
    func clearCache() {
        metadataCache.removeAll()
    }
}
