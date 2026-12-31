"""Add the explicitly local gift mode to the pinned Telegram-iOS source tree."""

from pathlib import Path


BRIDGE = '"//submodules/MonkeyGram:MonkeyGram",'


def replace(source: str, old: str, new: str, expected: int = 1) -> str:
    if source.count(old) != expected:
        raise ValueError(f"Telegram-iOS source has changed around {old.splitlines()[0]!r}")
    return source.replace(old, new)


def gift_options(source: str) -> str:
    source = "import MonkeyGram\n" + source
    source = replace(source, "    let opensCollectibles: Bool\n", """    let opensCollectibles: Bool
    let monkeyGramVisual: Bool
""")
    source = replace(source, "        opensCollectibles: Bool,\n", """        opensCollectibles: Bool,
        monkeyGramVisual: Bool,
""")
    source = replace(source, "        opensCollectibles: Bool = false,\n", """        opensCollectibles: Bool = false,
        monkeyGramVisual: Bool = false,
""")
    source = replace(source, "        self.opensCollectibles = opensCollectibles\n", """        self.opensCollectibles = opensCollectibles
        self.monkeyGramVisual = monkeyGramVisual
""")
    source = replace(source, "        if lhs.context !== rhs.context {",
                     "        if lhs.monkeyGramVisual != rhs.monkeyGramVisual || lhs.context !== rhs.context {")
    source = replace(source, "            opensCollectibles: opensCollectibles,\n", """            opensCollectibles: opensCollectibles,
            monkeyGramVisual: monkeyGramVisual,
""")
    source = replace(source, "                        let filteredGifts: [StarGift] = sortedGifts.filter {\n", """                        let filteredGifts: [StarGift] = sortedGifts.filter {
                            if self.component?.monkeyGramVisual == true {
                                guard case let .generic(gift) = $0,
                                      (15...100).contains(gift.price), gift.availability?.remains != 0,
                                      (gift.availability?.resale ?? 0) == 0,
                                      gift.upgradeStars == nil, !gift.flags.contains(.isAuction),
                                      !gift.flags.contains(.requiresPremium) else { return false }
                            }
""")
    source = replace(source, "                if case let .generic(gift) = gift {\n                    if !skipDateCheck", """                if component.monkeyGramVisual {
                    guard case let .generic(gift) = gift else { return }
                    mainController.push(GiftSetupScreen(
                        context: context, peerId: component.peerId, subject: .starGift(gift, nil),
                        monkeyGramVisual: true
                    ))
                    return
                }
                if case let .generic(gift) = gift {
                    if !skipDateCheck""")
    source = replace(source, "            let isPremiumDisabled = premiumConfiguration",
                     "            let isPremiumDisabled = component.monkeyGramVisual || premiumConfiguration")
    source = replace(source, "            if (state.starGifts ?? []).isEmpty && !(state.transferStarGifts ?? []).isEmpty {",
                     "            if !component.monkeyGramVisual && (state.starGifts ?? []).isEmpty && !(state.transferStarGifts ?? []).isEmpty {")
    source = replace(source, "                if hasResale {", "                if hasResale && !component.monkeyGramVisual {")
    source = replace(source, "            let hasAnyGifts = hasGenericGifts || hasTransferGifts", """            if component.monkeyGramVisual { hasTransferGifts = false }
            let hasAnyGifts = hasGenericGifts || hasTransferGifts""")
    source = replace(source, "string: strings.Stars_Purchase_Balance,",
                     'string: component.monkeyGramVisual ? "Визуальный баланс" : strings.Stars_Purchase_Balance,')
    source = replace(source, "            let formattedBalance = formatStarsAmountText(self.starsState?.balance ?? StarsAmount.zero,", """            let balance: StarsAmount
            if component.monkeyGramVisual, #available(iOS 16.0, *) {
                balance = StarsAmount(value: NativeVisualGifts.stars, nanos: 0)
            } else {
                balance = self.starsState?.balance ?? StarsAmount.zero
            }
            let formattedBalance = formatStarsAmountText(balance,""")
    source = replace(source, "                premiumTitleString = strings.Gift_Options_Gift_Title",
                     '                premiumTitleString = component.monkeyGramVisual ? "Визуальные подарки" : strings.Gift_Options_Gift_Title')
    source = replace(source, "                premiumDescriptionRawString = strings.Gift_Options_Gift_Text(peerName).string",
                     '                premiumDescriptionRawString = component.monkeyGramVisual ? "Подарок увидите только вы. [Коллекционные MonkeyGram](monkeygram://collectibles)" : strings.Gift_Options_Gift_Text(peerName).string')
    source = replace(source, "                        let introController: ViewController\n", """                        if component.monkeyGramVisual {
                            if #available(iOS 16.0, *),
                               let current = environment.controller(),
                               let navigation = current.navigationController as? NavigationController,
                               let peer = self.state?.peer {
                                let context = component.context
                                NativeVisualGifts.openCollectibles(from: current, accountId: context.account.peerId.toInt64(),
                                                                  peerId: peer.id.toInt64(), peerName: peer.compactDisplayTitle) {
                                    context.sharedContext.navigateToChatController(NavigateToChatControllerParams(
                                        navigationController: navigation, context: context, chatLocation: .peer(peer)
                                    ))
                                }
                            }
                            return
                        }
                        let introController: ViewController
""")
    source = replace(source, "                                let introController = component.context.sharedContext.makeStarsIntroScreen",
                     "                                guard !component.monkeyGramVisual else { return }\n                                let introController = component.context.sharedContext.makeStarsIntroScreen")
    return source


