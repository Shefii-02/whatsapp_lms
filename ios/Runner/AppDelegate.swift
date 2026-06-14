import UIKit
import Flutter
import PushKit
import CallKit
import AVFoundation

@main
@objc class AppDelegate: FlutterAppDelegate, PKPushRegistryDelegate, CXProviderDelegate {

    var callProvider: CXProvider?
    var methodChannel: FlutterMethodChannel?
    private var cachedVoipToken: String?

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        GeneratedPluginRegistrant.register(with: self)

        let controller = window?.rootViewController as? FlutterViewController
        if let controller = controller {
            methodChannel = FlutterMethodChannel(
                name: "voip_channel",
                binaryMessenger: controller.binaryMessenger
            )
        }

        let voipRegistry = PKPushRegistry(queue: DispatchQueue.main)
        voipRegistry.delegate = self
        voipRegistry.desiredPushTypes = [.voIP]

        let config = CXProviderConfiguration(localizedName: "Nexus Learning")
        config.includesCallsInRecents = false
        config.supportsVideo = false
        config.maximumCallsPerCallGroup = 1

        callProvider = CXProvider(configuration: config)
        callProvider?.setDelegate(self, queue: nil)

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    func pushRegistry(_ registry: PKPushRegistry,
                      didReceiveIncomingPushWith payload: PKPushPayload,
                      for type: PKPushType,
                      completion: @escaping () -> Void) {
        let data = payload.dictionaryPayload
        let callerName = data["caller_name"] as? String ?? "Teacher"
        let update = CXCallUpdate()
        update.remoteHandle = CXHandle(type: .generic, value: callerName)
        update.hasVideo = false
        callProvider?.reportNewIncomingCall(with: UUID(), update: update) { error in
            if let error = error { print("❌ CallKit error: \(error)") }
        }
        completion()
    }

    func pushRegistry(_ registry: PKPushRegistry,
                      didUpdate pushCredentials: PKPushCredentials,
                      for type: PKPushType) {
        let token = pushCredentials.token.map { String(format: "%02x", $0) }.joined()
        print("📲 VoIP Token: \(token)")
        if let channel = methodChannel {
            channel.invokeMethod("voipToken", arguments: token)
        } else {
            cachedVoipToken = token
        }
    }

    func pushRegistry(_ registry: PKPushRegistry, didInvalidatePushTokenFor type: PKPushType) {}

    func providerDidReset(_ provider: CXProvider) {}

    func provider(_ provider: CXProvider, perform action: CXAnswerCallAction) {
        methodChannel?.invokeMethod("callAccepted", arguments: nil)
        action.fulfill()
    }

    func provider(_ provider: CXProvider, perform action: CXEndCallAction) {
        methodChannel?.invokeMethod("callEnded", arguments: nil)
        action.fulfill()
    }

    func provider(_ provider: CXProvider, didActivate audioSession: AVAudioSession) {}
    func provider(_ provider: CXProvider, didDeactivate audioSession: AVAudioSession) {}
}