import UIKit
import WebKit
import UserNotifications

final class ViewController: UIViewController, WKNavigationDelegate, WKScriptMessageHandler {
    private var webView: WKWebView!

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 11/255, green: 23/255, blue: 34/255, alpha: 1)
                : UIColor(red: 240/255, green: 249/255, blue: 255/255, alpha: 1)
        }

        let contentController = WKUserContentController()
        contentController.add(WeakMessageHandler(target: self), name: "patiIOS")

        let config = WKWebViewConfiguration()
        config.userContentController = contentController
        config.websiteDataStore = .default()
        config.defaultWebpagePreferences.allowsContentJavaScript = true

        webView = WKWebView(frame: .zero, configuration: config)
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.scrollView.bounces = true

        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)
        ])

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(refreshNotificationState),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )

        if let indexURL = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "Web") {
            webView.loadFileURL(indexURL, allowingReadAccessTo: indexURL.deletingLastPathComponent())
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        webView?.configuration.userContentController.removeScriptMessageHandler(forName: "patiIOS")
    }

    // MARK: - WKNavigationDelegate
    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        if let url = navigationAction.request.url, url.isFileURL {
            decisionHandler(.allow)
        } else {
            decisionHandler(.cancel)
        }
    }

    // MARK: - WKScriptMessageHandler
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "patiIOS",
              let body = message.body as? [String: Any],
              let action = body["action"] as? String else { return }

        switch action {
        case "ready":
            refreshNotificationState()
        case "requestNotif":
            requestNotificationPermission()
        case "notify":
            let title = (body["title"] as? String) ?? "Pati Karne"
            let text = (body["body"] as? String) ?? ""
            let id = (body["id"] as? String) ?? UUID().uuidString
            scheduleLocalNotification(title: title, body: text, id: id)
        case "exportJson":
            if let json = body["json"] as? String {
                exportJSON(json)
            }
        case "print":
            printHealthCard()
        default:
            break
        }
    }

    // MARK: - Notifications
    @objc private func refreshNotificationState() {
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            let state: String
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                state = "granted"
            case .denied:
                state = "denied"
            default:
                state = "default"
            }
            DispatchQueue.main.async {
                self?.webView?.evaluateJavaScript("window.onIOSNotifChange && window.onIOSNotifChange('\(state)')")
            }
        }
    }

    private func requestNotificationPermission() {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { [weak self] settings in
            if settings.authorizationStatus == .denied {
                DispatchQueue.main.async {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                return
            }
            center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
                self?.refreshNotificationState()
            }
        }
    }

    private func scheduleLocalNotification(title: String, body: String, id: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let req = UNNotificationRequest(identifier: "patikarne-\(id)", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req, withCompletionHandler: nil)
    }

    // MARK: - Export & Print
    private func exportJSON(_ json: String) {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("pati-karne-yedek.json")
        do {
            try json.write(to: tmp, atomically: true, encoding: .utf8)
            let activity = UIActivityViewController(activityItems: [tmp], applicationActivities: nil)
            if let pop = activity.popoverPresentationController {
                pop.sourceView = view
                pop.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
                pop.permittedArrowDirections = []
            }
            present(activity, animated: true)
        } catch {
            webView.evaluateJavaScript("window.onAndroidExportResult && window.onAndroidExportResult(false)")
        }
    }

    private func printHealthCard() {
        let controller = UIPrintInteractionController.shared
        let info = UIPrintInfo(dictionary: nil)
        info.outputType = .general
        info.jobName = "Pati Karne"
        controller.printInfo = info
        controller.printFormatter = webView.viewPrintFormatter()
        controller.present(animated: true, completionHandler: nil)
    }
}

private final class WeakMessageHandler: NSObject, WKScriptMessageHandler {
    weak var target: WKScriptMessageHandler?
    init(target: WKScriptMessageHandler) { self.target = target }
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        target?.userContentController(userContentController, didReceive: message)
    }
}
