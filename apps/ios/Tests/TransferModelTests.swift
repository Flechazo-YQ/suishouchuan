#if canImport(CommandV)
import Combine
import XCTest
import UIKit
@testable import CommandV

@MainActor final class TransferModelTests: XCTestCase {
    private let device = PairedDevice(id: "test-pc", name: "Test PC", addresses: ["192.168.1.2"], port: 43821, fingerprint: String(repeating: "a", count: 64), token: "test-only")

    private func image(_ model: TransferModel) throws -> MediaItem {
        let canvas = UIGraphicsImageRenderer(size: CGSize(width: 48, height: 32)).image { context in
            UIColor.green.setFill(); context.fill(CGRect(x: 0, y: 0, width: 48, height: 32))
        }
        return try MediaImporter.cameraImage(canvas, into: XCTUnwrap(model.directory))
    }
    private func configure(_ model: TransferModel) { model.devices = [device]; model.selectedId = device.id }
    private func connectedModel(upload: @escaping (PairedDevice, UploadPayload, UUID) async throws -> TransferResult) -> TransferModel {
        TransferModel(loadDevices: false, hasLocalNetwork: { true }, verifyConnection: { $0.addresses.first }, upload: upload)
    }

    func testAlbumAutoSendPreservesBurstFilesAndRequestId() async throws {
        var uploadedFiles: [URL] = []
        let model = connectedModel { _, payload, id in
            uploadedFiles.append(payload.file)
            return TransferResult(requestId: id.uuidString, status: "copied", error: nil)
        }
        defer { model.cleanup() }
        configure(model)
        let first = try image(model), second = try image(model), original = try image(model)
        try model.appendCapture(first, burst: true); try model.appendCapture(second, burst: true)
        let originalRequest = model.requestId
        let provider = try XCTUnwrap(NSItemProvider(contentsOf: original.url))
        await model.importProviders([provider], separately: true, autoSend: true)
        XCTAssertEqual(uploadedFiles.count, 1)
        XCTAssertFalse([first.url, second.url, original.url].contains(try XCTUnwrap(uploadedFiles.first)))
        XCTAssertEqual(model.items.map(\.id), [first.id, second.id])
        XCTAssertEqual(model.requestId, originalRequest)
        XCTAssertEqual(model.source, .burst)
        XCTAssertTrue(model.savedDrafts.isEmpty)
        XCTAssertTrue([first.url, second.url, original.url].allSatisfy { FileManager.default.fileExists(atPath: $0.path) })
        XCTAssertFalse(FileManager.default.fileExists(atPath: uploadedFiles[0].path))
    }

    func testFailedAlbumRetryAndDraftSwitchKeepIndependentIds() async throws {
        var attempts: [UUID] = []
        let model = connectedModel { _, _, id in
            attempts.append(id)
            if attempts.count == 1 { throw BridgeError.message("离线测试") }
            return TransferResult(requestId: id.uuidString, status: "copied", error: nil)
        }
        defer { model.cleanup() }
        configure(model)
        let burstImage = try image(model), original = try image(model)
        try model.appendCapture(burstImage, burst: true)
        let burstRequest = model.requestId
        await model.importProviders([try XCTUnwrap(NSItemProvider(contentsOf: original.url))], separately: true, autoSend: true)
        XCTAssertTrue(model.failure)
        XCTAssertEqual(model.source, .library)
        let albumRequest = model.requestId, imported = try XCTUnwrap(model.items.first)
        XCTAssertNotEqual(albumRequest, burstRequest)
        model.selectDraft(burstRequest)
        XCTAssertEqual(model.items.map(\.id), [burstImage.id])
        XCTAssertEqual(model.requestId, burstRequest)
        model.selectDraft(albumRequest)
        XCTAssertEqual(model.requestId, albumRequest)
        let sent = await model.send()
        XCTAssertTrue(sent)
        XCTAssertEqual(attempts, [albumRequest, albumRequest])
        model.restoreLastDraft()
        XCTAssertEqual(model.items.map(\.id), [burstImage.id])
        XCTAssertTrue(FileManager.default.fileExists(atPath: burstImage.url.path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: imported.url.path))
    }

    func testCaptureSwitchAndLimitDoNotDiscardExistingGroup() throws {
        let model = TransferModel(loadDevices: false)
        defer { model.cleanup() }
        try model.appendCapture(image(model), burst: true, limit: 1)
        XCTAssertThrowsError(try model.appendCapture(image(model), burst: true, limit: 1))
        for _ in 1..<99 { try model.appendCapture(image(model), burst: true, limit: 99) }
        let originalIds = model.items.map(\.id), request = model.requestId
        XCTAssertThrowsError(try model.appendCapture(image(model), burst: true, limit: 99))
        XCTAssertEqual(model.items.map(\.id), originalIds)
        model.switchCapture(burst: false)
        try model.appendCapture(image(model), burst: false)
        model.clear(); model.restoreLastDraft()
        XCTAssertEqual(model.items.map(\.id), originalIds)
        XCTAssertEqual(model.requestId, request)
        XCTAssertTrue(model.items.allSatisfy { FileManager.default.fileExists(atPath: $0.url.path) })
    }

