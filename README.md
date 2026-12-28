# MonkeyGram

SwiftUI iOS-прототип MonkeyGram.

## GitHub Actions

Workflow `Build MonkeyGram IPA` генерирует Xcode-проект через XcodeGen на macOS runner, собирает unsigned IPA и прикладывает ZIP в Artifacts.

Для установки на физический iPhone потребуется Apple Developer certificate и provisioning profile. Текущая сборка предназначена для проверки результата и не подписана Apple.
