import AppKit
import ApplicationServices
import ServiceManagement

// MARK: - 言語

/// macOS の言語(システム設定でアプリごとに選んだ言語を含む)が日本語なら日本語、それ以外は英語で表示する。
let isJapanese = Bundle.main.preferredLocalizations.first == "ja"
func L(_ ja: String, _ en: String) -> String { isJapanese ? ja : en }

// MARK: - スクロール反転

enum Flipper {
    /// マウスホイール由来のイベントか。
    /// トラックパッドは「連続」かつ phase / momentumPhase を持つ。普通のホイールは非連続。
    /// メーカー製ドライバの滑らかスクロール(連続だが phase なし)もマウス扱いにする。
    /// Magic Mouse はトラックパッドと同じ形式なので対象外。
    static func isMouseWheel(_ e: CGEvent) -> Bool {
        if e.getIntegerValueField(.scrollWheelEventIsContinuous) == 0 { return true }
        return e.getIntegerValueField(.scrollWheelEventScrollPhase) == 0
            && e.getIntegerValueField(.scrollWheelEventMomentumPhase) == 0
    }

    static func flip(_ e: CGEvent, vertical: Bool, horizontal: Bool) {
        if vertical {
            negate(e, .scrollWheelEventDeltaAxis1, .scrollWheelEventPointDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis1)
        }
        if horizontal {
            negate(e, .scrollWheelEventDeltaAxis2, .scrollWheelEventPointDeltaAxis2, .scrollWheelEventFixedPtDeltaAxis2)
        }
    }

    /// line を書くと OS が point / fixed を再計算するため、先に全部読み、line から順に書く。
    private static func negate(_ e: CGEvent, _ line: CGEventField, _ point: CGEventField, _ fixed: CGEventField) {
        let l = e.getIntegerValueField(line)
        let p = e.getIntegerValueField(point)
        let f = e.getDoubleValueField(fixed)
        e.setIntegerValueField(line, value: -l)
        e.setIntegerValueField(point, value: -p)
        e.setDoubleValueField(fixed, value: -f)
    }
}

// MARK: - 設定

enum Prefs {
    static let d = UserDefaults.standard
    static var enabled: Bool {
        get { d.object(forKey: "enabled") as? Bool ?? true }
        set { d.set(newValue, forKey: "enabled") }
    }
    static var horizontal: Bool {
        get { d.bool(forKey: "horizontal") }
        set { d.set(newValue, forKey: "horizontal") }
    }
    static var didSetUpLogin: Bool {
        get { d.bool(forKey: "didSetUpLogin") }
        set { d.set(newValue, forKey: "didSetUpLogin") }
    }
    static var naturalScrolling: Bool {
        CFPreferencesAppSynchronize(kCFPreferencesAnyApplication)
        return CFPreferencesCopyAppValue("com.apple.swipescrolldirection" as CFString,
                                         kCFPreferencesAnyApplication) as? Bool ?? true
    }
}

// MARK: - アプリ本体