def gift_setup(source: str) -> str:
    source = "import MonkeyGram\n" + source
    source = replace(source, "    let subject: GiftSetupScreen.Subject\n", """    let subject: GiftSetupScreen.Subject
    let monkeyGramVisual: Bool
""")
    source = replace(source, "        completion: (() -> Void)? = nil\n", """        monkeyGramVisual: Bool = false,
        completion: (() -> Void)? = nil
""", expected=2)
    source = replace(source, "        self.subject = subject\n", """        self.subject = subject
        self.monkeyGramVisual = monkeyGramVisual
""")
    source = replace(source, "            auctionAcquiredGifts: auctionAcquiredGifts,\n            completion:", """            auctionAcquiredGifts: auctionAcquiredGifts,
            monkeyGramVisual: monkeyGramVisual,
            completion:""")
    proceed = "        @objc private func proceed() {\n"
    source = replace(source, proceed, proceed + """            if let component = self.component, component.monkeyGramVisual {
                if #available(iOS 16.0, *) {
                    self.proceedWithMonkeyGramGift(component)
                }
                return
            }
""")
    source = replace(source, "        private func proceedWithPremiumGift() {", """        @available(iOS 16.0, *)
        private func proceedWithMonkeyGramGift(_ component: GiftSetupScreenComponent) {
            guard !self.inProgress, case let .starGift(gift, _) = component.subject,
                  let peerName = self.peerMap[component.peerId]?.compactDisplayTitle,
                  let controller = self.environment?.controller(),
                  let navigation = controller.navigationController as? NavigationController else { return }
            var note = ""
            if let input = self.inputPanel.view as? MessageInputPanelComponent.View {
                guard input.canDeactivateInput() else { input.animateError(); return }
                if case let .text(text) = input.getSendMessageInput() { note = text.string }
            }
            guard NativeVisualGifts.sendStarGift(
                accountId: component.context.account.peerId.toInt64(), peerId: component.peerId.toInt64(),
                peerName: peerName, giftId: gift.id, price: gift.price, note: note
            ) else { return }
            self.inProgress = true
            let controllers = navigation.viewControllers.filter {
                !($0 is GiftSetupScreen) && !($0 is GiftOptionsScreenProtocol) && !($0 is PeerInfoScreen)
            }
            if let index = controllers.lastIndex(where: { controller in
                guard let chat = controller as? ChatController else { return false }
                if case .peer(id: component.peerId) = chat.chatLocation { return true }
                return false
            }) {
                navigation.setViewControllers(Array(controllers[...index]), animated: true)
            } else {
                let chat = component.context.sharedContext.makeChatController(
                    context: component.context, chatLocation: .peer(id: component.peerId),
                    subject: nil, botStart: nil, mode: .standard(.default), params: nil
                )
                navigation.setViewControllers(controllers + [chat], animated: true)
            }
        }

        private func proceedWithPremiumGift() {""")
    source = replace(source, "                let buttonTitle = isSelfGift ? environment.strings.Gift_Send_Buy : environment.strings.Gift_Send_Send",
                     '                let buttonTitle = component.monkeyGramVisual ? "Отправить визуально" : (isSelfGift ? environment.strings.Gift_Send_Buy : environment.strings.Gift_Send_Send)')
    source = replace(source, "                if let availability = starGift.availability, availability.remains == 0 {", """                if component.monkeyGramVisual, #available(iOS 16.0, *) {
                    buttonIsEnabled = NativeVisualGifts.stars >= starGift.price
                }
                if let availability = starGift.availability, availability.remains == 0 {""")
    return source


