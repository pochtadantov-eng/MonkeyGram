"""Add the explicitly local gift mode to the pinned Telegram-iOS source tree."""

from pathlib import Path


BRIDGE = '"//submodules/MonkeyGram:MonkeyGram",'


def replace(source: str, old: str, new: str, expected: int = 1) -> str:
    if source.count(old) != expected:
        raise ValueError(f"Telegram-iOS source has changed around {old.splitlines()[0]!r}")
    return source.replace(old, new)


def gift_options(source: str) -> str:
    source = replace(source, "import UndoUI\n", "import UndoUI\nimport MonkeyGram\n")
    source = replace(source, "    let hasBirthday: Bool\n", """    let hasBirthday: Bool
    let monkeyGramVisual: Bool
""")
    source = replace(source, "        hasBirthday: Bool,\n        completion:", """        hasBirthday: Bool,
        monkeyGramVisual: Bool = false,
        completion:""", expected=2)
    source = replace(source, "        self.hasBirthday = hasBirthday\n", """        self.hasBirthday = hasBirthday
        self.monkeyGramVisual = monkeyGramVisual
""")
    source = replace(source, "        if lhs.context !== rhs.context {", """        if lhs.monkeyGramVisual != rhs.monkeyGramVisual || lhs.context !== rhs.context {""")
    source = replace(source, "                    let filteredGifts: [StarGift] = sortedGifts.filter {\n", """                    let filteredGifts: [StarGift] = sortedGifts.filter {
                        if self.component?.monkeyGramVisual == true {
                            guard (15...100).contains($0.price), $0.availability?.remains != 0, $0.soldOut == nil else {
                                return false
                            }
                        }
""")
    source = replace(source, "                                                        subject: .starGift(gift),\n", """                                                        subject: .starGift(gift),
                                                        monkeyGramVisual: component.monkeyGramVisual,
""")
    source = replace(source, "            if self.component == nil {\n                self.starsStateDisposable", """            if self.component == nil && !component.monkeyGramVisual {
                self.starsStateDisposable""")
    source = replace(source, "            let balanceTitleSize = self.balanceTitle.update(", """            let visualBalance: StarsAmount?
            if component.monkeyGramVisual, #available(iOS 16.0, *) {
                visualBalance = StarsAmount(value: NativeVisualGifts.stars, nanos: 0)
            } else {
                visualBalance = nil
            }
            let balanceTitleSize = self.balanceTitle.update(""")
    source = replace(source, "string: strings.Stars_Purchase_Balance,", 'string: component.monkeyGramVisual ? "Визуальный баланс" : strings.Stars_Purchase_Balance,')
    source = replace(source, "self.starsState?.balance ?? StarsAmount.zero", "visualBalance ?? self.starsState?.balance ?? StarsAmount.zero")
    source = replace(source, "            if let premiumProducts = state.premiumProducts {", "            if !component.monkeyGramVisual, let premiumProducts = state.premiumProducts {")
    source = replace(source, "string: strings.Gift_Options_Gift_Title,", 'string: component.monkeyGramVisual ? "Визуальные подарки" : strings.Gift_Options_Gift_Title,')
    source = replace(source, "parseMarkdownIntoAttributedString(strings.Gift_Options_Gift_Text(peerName).string,", 'parseMarkdownIntoAttributedString(component.monkeyGramVisual ? "Подарок увидите только вы. Получатель: \\(peerName)." : strings.Gift_Options_Gift_Text(peerName).string,')
    source = replace(source, "                        let introController = component.context.sharedContext.makeStarsIntroScreen", """                        guard !component.monkeyGramVisual else { return }
                        let introController = component.context.sharedContext.makeStarsIntroScreen""")
    source = replace(source, "            hasBirthday: hasBirthday,\n            completion:", """            hasBirthday: hasBirthday,
            monkeyGramVisual: monkeyGramVisual,
            completion:""")
    # Keep Premium and its navigation out of this catalog.
    source = replace(source, "            let premiumTitleSize = self.premiumTitle.update(", """            if !component.monkeyGramVisual {
            let premiumTitleSize = self.premiumTitle.update(""")
    source = replace(source, "            if self.chevronImage == nil", """            }
            if self.chevronImage == nil""")
    source = replace(source, "            let premiumDescriptionString = parseMarkdown", """            if !component.monkeyGramVisual {
            let premiumDescriptionString = parseMarkdown""")
    source = replace(source, "            contentHeight += 11.0", """            contentHeight += 11.0
            }""")
    return source


