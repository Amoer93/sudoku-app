/// 整套 App 只允许左右横屏；和工程文件里的 Info.plist 方向键保持一致。
enum AppOrientation {
    static let supportedNames = [
        "UIInterfaceOrientationLandscapeLeft",
        "UIInterfaceOrientationLandscapeRight"
    ]
}
