import Foundation
import Combine
import Network
import UIKit

enum MaterialSource { case photo, burst, video, library, shared }

enum ComputerConnection: Equatable {
    case checking, connected, disconnected

    var title: String {
        switch self {
        case .checking: return String(localized: "Checking connection…")
        case .connected: return String(localized: "Connected")
        case .disconnected: return String(localized: "Disconnected")
        }
    }
}

enum SendPhase: Equatable {
    case checking, waitingForWiFi, waitingForComputer, sending

    var title: String {
        switch self {
        case .checking: return String(localized: "Checking connection…")
        case .waitingForWiFi: return String(localized: "Wi-Fi not connected")
        case .waitingForComputer: return String(localized: "Computer not connected")
        case .sending: return String(localized: "Sending…")
        }
    }

    var instructions: String? {
        switch self {
        case .waitingForWiFi:
            return String(localized: "Open Control Center and join the same Wi-Fi as your computer. Sending will start automatically when the computer is reachable.")
        case .waitingForComputer:
            return String(localized: "Use the same Wi-Fi, open CtrlV or CommandV on your computer, and allow Local Network access. Sending will start automatically when the computer is reachable.")
        case .checking, .sending:
            return nil
        }
    }
}

struct TransferDraft: Identifiable {
    let items: [MediaItem]
    let source: MaterialSource
    let requestId: UUID
    let originalScreenRecording: URL?
    var id: UUID { requestId }
    var title: String { items.first?.mime == "video/mp4" ? String(localized: "Video ready") : String(localized: "Photos ready: \(items.count)") }
}