def profile(source: str) -> str:
    source = "import GiftOptionsScreen\nimport MonkeyGram\n" + source
    hook = "        let premiumGiftOptions = self.data?.premiumGiftOptions ?? []\n"
    return replace(source, hook, """        let recipient = self.data?.peer?.id ?? self.peerId
        if #available(iOS 16.0, *), recipient.namespace == Namespaces.Peer.CloudUser,
           recipient != self.context.account.peerId {
            guard let stars = self.context.starsContext else { return }
            let screen = GiftOptionsScreen(
                context: self.context, starsContext: stars, peerId: recipient,
                premiumOptions: [], hasBirthday: false, monkeyGramVisual: true
            )
            screen.navigationPresentation = .modal
            controller.push(screen)
            return
        }
""" + hook)


def settings_legacy(source: str) -> str:
    if 'AnyHashable("monkeygram.settings")' in source:
        return source
    if "import MonkeyGram\n" not in source:
        source = "import MonkeyGram\n" + source
    source = replace(source, "            let items = self.isSettings ? settingsItems(",
                     "            var items = self.isSettings ? settingsItems(")
    return replace(source, "            contentHeight += headerHeight\n", """            if self.isSettings, #available(iOS 16.0, *) {
                items.append((AnyHashable("monkeygram.settings"), [
                    PeerInfoScreenDisclosureItem(id: 0, text: "MonkeyGram", icon: nil, action: { [weak self] in
                        guard let controller = self?.controller else { return }
                        MonkeyGramUIBridge.openSettings(from: controller)
                    })
                ]))
            }

            contentHeight += headerHeight
""")


def settings_screen(source: str) -> str:
    source = "import MonkeyGram\n" + source
    source = replace(source, "                guard let self, let action = self.rowActions[id] else {", """                if id == "monkeygram.settings", #available(iOS 16.0, *) {
                    if let controller = self?.controller {
                        MonkeyGramUIBridge.openSettings(from: controller)
                    }
                    return
                }
                guard let self, let action = self.rowActions[id] else {""")
    source = replace(source, "                let rows = SettingsRowBuilder.build(",
                     "                var rows = SettingsRowBuilder.build(")
    return replace(source, r"                let usedIds = Set(rows.sections.flatMap { $0.rows.map(\.id) })", """                if #available(iOS 16.0, *) {
                    let row = ProfileScreenComponent.disclosureRow(
                        id: "monkeygram.settings", icon: nil, title: "MonkeyGram", value: .none,
                        rowsContext: rowsContext, contents: &contents
                    )
                    rows.sections.append(ProfileSectionStackView.Section(
                        id: "monkeygram.settings", header: nil, rows: [row], footer: nil
                    ))
                }
""" + r"                let usedIds = Set(rows.sections.flatMap { $0.rows.map(\.id) })")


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


def profile_screen_deps(source: str) -> str:
    if BRIDGE in source:
        return source
    return replace(source, '    deps = [\n        "//submodules/AccountContext",',
                   f'    deps = [\n        {BRIDGE}\n        "//submodules/AccountContext",')


def apply(telegram: Path) -> None:
    base = telegram / "submodules/TelegramUI"
    components = base / "Components"
    options = components / "Gifts/GiftOptionsScreen"
    setup = components / "Gifts/GiftSetupScreen"
    peer = components / "PeerInfo/PeerInfoScreen"
    settings = components / "PeerInfo/ProfileScreen"
    patches = {
        options / "Sources/GiftOptionsScreen.swift": gift_options,
        options / "BUILD": lambda source: add_dep(source, BRIDGE),
        setup / "Sources/GiftSetupScreen.swift": gift_setup,
        setup / "BUILD": lambda source: add_dep(source, BRIDGE),
        peer / "Sources/PeerInfoScreen.swift": profile,
        peer / "BUILD": lambda source: add_dep(
            add_dep(source, BRIDGE), '"//submodules/TelegramUI/Components/Gifts/GiftOptionsScreen",'
        ),
        settings / "Sources/Settings/SettingsScreenComponent.swift": settings_screen,
        settings / "BUILD": profile_screen_deps,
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
    legacy_path = peer / "Sources/PeerInfoScreen.swift"
    legacy_source = changes[legacy_path] if legacy_path in changes else legacy_path.read_text()
    changes[legacy_path] = settings_legacy(legacy_source)
    for path, source in changes.items():
        path.write_text(source)
