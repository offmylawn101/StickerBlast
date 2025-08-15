import Foundation
import Logging

class TelegramClient: ObservableObject {
    @Published var isConnected = false
    @Published var loginState: LoginState = .notStarted
    @Published var qrCodeUrl: String?
    
    private let logger = Logger(label: "TelegramClient")
    private let bridge = TDLibBridge.shared()
    private var receiveTimer: Timer?
    private var requestId: Int64 = 1
    
    enum LoginState {
        case notStarted
        case waitingForPhoneNumber
        case waitingForCode
        case waitingForPassword
        case waitingForQR
        case loggedIn
        case error(String)
    }
    
    init() {
        setupClient()
    }
    
    deinit {
        bridge.stop()
        receiveTimer?.invalidate()
    }
    
    private func setupClient() {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let databasePath = documentsPath.appendingPathComponent("tdlib").path
        
        try? FileManager.default.createDirectory(atPath: databasePath, withIntermediateDirectories: true)
        
        bridge.start(withDatabasePath: databasePath)
        startReceiving()
        
        // Send initial parameters
        sendSetTdlibParameters()
    }
    
    private func startReceiving() {
        receiveTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            self.processUpdates()
        }
    }
    
    private func processUpdates() {
        while let json = bridge.receiveJSON(0.0) {
            handleUpdate(json)
        }
    }
    
    private func handleUpdate(_ json: String) {
        guard let data = json.data(using: .utf8),
              let update = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let type = update["@type"] as? String else {
            return
        }
        
        logger.debug("Received update: \(type)")
        
        DispatchQueue.main.async {
            switch type {
            case "updateAuthorizationState":
                self.handleAuthorizationState(update)
            case "updateConnectionState":
                self.handleConnectionState(update)
            default:
                break
            }
        }
    }
    
    private func handleAuthorizationState(_ update: [String: Any]) {
        guard let authState = update["authorization_state"] as? [String: Any],
              let stateType = authState["@type"] as? String else {
            return
        }
        
        switch stateType {
        case "authorizationStateWaitTdlibParameters":
            sendSetTdlibParameters()
        case "authorizationStateWaitPhoneNumber":
            loginState = .waitingForPhoneNumber
        case "authorizationStateWaitOtherDeviceConfirmation":
            if let link = authState["link"] as? String {
                qrCodeUrl = link
                loginState = .waitingForQR
            }
        case "authorizationStateWaitCode":
            loginState = .waitingForCode
        case "authorizationStateWaitPassword":
            loginState = .waitingForPassword
        case "authorizationStateReady":
            loginState = .loggedIn
            isConnected = true
            logger.info("Successfully logged in to Telegram")
        case "authorizationStateClosed":
            isConnected = false
            loginState = .notStarted
        default:
            logger.debug("Unhandled auth state: \(stateType)")
        }
    }
    
    private func handleConnectionState(_ update: [String: Any]) {
        guard let connState = update["state"] as? [String: Any],
              let stateType = connState["@type"] as? String else {
            return
        }
        
        isConnected = (stateType == "connectionStateReady")
    }
    
    private func sendSetTdlibParameters() {
        let parameters: [String: Any] = [
            "@type": "setTdlibParameters",
            "parameters": [
                "database_directory": FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("tdlib").path,
                "files_directory": FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("tdlib_files").path,
                "use_test_dc": false,
                "api_id": 94575, // Telegram test API ID - replace with your own
                "api_hash": "a3406de8d171bb422bb6ddf3bbd800e2", // Telegram test API hash - replace with your own
                "system_language_code": "en",
                "device_model": "StickerBlast",
                "system_version": "macOS",
                "application_version": "1.0",
                "enable_storage_optimizer": true,
                "ignore_file_names": false
            ]
        ]
        
        sendRequest(parameters)
    }
    
    func startQRCodeLogin() {
        let request: [String: Any] = [
            "@type": "setAuthenticationPhoneNumber",
            "phone_number": "",
            "settings": [
                "@type": "phoneNumberAuthenticationSettings",
                "allow_flash_call": false,
                "allow_missed_call": false,
                "is_current_phone_number": false,
                "allow_sms_retriever_api": false
            ]
        ]
        
        sendRequest(request)
    }
    
    func downloadFile(fileId: Int32) async throws -> Data {
        return try await withCheckedThrowingContinuation { continuation in
            let request: [String: Any] = [
                "@type": "downloadFile",
                "file_id": fileId,
                "priority": 1,
                "offset": 0,
                "limit": 0,
                "synchronous": true
            ]
            
            sendRequest(request)
            
            // TODO: Implement proper async response handling
            DispatchQueue.global().asyncAfter(deadline: .now() + 5) {
                continuation.resume(throwing: NSError(domain: "TelegramClient", code: -1, userInfo: [NSLocalizedDescriptionKey: "Download timeout"]))
            }
        }
    }
    
    private func sendRequest(_ request: [String: Any]) {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: request),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            logger.error("Failed to serialize request")
            return
        }
        
        logger.debug("Sending request: \(request["@type"] as? String ?? "unknown")")
        bridge.sendJSON(jsonString)
    }
}