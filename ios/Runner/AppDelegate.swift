import Flutter
import UIKit
import awesome_notifications
import flutter_callkit_incoming

@main
@objc class AppDelegate: FlutterAppDelegate, PKPushRegistryDelegate, CXProviderDelegate {

    var callProvider: CXProvider?
    var methodChannel: FlutterMethodChannel?

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        let controller = window?.rootViewController as! FlutterViewController

        // ✅ Flutter MethodChannel
        methodChannel = FlutterMethodChannel(
            name: "voip_channel",
            binaryMessenger: controller.binaryMessenger
        )

        GeneratedPluginRegistrant.register(with: self)

        // ✅ Setup PushKit (VoIP)
        let voipRegistry = PKPushRegistry(queue: DispatchQueue.main)
        voipRegistry.delegate = self
        voipRegistry.desiredPushTypes = [.voIP]

        // ✅ Setup CallKit
        let config = CXProviderConfiguration(localizedName: "BookMyTeacher")
        config.includesCallsInRecents = false
        config.supportsVideo = false
        config.maximumCallsPerCallGroup = 1

        callProvider = CXProvider(configuration: config)
        callProvider?.setDelegate(self, queue: nil)

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    // ===============================
    // 🔔 RECEIVE VOIP PUSH
    // ===============================
    func pushRegistry(_ registry: PKPushRegistry,
                      didReceiveIncomingPushWith payload: PKPushPayload,
                      for type: PKPushType,
                      completion: @escaping () -> Void) {

                print("🔥 VoIP PUSH RECEIVED")
                print(payload.dictionaryPayload)

        let data = payload.dictionaryPayload

        let callerName = data["caller_name"] as? String ?? "Teacher"

        let update = CXCallUpdate()
        update.remoteHandle = CXHandle(type: .generic, value: callerName)
        update.hasVideo = false

        let uuid = UUID()

        callProvider?.reportNewIncomingCall(with: uuid, update: update) { error in
            if let error = error {
                print("❌ CallKit error: \(error.localizedDescription)")
            } else {
                print("✅ Incoming call displayed")
            }
        }

        completion()
    }

    // ===============================
    // 📲 VOIP TOKEN
    // ===============================
    func pushRegistry(_ registry: PKPushRegistry,
                      didUpdate pushCredentials: PKPushCredentials,
                      for type: PKPushType) {

        let token = pushCredentials.token.map { String(format: "%02x", $0) }.joined()
        print("📲 VoIP Token: \(token)")

        // Send token to Flutter
        methodChannel?.invokeMethod("voipToken", arguments: token)
    }

    func pushRegistry(_ registry: PKPushRegistry,
                      didInvalidatePushTokenFor type: PKPushType) {
        print("❌ VoIP token invalidated")
    }

    // ===============================
    // 📞 CALLKIT DELEGATE
    // ===============================

    // REQUIRED
    func providerDidReset(_ provider: CXProvider) {
        print("🔄 CallKit provider reset")
    }

    // ACCEPT CALL
    func provider(_ provider: CXProvider, perform action: CXAnswerCallAction) {
        print("✅ Call Accepted")

        methodChannel?.invokeMethod("callAccepted", arguments: nil)

        action.fulfill()
    }

    // END / REJECT CALL
    func provider(_ provider: CXProvider, perform action: CXEndCallAction) {
        print("❌ Call Ended")

        methodChannel?.invokeMethod("callEnded", arguments: nil)

        action.fulfill()
    }

    // OPTIONAL (recommended for audio handling)
    func provider(_ provider: CXProvider, didActivate audioSession: AVAudioSession) {
        print("🔊 Audio session activated")
    }

    func provider(_ provider: CXProvider, didDeactivate audioSession: AVAudioSession) {
        print("🔇 Audio session deactivated")
    }
}