    func testScreenCaptureImportPreservesOriginalBurstAndWaitsForConfirmation() async throws {
        var uploads = 0
        let model = connectedModel { _, _, id in
            uploads += 1
            return TransferResult(requestId: id.uuidString, status: "copied", error: nil)
        }
        defer { model.cleanup() }
        configure(model)
        let burst = try image(model), screenOne = try image(model), screenTwo = try image(model)
        try model.appendCapture(burst, burst: true)
        let burstId = model.requestId
        try await model.importScreenFiles([screenOne.url, screenTwo.url])
        XCTAssertEqual(uploads, 0)
        XCTAssertEqual(model.items.count, 2)
        XCTAssertEqual(model.source, .library)
        XCTAssertEqual(model.savedDrafts.first?.requestId, burstId)
        XCTAssertFalse(model.items.contains { $0.url == screenOne.url || $0.url == screenTwo.url })
        let sent = await model.send()
        XCTAssertTrue(sent)
        XCTAssertEqual(uploads, 1)
        model.restoreLastDraft()
        XCTAssertEqual(model.items.map(\.id), [burst.id])
        XCTAssertEqual(model.requestId, burstId)
        XCTAssertTrue(FileManager.default.fileExists(atPath: screenOne.url.path))
    }

    func testBrokenScreenImportKeepsOriginalDraftAndRemovesPartialCopies() async throws {
        let model = TransferModel(loadDevices: false)
        defer { model.cleanup() }
        let original = try image(model), screen = try image(model)
        try model.appendCapture(original, burst: true)
        let request = model.requestId
        let directory = try XCTUnwrap(model.directory)
        let before = try FileManager.default.contentsOfDirectory(atPath: directory.path).sorted()
        do {
            try await model.importScreenFiles([screen.url, directory.appendingPathComponent("missing.jpg")])
            XCTFail("An unavailable screenshot must not replace the current group")
        } catch {
            XCTAssertEqual(model.items.map(\.id), [original.id])
            XCTAssertEqual(model.requestId, request)
            XCTAssertTrue(model.savedDrafts.isEmpty)
            XCTAssertFalse(model.busy)
            XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: directory.path).sorted(), before)
        }
    }

    func testConfirmedSendWaitsForWiFiAndReceiverThenUploadsOnce() async throws {
        var hasWiFi = false
        var verifiedAddress: String?
        var probes = 0
        var attempts: [UUID] = []
        let model = TransferModel(loadDevices: false, hasLocalNetwork: { hasWiFi }, verifyConnection: { _ in
            probes += 1
            return verifiedAddress
        }, upload: { receiver, _, id in
            XCTAssertEqual(receiver.addresses, ["192.168.1.18"])
            attempts.append(id)
            return TransferResult(requestId: id.uuidString, status: "copied", error: nil)
        })
        defer { model.cleanup() }
        configure(model)
        try model.appendCapture(image(model), burst: false)
        let confirmedID = model.requestId
        let wifiPrompt = expectation(description: "Wi-Fi reminder")
        let computerPrompt = expectation(description: "Receiver reminder")
        let observation = model.$sendPhase.removeDuplicates().sink { phase in
            if phase == .waitingForWiFi { wifiPrompt.fulfill() }
            if phase == .waitingForComputer { computerPrompt.fulfill() }
        }
        defer { observation.cancel() }
        let send = Task { await model.send() }
        defer { send.cancel() }
        await fulfillment(of: [wifiPrompt], timeout: 1)
        XCTAssertEqual(probes, 0)
        XCTAssertTrue(attempts.isEmpty)
        XCTAssertEqual(model.requestId, confirmedID)
        hasWiFi = true
        await fulfillment(of: [computerPrompt], timeout: 1)
        XCTAssertTrue(attempts.isEmpty)
        verifiedAddress = "192.168.1.18"
        let sent = await send.value
        XCTAssertTrue(sent)
        XCTAssertGreaterThan(probes, 0)
        XCTAssertEqual(attempts, [confirmedID])
        XCTAssertNil(model.sendPhase)
    }

    func testSlowReceiverShowsPromptWithinOneSecondAndCancelPreservesDraft() async throws {
        var sent = false
        let model = TransferModel(loadDevices: false, hasLocalNetwork: { true }, verifyConnection: { _ in
            try await Task.sleep(nanoseconds: 10_000_000_000)
            return "192.168.1.2"
        }, upload: { _, _, id in
            sent = true
            return TransferResult(requestId: id.uuidString, status: "copied", error: nil)
        })
        defer { model.cleanup() }
        configure(model)
        let draft = try image(model)
        try model.appendCapture(draft, burst: false)
        let request = model.requestId
        let prompt = expectation(description: "Receiver status before the probe finishes")
        let observation = model.$sendPhase.sink { if $0 == .waitingForComputer { prompt.fulfill() } }
        defer { observation.cancel() }
        let send = Task { await model.send() }
        defer { send.cancel() }
        await fulfillment(of: [prompt], timeout: 1)
        send.cancel()
        let result = await send.value
        XCTAssertFalse(result)
        XCTAssertFalse(sent)
        XCTAssertFalse(model.busy)
        XCTAssertNil(model.sendPhase)
        XCTAssertEqual(model.items.map(\.id), [draft.id])
        XCTAssertEqual(model.requestId, request)
        XCTAssertTrue(FileManager.default.fileExists(atPath: draft.url.path))
    }
}
#endif
