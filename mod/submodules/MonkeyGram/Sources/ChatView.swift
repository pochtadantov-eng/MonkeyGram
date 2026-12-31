import SwiftUI

@available(iOS 16.0, *)
struct ChatView: View {
    @EnvironmentObject var store: Store
    let peer: Peer

    @State private var draft = ""
    @State private var showProfile: Bool
    @State private var openMarketAfterProfile = false
    @State private var incomingGift = false
    @State private var editing: UUID?
    @State private var draftBeforeEditing = ""
    @FocusState private var composerFocused: Bool
    @State private var showMarket = false
    @State private var showMoney = false
    @State private var addAfter: UUID?
    @State private var localeHint: String?
    @State private var animatingGift: GiftReceipt?
    @State private var pendingGift: GiftReceipt?
    @State private var animatingMoney: (amount: Double, currency: Currency)?

    init(peer: Peer, opensProfile: Bool = false) {
        self.peer = peer
        self._showProfile = State(initialValue: opensProfile)
    }

    var body: some View {
        ZStack {
            TG.chatBg.ignoresSafeArea()
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(store.messages(for: peer.id)) { msg in
                                MessageBubble(
                                    message: msg,
                                    onAddMessage: { addAfter = msg.id },
                                    onEditVisually: { beginEditing(msg) },
                                    onChangeLocale: { changeLocale() }
                                )
                                .id(msg.id)
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 12)
                    }
                    .onAppear {
                        if let last = store.messages(for: peer.id).last {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                    .onChange(of: store.messages.count) { _ in
                        if let last = store.messages(for: peer.id).last {
                            withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                        }
                    }
                }

                if editing != nil {
                    HStack {
                        Label("Визуальная правка", systemImage: "pencil")
                        Spacer()
                        Button("Отмена", action: finishEditing)
                    }
                    .font(.footnote)
                    .padding(.horizontal)
                }
                ChatComposer(draft: $draft, focused: $composerFocused, onSend: send, onAttach: { showMoney = true })
            }

            if let g = animatingGift {
                GiftSendAnimationView(receipt: g) { animatingGift = nil }
                    .transition(.opacity)
            }
            if let m = animatingMoney {
                MoneyTransferAnimationView(amount: m.amount, currency: m.currency) { animatingMoney = nil }
                    .transition(.opacity)
            }
            if let hint = localeHint {
                LocaleHintView(text: hint)
                    .transition(.opacity)
            }
        }
        .navigationTitle(peer.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Button { showProfile = true } label: {
                    VStack(spacing: 2) {
                        Text(peer.name).font(.headline).foregroundStyle(.primary)
                        Text(peer.lastSeen).font(.caption2).foregroundStyle(.secondary)
                    }
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showProfile = true } label: {
                    AvatarView(peer: peer, size: 32)
                }
                .accessibilityLabel("Профиль")
                .contextMenu {
                    if store.canReceiveVisually {
                        Button { openMarket(incoming: true) } label: {
                            Label("Отправить себе подарок", systemImage: "gift.circle")
                        }
                    }
                    Button { openMarket(incoming: false) } label: { Label("Отправить подарок", systemImage: "gift") }
                    Button { showMoney = true } label: { Label("Отправить деньги", systemImage: "banknote") }
                    Button { showProfile = true } label: { Label("Профиль", systemImage: "person.circle") }
                    Button(role: .destructive) { changeLocale() } label: { Label("Сменить локаль", systemImage: "character.book.closed") }
                }
            }
        }
        .sheet(isPresented: $showProfile, onDismiss: {
            if openMarketAfterProfile {
                openMarketAfterProfile = false
                openMarket(incoming: false)
            }
        }) {
            NavigationStack {
                PeerProfileView(peer: peer) {
                    openMarketAfterProfile = true
                    showProfile = false
                }
            }
        }
        .sheet(isPresented: $showMarket, onDismiss: {
            animatingGift = pendingGift
            pendingGift = nil
        }) {
            NavigationStack {
                GiftMarketView(peer: peer, incoming: incomingGift) { gift, delivery, note in
                    pendingGift = store.sendGift(gift, to: peer, delivery: delivery, note: note)
                    return pendingGift != nil
                }
            }
        }
        .sheet(isPresented: $showMoney) {
            NavigationStack {
                SendMoneySheet(peer: peer) { amount, currency in
                    showMoney = false
                    if store.sendMoney(amount: amount, currency: currency, to: peer.id) {
                        animatingMoney = (amount, currency)
                    }
                }
            }
        }
        .sheet(item: Binding(get: { addAfter.map { AddMessageSheetTarget(id: $0) } }, set: { addAfter = $0?.id })) { target in
            AddMessageSheet(peerId: peer.id, afterMessageId: target.id) {
                addAfter = nil
            }
        }
    }

    private func openMarket(incoming: Bool) {
        incomingGift = incoming
        showMarket = true
    }

    private func beginEditing(_ message: ChatMessage) {
        if editing == nil { draftBeforeEditing = draft }
        editing = message.id
        draft = store.displayText(for: message)
        composerFocused = true
    }

    private func finishEditing() {
        editing = nil
        draft = draftBeforeEditing
        draftBeforeEditing = ""
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        if let messageId = editing {
            store.editVisually(messageId, text: text)
            finishEditing()
        } else {
            store.sendText(text, to: peer.id)
            draft = ""
        }
    }

    private func changeLocale() {
        let tag = store.cycleLocale(for: peer.id)
        let name: String
        switch tag {
        case "ru": name = "Русский"
        case "en": name = "English"
        case "emoji": name = "Emoji"
        default: name = tag
        }
        withAnimation { localeHint = "Локаль чата: \(name)" }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation { localeHint = nil }
        }
    }
}

struct AddMessageSheetTarget: Identifiable, Equatable {
    let id: UUID
}

@available(iOS 16.0, *)
struct ChatComposer: View {
    @Binding var draft: String
    var focused: FocusState<Bool>.Binding
    var onSend: () -> Void
    var onAttach: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onAttach) {
                Image(systemName: "paperclip").font(.title3)
                    .foregroundStyle(.secondary)
                    .frame(width: 32, height: 32)
            }
            TextField("Сообщение", text: $draft, axis: .vertical)
                .focused(focused)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Capsule().fill(Color(.systemBackground)))
                .overlay(Capsule().stroke(Color(.systemGray4), lineWidth: 0.5))

            Button(action: onSend) {
                Image(systemName: draft.isEmpty ? "mic.fill" : "paperplane.fill")
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(TG.accent))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }
}

@available(iOS 16.0, *)
struct LocaleHintView: View {
    let text: String
    var body: some View {
        VStack {
            Spacer()
            Text(text)
                .font(.footnote.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(.bottom, 90)
        }
        .allowsHitTesting(false)
    }
}