final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var item: NSStatusItem!
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?

    func applicationDidFinishLaunching(_ n: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.delegate = self
        item.menu = menu

        if !Prefs.didSetUpLogin {
            do { try SMAppService.mainApp.register(); Prefs.didSetUpLogin = true }
            catch { NSLog("WheelFlip: login item: \(error)") }
        }
        if !AXIsProcessTrusted() {
            let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
            _ = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
        }
        sync()
        // 許可された瞬間に有効化し、取り消されたら必ずタップを外す(再起動不要)。
        let t = Timer(timeInterval: 2, repeats: true) { [weak self] _ in self?.sync() }
        t.tolerance = 0.5
        RunLoop.main.add(t, forMode: .common)
    }

    private func sync() {
        let want = Prefs.enabled && AXIsProcessTrusted()
        if want && tap == nil { startTap() }
        if !want && tap != nil { stopTap() }
        let name = tap != nil ? "computermouse.fill" : "computermouse"
        item.button?.image = NSImage(systemSymbolName: name, accessibilityDescription: "WheelFlip")
        item.button?.appearsDisabled = tap == nil
    }

    private func startTap() {
        let callback: CGEventTapCallBack = { _, type, event, info in
            let app = Unmanaged<App>.fromOpaque(info!).takeUnretainedValue()
            if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                if let t = app.tap, AXIsProcessTrusted() { CGEvent.tapEnable(tap: t, enable: true) }
            } else if type == .scrollWheel, Flipper.isMouseWheel(event) {
                Flipper.flip(event, vertical: true, horizontal: Prefs.horizontal)
            }
            return Unmanaged.passUnretained(event)
        }
        guard let t = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .tailAppendEventTap,
                                        options: .defaultTap,
                                        eventsOfInterest: CGEventMask(1) << CGEventType.scrollWheel.rawValue,
                                        callback: callback,
                                        userInfo: Unmanaged.passUnretained(self).toOpaque()) else { return }
        tap = t
        source = CFMachPortCreateRunLoopSource(nil, t, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: t, enable: true)
        NSLog("WheelFlip: tap started")
    }

    private func stopTap() {
        if let s = source { CFRunLoopRemoveSource(CFRunLoopGetMain(), s, .commonModes) }
        if let t = tap { CGEvent.tapEnable(tap: t, enable: false); CFMachPortInvalidate(t) }
        source = nil
        tap = nil
        NSLog("WheelFlip: tap stopped")
    }

    // MARK: メニュー

    func menuNeedsUpdate(_ menu: NSMenu) {
        sync()
        menu.removeAllItems()
        func add(_ title: String, _ action: Selector?, on: Bool = false) {
            let i = NSMenuItem(title: title, action: action, keyEquivalent: "")
            i.target = self
            i.isEnabled = action != nil
            i.state = on ? .on : .off
            menu.addItem(i)
        }
        if !AXIsProcessTrusted() {
            add(L("⚠️ アクセシビリティの許可が必要です", "⚠️ Accessibility permission is required"), nil)
            add(L("許可の設定画面を開く…", "Open Permission Settings…"), #selector(openAccessibility))
        } else {
            add(tap != nil ? L("動作中", "Running") : (Prefs.enabled ? L("⚠️ 開始できませんでした", "⚠️ Could not start") : L("停止中", "Paused")), nil)
        }
        if !Prefs.naturalScrolling {
            add(L("⚠️ 「ナチュラルなスクロール」がオフです", "⚠️ “Natural scrolling” is off"), nil)
            add(L("トラックパッドの設定画面を開く…", "Open Trackpad Settings…"), #selector(openTrackpad))
        }
        menu.addItem(.separator())
        add(L("マウスホイールを逆にする", "Reverse Mouse Wheel"), #selector(toggleEnabled), on: Prefs.enabled)
        add(L("横スクロールも逆にする", "Reverse Horizontal Scrolling Too"), #selector(toggleHorizontal), on: Prefs.horizontal)
        menu.addItem(.separator())
        add(L("ログイン時に起動", "Open at Login"), #selector(toggleLogin), on: SMAppService.mainApp.status == .enabled)
        add(L("WheelFlip を終了", "Quit WheelFlip"), #selector(quit))
    }

    @objc private func toggleEnabled() { Prefs.enabled.toggle(); sync() }
    @objc private func toggleHorizontal() { Prefs.horizontal.toggle() }
    @objc private func quit() { NSApp.terminate(nil) }
    @objc private func openAccessibility() {
        open("x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
    }
    @objc private func openTrackpad() {
        open("x-apple.systempreferences:com.apple.Trackpad-Settings.extension")
    }
    private func open(_ s: String) { NSWorkspace.shared.open(URL(string: s)!) }

    @objc private func toggleLogin() {
        let s = SMAppService.mainApp
        do {
            if s.status == .enabled { try s.unregister() } else { try s.register() }
            if s.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
        } catch {
            NSApp.activate(ignoringOtherApps: true)
            NSAlert(error: error).runModal()
        }
    }
}

// MARK: - セルフテスト (WheelFlip --selftest)

func selfTest() -> Int32 {
    var failed: Int32 = 0
    func check(_ name: String, _ ok: Bool) { print(ok ? "ok  " : "FAIL", name); if !ok { failed = 1 } }
    func make(_ unit: CGScrollEventUnit, _ y: Int32, _ x: Int32) -> CGEvent {
        CGEvent(scrollWheelEvent2Source: nil, units: unit, wheelCount: 2, wheel1: y, wheel2: x, wheel3: 0)!
    }
    let v: [CGEventField] = [.scrollWheelEventDeltaAxis1, .scrollWheelEventPointDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis1]
    let h: [CGEventField] = [.scrollWheelEventDeltaAxis2, .scrollWheelEventPointDeltaAxis2, .scrollWheelEventFixedPtDeltaAxis2]
    func vals(_ e: CGEvent, _ f: [CGEventField]) -> [Double] { f.map { e.getDoubleValueField($0) } }

    let wheel = make(.line, 3, 2)
    check("ホイールをマウスと判定", Flipper.isMouseWheel(wheel))
    let (v0, h0) = (vals(wheel, v), vals(wheel, h))
    check("テスト値が0でない", v0.allSatisfy { $0 != 0 } && h0.allSatisfy { $0 != 0 })
    Flipper.flip(wheel, vertical: true, horizontal: false)
    check("縦の3種の値がすべて反転", vals(wheel, v) == v0.map { -$0 })
    check("横は変化なし", vals(wheel, h) == h0)
    Flipper.flip(wheel, vertical: false, horizontal: true)
    check("横の3種の値がすべて反転", vals(wheel, h) == h0.map { -$0 })

    let smooth = make(.pixel, 5, 0)
    smooth.setIntegerValueField(.scrollWheelEventIsContinuous, value: 1)
    check("phaseなし連続はマウスと判定", Flipper.isMouseWheel(smooth))
    let pad = make(.pixel, 5, 0)
    pad.setIntegerValueField(.scrollWheelEventIsContinuous, value: 1)
    pad.setIntegerValueField(.scrollWheelEventScrollPhase, value: 2)
    check("トラックパッドの指操作は対象外", !Flipper.isMouseWheel(pad))
    pad.setIntegerValueField(.scrollWheelEventScrollPhase, value: 0)
    pad.setIntegerValueField(.scrollWheelEventMomentumPhase, value: 2)
    check("トラックパッドの慣性は対象外", !Flipper.isMouseWheel(pad))
    return failed
}

if CommandLine.arguments.contains("--selftest") { exit(selfTest()) }
let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
