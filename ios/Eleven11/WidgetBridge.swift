import Foundation
import WidgetKit
import React

@objc(WidgetBridge)
class WidgetBridge: NSObject {
  static let appGroup = "group.com.eleven11.app"
  static let fileName = "WidgetSnapshot.json"

  @objc static func requiresMainQueueSetup() -> Bool {
    false
  }

  @objc func saveSnapshot(
    _ json: String,
    resolver resolve: RCTPromiseResolveBlock,
    rejecter reject: RCTPromiseRejectBlock
  ) {
    guard let data = json.data(using: .utf8) else {
      reject("invalid_json", "Could not encode widget snapshot", nil)
      return
    }

    let base = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: Self.appGroup)
      ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
    guard let base else {
      reject("no_container", "App Group container is unavailable. Enable group.com.eleven11.app in Xcode.", nil)
      return
    }

    do {
      try FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
      try data.write(to: base.appendingPathComponent(Self.fileName), options: [.atomic])
      resolve(true)
    } catch {
      reject("write_failed", error.localizedDescription, error)
    }
  }

  @objc func reloadWidgets(
    _ resolve: RCTPromiseResolveBlock,
    rejecter reject: RCTPromiseRejectBlock
  ) {
    WidgetCenter.shared.reloadAllTimelines()
    resolve(true)
  }
}