def gift_setup(source: str) -> str:
    source = replace(source, "import ProgressNavigationButtonNode\n", "import ProgressNavigationButtonNode\nimport MonkeyGram\n")
    source = replace(source, "    let subject: GiftSetupScreen.Subject\n", """    let subject: GiftSetupScreen.Subject
    let monkeyGramVisual: Bool
""")
    source = replace(source, "        completion: (() -> Void)? = nil\n", """        monkeyGramVisual: Bool = false,
        completion: (() -> Void)? = nil
""", expected=2)
    source = replace(source, "        self.subject = subject\n", """        self.subject = subject
        self.monkeyGramVisual = monkeyGramVisual
""")
    source = replace(source, "        if lhs.subject != rhs.subject {", "        if lhs.monkeyGramVisual != rhs.monkeyGramVisual || lhs.subject != rhs.subject {")
    source = replace(source, "            subject: subject,\n            completion:", """            subject: subject,
            monkeyGramVisual: monkeyGramVisual,
            completion:""")
    proceed_guard = """        @objc private func proceed() {
            guard let component = self.component else {
                return
            }
"""
    source = replace(source, proceed_guard, proceed_guard + """
            // Return from this branch even if there is no balance or navigation controller.
            if component.monkeyGramVisual {
                if #available(iOS 16.0, *) {
                    self.proceedWithMonkeyGramGift(component)
                }
                return
            }
""")
    source = replace(source, "        private func proceedWithPremiumGift() {", """        @available(iOS 16.0, *)
        private func proceedWithMonkeyGramGift(_ component: GiftSetupScreenComponent) {
            guard !self.inProgress, case let .starGift(gift) = component.subject,
                  gift.availability?.remains != 0, gift.soldOut == nil,
                  let peerName = self.peerMap[component.peerId]?.compactDisplayTitle,
                  let controller = self.environment?.controller(),
                  let navigation = controller.navigationController as? NavigationController else {
                return
            }
            guard NativeVisualGifts.sendStarGift(
                accountId: component.context.account.peerId.toInt64(),
                peerId: component.peerId.toInt64(),
                peerName: peerName,
                giftId: gift.id,
                price: gift.price,
                note: self.textInputState.text.string
            ) else {
                return
            }

            self.inProgress = true
            let controllers = navigation.viewControllers.filter {
                !($0 is GiftSetupScreen) && !($0 is GiftOptionsScreenProtocol) && !($0 is PeerInfoScreen)
            }
            if let chatIndex = controllers.lastIndex(where: { controller in
                guard let chat = controller as? ChatController else { return false }
                if case .peer(id: component.peerId) = chat.chatLocation { return true }
                return false
            }) {
                navigation.setViewControllers(Array(controllers[...chatIndex]), animated: true)
            } else {
                let chat = component.context.sharedContext.makeChatController(
                    context: component.context, chatLocation: .peer(id: component.peerId),
                    subject: nil, botStart: nil, mode: .standard(.default), params: nil
                )
                navigation.setViewControllers(controllers + [chat], animated: true)
            }
        }

        private func proceedWithPremiumGift() {""")
    source = replace(source, "            let buttonString: String\n", """            let buttonString: String
            let sendTitle = component.monkeyGramVisual ? "Отправить визуально" : environment.strings.Gift_Send_Send
""")
    source = replace(source, r'buttonString = "\(environment.strings.Gift_Send_Send)', r'buttonString = "\(sendTitle)', expected=2)
    source = replace(source, "                if let availability = starGift.availability, availability.remains == 0 {", """                if component.monkeyGramVisual, #available(iOS 16.0, *) {
                    buttonIsEnabled = NativeVisualGifts.stars >= starGift.price && !peerName.isEmpty && !self.inProgress
                }
                if let availability = starGift.availability, availability.remains == 0 {""")
    source = replace(source, "title: environment.strings.Gift_Send_SendShort,", 'title: component.monkeyGramVisual ? "Визуально" : environment.strings.Gift_Send_SendShort,')
    return source