@MainActor final class TransferModel: ObservableObject {
    @Published var devices: [PairedDevice] = []
    @Published var selectedId = ""
    @Published var items: [MediaItem] = []
    @Published var busy = false
    @Published var message = ""
    @Published var failure = false
    @Published private(set) var savedDrafts: [TransferDraft] = []
    @Published private(set) var source: MaterialSource = .shared
    @Published private(set) var sendPhase: SendPhase?
    @Published private var connections: [String: ComputerConnection] = [:]
    private let store = DeviceStore()
    private let discovery = Discovery()
    private var discovering = false
    private var discoveredEndpoints: [String: PairedDevice] = [:]
    private var networkMonitors: [NWPathMonitor] = []
    private var networkPaths: [Bool?] = [nil, nil]
    private let networkOverride: (() -> Bool)?
    private let verifyConnection: (PairedDevice) async throws -> String?
    private var connectionTasks: [String: Task<Void, Never>] = [:]
    private var connectionPoll: Task<Void, Never>?
    private(set) var directory: URL?
    private(set) var requestId = UUID()
    private(set) var originalScreenRecording: URL?
    private let upload: (PairedDevice, UploadPayload, UUID) async throws -> TransferResult
    var target: PairedDevice? { devices.first { $0.id == selectedId } }
    init(
        loadDevices: Bool = true,
        hasLocalNetwork: (() -> Bool)? = nil,
        verifyConnection: @escaping (PairedDevice) async throws -> String? = { device in
            try await PinnedClient(device: device).authenticatedAddress()
        },
        upload: @escaping (PairedDevice, UploadPayload, UUID) async throws -> TransferResult = { device, payload, id in
            try await PinnedClient(device: device).send(payload, requestId: id)
        }
    ) {
        networkOverride = hasLocalNetwork
        self.verifyConnection = verifyConnection
        self.upload = upload
        do { directory = try MediaImporter.directory(); if loadDevices { try reload() } } catch { report(error) }
        discovery.resolved = { [weak self] id, addresses, port in
            guard let self, let device = self.devices.first(where: { $0.id.caseInsensitiveCompare(id) == .orderedSame }) else { return }
            var candidate = device
            candidate.port = port
            candidate.addresses = addresses
            self.discoveredEndpoints[device.id] = candidate
            self.checkConnection(device, discovered: candidate)
        }
        discovery.removed = { [weak self] id in
            guard let self, let device = self.devices.first(where: { $0.id.caseInsensitiveCompare(id) == .orderedSame }) else { return }
            self.discoveredEndpoints.removeValue(forKey: device.id)
            if self.connectionPoll != nil { self.checkConnection(device) }
        }
        if hasLocalNetwork == nil { monitorLocalNetwork() }
    }
    deinit { networkMonitors.forEach { $0.cancel() } }
    func reload() throws {
        devices = try store.devices()
        let previous = store.selectedId
        selectedId = devices.first { $0.id == previous }?.id ?? devices.first?.id ?? ""
    }
    func startDiscovery() { discovering = true; discovery.start() }
    func stopDiscovery() { discovering = false; discovery.stop(); discoveredEndpoints.removeAll() }
    private var localNetworkAvailable: Bool? {
        if let networkOverride { return networkOverride() }
        if networkPaths.contains(true) { return true }
        return networkPaths.contains(nil) ? nil : false
    }
    private func monitorLocalNetwork() {
        let queue = DispatchQueue(label: "CommandC.LocalNetwork")
        for (index, interface) in [NWInterface.InterfaceType.wifi, .wiredEthernet].enumerated() {
            let monitor = NWPathMonitor(requiredInterfaceType: interface)
            monitor.pathUpdateHandler = { [weak self] path in
                let available = path.status == .satisfied
                Task { @MainActor in self?.updateLocalNetwork(index, available: available) }
            }
            monitor.start(queue: queue)
            networkMonitors.append(monitor)
        }
    }
    private func updateLocalNetwork(_ index: Int, available: Bool) {
        let previous = localNetworkAvailable
        networkPaths[index] = available
        let current = localNetworkAvailable
        guard previous != current else { return }
        if current == true {
            // Bonjour may have started before Wi-Fi joined or Local Network access was granted.
            if discovering { discovery.stop(); discovery.start() }
            if sendPhase == .waitingForWiFi { sendPhase = .waitingForComputer }
        } else if current == false {
            discoveredEndpoints.removeAll()
            if sendPhase == .checking || sendPhase == .waitingForComputer { sendPhase = .waitingForWiFi }
        }
    }
    func connection(for id: String) -> ComputerConnection { connections[id] ?? .checking }
    func startConnectionMonitoring() {
        stopConnectionMonitoring()
        if let target { checkConnection(target, entering: true) }
        for device in devices where device.id != selectedId { checkConnection(device, entering: true) }
        connectionPoll = Task { [weak self] in
            while !Task.isCancelled {
                do { try await Task.sleep(nanoseconds: 900_000_000_000) } catch { return }
                guard let self else { return }
                for device in self.devices { self.checkConnection(device) }
            }
        }
    }
    func stopConnectionMonitoring() {
        connectionPoll?.cancel()
        connectionPoll = nil
        connectionTasks.values.forEach { $0.cancel() }
        connectionTasks.removeAll()
    }
    private func checkConnection(_ device: PairedDevice, entering: Bool = false, discovered: PairedDevice? = nil) {
        connectionTasks[device.id]?.cancel()
        if entering, connection(for: device.id) != .checking { connections[device.id] = .checking }
        connectionTasks[device.id] = Task { [weak self] in
            var endpoint = discovered ?? device
            var address = await PinnedClient(device: endpoint).verifiedAddress()
            if address == nil, endpoint != device, !Task.isCancelled {
                endpoint = device
                address = await PinnedClient(device: endpoint).verifiedAddress()
            }
            guard let self, !Task.isCancelled, let index = self.devices.firstIndex(of: device) else { return }
            self.connectionTasks[device.id] = nil
            if let address {
                endpoint.addresses = [address] + endpoint.addresses.filter { $0 != address }
                if endpoint != device {
                    self.devices[index] = endpoint
                    try? self.store.rememberEndpoint(endpoint)
                }
            }
            let status: ComputerConnection = address == nil ? .disconnected : .connected
            if self.connection(for: device.id) != status { self.connections[device.id] = status }
        }
    }
    func select(_ id: String) {
        do {
            try store.select(id)
            selectedId = id
            if let target, connectionPoll != nil { checkConnection(target) }
        } catch { report(error) }
    }
    func removeDevice(_ id: String) {
        do {
            try store.remove(id); try reload()
            connectionTasks.removeValue(forKey: id)?.cancel()
            connections.removeValue(forKey: id)
        } catch { report(error) }
    }
    func report(_ error: Error) { failure = true; message = error.localizedDescription }
    func pair(_ invitation: Invitation) async {
        guard !busy else { return }; busy = true; message = String(localized: "Pairing…"); failure = false
        defer { busy = false }
        do {
            let device = try await PinnedClient(invitation: invitation).pair(invitation, clientId: store.clientId(), name: "CommandC iPhone")
            try store.save(device); try reload(); discovery.start(); message = String(localized: "Paired with “\(device.name)”")
            connections[device.id] = .connected
        } catch { report(error) }
    }
    func importProviders(_ providers: [NSItemProvider], separately: Bool = false, autoSend: Bool = false, limit: Int = CaptureBatch.defaultLimit) async {
        guard !busy, let directory else { return }
        guard !providers.isEmpty, providers.count + (separately ? 0 : items.count) <= limit else {
            report(BridgeError.message(String(localized: "This batch can hold up to \(limit) images.")))
            return
        }
        busy = true; failure = false; message = String(localized: "Preparing items…")
        var imported: [MediaItem] = []
        do {
            for provider in providers { imported.append(try await MediaImporter.load(provider, into: directory)) }
            try validate(separately ? imported : items + imported)
            if separately { beginIndependent(.library) }
            try append(imported); message = String(localized: "Review and send your items to the computer.")
        } catch {
            imported.forEach { try? FileManager.default.removeItem(at: $0.url) }
            report(error); busy = false; return
        }
        busy = false
        if autoSend, await send() { restoreLastDraft() }
    }
    func append(_ values: [MediaItem]) throws {
        let all = items + values
        try validate(all)
        items = all; requestId = UUID(); failure = false
    }
    func importScreenFiles(_ files: [URL]) async throws {
        guard !busy, let directory, !files.isEmpty else { throw BridgeError.message(String(localized: "Your items are still being prepared. Try again shortly.")) }
        busy = true
        defer { busy = false }
        var imported: [MediaItem] = []
        do {
            for file in files {
                try Task.checkCancellation()
                if file.pathExtension.lowercased() == "mp4" { imported.append(try await MediaImporter.video(file, into: directory)) }
                else { imported.append(try MediaImporter.image(file, into: directory)) }
            }
            try Task.checkCancellation()
            try validate(imported)
            beginIndependent(imported.first?.mime == "video/mp4" ? .video : .library)
            try append(imported)
            originalScreenRecording = imported.first?.mime == "video/mp4" ? files.first : nil
            message = String(localized: "Review your captures, then tap Send.")
            failure = false
        } catch {
            imported.forEach { try? FileManager.default.removeItem(at: $0.url) }
            throw error
        }
    }
    private func validate(_ all: [MediaItem]) throws {
        guard all.count <= CaptureBatch.maximum, all.reduce(0, { $0 + $1.bytes }) <= 100_000_000 else {
            throw BridgeError.message(String(localized: "Send your current batch first. Each batch holds up to 99 images and 100 MB."))
        }
        guard all.count <= 1 || all.allSatisfy({ $0.mime != "video/mp4" }) else { throw BridgeError.message(String(localized: "Send or clear the current items first. Videos must be sent individually.")) }
    }
    private var snapshot: TransferDraft {
        TransferDraft(items: items, source: source, requestId: requestId, originalScreenRecording: originalScreenRecording)
    }
    private func beginIndependent(_ next: MaterialSource) {
        if !items.isEmpty { savedDrafts.append(snapshot) }
        items = []; source = next; requestId = UUID(); originalScreenRecording = nil
    }
    func switchCapture(burst: Bool) {
        guard !busy else { return }
        let next: MaterialSource = burst ? .burst : .photo
        guard source != next else { return }
        if let saved = savedDrafts.first(where: { $0.source == next }) { selectDraft(saved.id) }
        else { beginIndependent(next) }
    }
    func appendCapture(_ item: MediaItem, burst: Bool, limit: Int = CaptureBatch.defaultLimit) throws {
        let next: MaterialSource = item.mime == "video/mp4" ? .video : (burst ? .burst : .photo)
        let limit = CaptureBatch.limit(limit)
        if next == .burst && source == .burst && items.count >= limit {
            throw BridgeError.message(String(localized: "This batch can hold up to \(limit) images."))
        }
        try validate(next == .burst && source == .burst ? items + [item] : [item])
        if source != next || next != .burst { beginIndependent(next) }
        try append([item])
    }
    func selectDraft(_ id: UUID) {
        guard !busy, let index = savedDrafts.firstIndex(where: { $0.id == id }) else { return }
        let selected = savedDrafts.remove(at: index)
        if !items.isEmpty { savedDrafts.append(snapshot) }
        restore(selected)
    }
    private func restore(_ draft: TransferDraft) {
        items = draft.items; source = draft.source; requestId = draft.requestId
        originalScreenRecording = draft.originalScreenRecording
    }
    func restoreLastDraft() {
        guard !busy, items.isEmpty, let draft = savedDrafts.popLast() else { return }
        restore(draft)
    }
    func removeItem(_ id: UUID) {
        guard !busy else { return }
        if let item = items.first(where: { $0.id == id }) { try? FileManager.default.removeItem(at: item.url) }
        items.removeAll { $0.id == id }; requestId = UUID()
    }
    func clear() {
        guard !busy else { return }
        items.forEach { try? FileManager.default.removeItem(at: $0.url) }
        items = []; requestId = UUID(); originalScreenRecording = nil
    }
    private func waitForReceiver(_ original: PairedDevice) async throws -> PairedDevice {
        sendPhase = localNetworkAvailable == false ? .waitingForWiFi : .checking
        let prompt = Task {
            do { try await Task.sleep(nanoseconds: 750_000_000) } catch { return }
            if sendPhase == .checking {
                sendPhase = localNetworkAvailable == true ? .waitingForComputer : .waitingForWiFi
            }
        }
        defer { prompt.cancel() }

        while true {
            try Task.checkCancellation()
            if localNetworkAvailable == true {
                if sendPhase == .waitingForWiFi { sendPhase = .waitingForComputer }
                let saved = devices.first { $0.id == original.id } ?? original
                let discovered = discoveredEndpoints[original.id]
                var receiver = discovered ?? saved
                var address = try await verifyConnection(receiver)
                if address == nil, receiver != saved, localNetworkAvailable == true {
                    receiver = saved
                    address = try await verifyConnection(receiver)
                }
                try Task.checkCancellation()
                if let address, localNetworkAvailable == true {
                    receiver.addresses = [address]
                    return receiver
                }
                sendPhase = localNetworkAvailable == true ? .waitingForComputer : .waitingForWiFi
            } else if localNetworkAvailable == false {
                sendPhase = .waitingForWiFi
            }
            try await Task.sleep(nanoseconds: 350_000_000)
        }
    }
    func send() async -> Bool {
        guard !busy, !items.isEmpty, let directory else { return false }
        guard let target else { report(BridgeError.message(String(localized: "Open CommandC and scan a QR code to pair a computer first."))); return false }
        busy = true; failure = false; message = ""
        defer { sendPhase = nil; busy = false }
        do {
            let receiver = try await waitForReceiver(target)
            sendPhase = .sending
            let payload = try UploadPayload.prepare(items, directory: directory, asBatch: source == .burst || source == .library)
            defer { if payload.temporary { try? FileManager.default.removeItem(at: payload.file) } }
            try Task.checkCancellation()
            let result = try await upload(receiver, payload, requestId)
            guard result.status == "copied" else {
                let receiverDetail = Bundle.main.preferredLocalizations.first == "zh-Hans" ? result.error : nil
                throw BridgeError.message(receiverDetail ?? String(localized: "The computer hasn’t copied the items. Keep them and try again."))
            }
            items.forEach { try? FileManager.default.removeItem(at: $0.url) }
            items = []; requestId = UUID(); originalScreenRecording = nil
            message = String(localized: "Copied. Paste with Ctrl+V on Windows or ⌘V on Mac."); return true
        } catch {
            if Task.isCancelled { message = String(localized: "Sending canceled. Your items are ready to retry.") }
            else { report(error) }
            return false
        }
    }
    func cleanup() { stopDiscovery(); if let directory { try? FileManager.default.removeItem(at: directory) } }
}