def profile(source: str) -> str:
    source = replace(source, "import UrlHandling\n", "import UrlHandling\nimport GiftOptionsScreen\nimport MonkeyGram\n")
    source = replace(source, "    private func openPremiumGift() {\n", """    private func openPremiumGift() {
        if #available(iOS 16.0, *),
           self.peerId.namespace == Namespaces.Peer.CloudUser,
           self.peerId != self.context.account.peerId {
            guard let stars = self.context.starsContext, let controller = self.controller else { return }
            let screen = GiftOptionsScreen(
                context: self.context, starsContext: stars, peerId: self.peerId,
                premiumOptions: [], hasBirthday: false, monkeyGramVisual: true
            )
            screen.navigationPresentation = .modal
            controller.push(screen)
            return
        }
""")

    return replace(source, "                        items.append(.action(ContextMenuActionItem(text: presentationData.strings.Profile_SendGift,", """                        if #available(iOS 16.0, *), let controller = strongSelf.controller,
                           let navigation = controller.navigationController as? NavigationController {
                            items.append(.action(ContextMenuActionItem(text: "Коллекционные · MonkeyGram", icon: { theme in
                                generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Gift"), color: theme.contextMenu.primaryColor)
                            }, action: { [weak self, weak controller, weak navigation] _, finish in
                                finish(.dismissWithoutContent)
                                guard let self, let controller, let navigation else { return }
                                let context = self.context
                                let peer = EnginePeer(user)
                                NativeVisualGifts.openCollectibles(from: controller, accountId: context.account.peerId.toInt64(),
                                                                  peerId: peer.id.toInt64(), peerName: peer.compactDisplayTitle) {
                                    context.sharedContext.navigateToChatController(NavigateToChatControllerParams(
                                        navigationController: navigation, context: context, chatLocation: .peer(peer)
                                    ))
                                }
                            })))
                        }
                        items.append(.action(ContextMenuActionItem(text: presentationData.strings.Profile_SendGift,""")


def chat(source: str) -> str:
    source = replace(source, "import UIKit\n", "import UIKit\nimport MonkeyGram\n")
    return replace(source, "        super.viewDidAppear(animated)\n", """        super.viewDidAppear(animated)
        if #available(iOS 16.0, *), case let .peer(peerId) = self.chatLocation {
            NativeVisualGifts.showInChat(self, accountId: self.context.account.peerId.toInt64(),
                                        peerId: peerId.toInt64(), navigationBottom: self.navigationBar?.frame.maxY ?? 0)
        }
""")


def add_dep(source: str, dependency: str) -> str:
    if dependency in source:
        return source
    return replace(source, "    deps = [\n", f"    deps = [\n        {dependency}\n")


def apply(telegram: Path) -> None:
    base = telegram / "submodules/TelegramUI"
    components = base / "Components"
    options = components / "Gifts/GiftOptionsScreen"
    setup = components / "Gifts/GiftSetupScreen"
    peer = components / "PeerInfo/PeerInfoScreen"
    patches = {
        options / "Sources/GiftOptionsScreen.swift": gift_options,
        options / "BUILD": lambda source: add_dep(source, BRIDGE),
        setup / "Sources/GiftSetupScreen.swift": gift_setup,
        setup / "BUILD": lambda source: add_dep(source, BRIDGE),
        peer / "Sources/PeerInfoScreen.swift": profile,
        peer / "BUILD": lambda source: add_dep(
            add_dep(source, BRIDGE), '"//submodules/TelegramUI/Components/Gifts/GiftOptionsScreen",'
        ),
        base / "Sources/ChatController.swift": chat,
    }
    marker = "// MonkeyGram native visual gifts"
    changes = {}
    for path, patch in patches.items():
        source = path.read_text()
        if path.suffix == ".swift":
            if source.startswith(marker):
                continue
            changes[path] = marker + "\n" + patch(source)
        else:
            changes[path] = patch(source)
    for path, source in changes.items():
        path.write_text(source)
