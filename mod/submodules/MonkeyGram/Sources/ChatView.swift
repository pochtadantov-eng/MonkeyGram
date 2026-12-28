import SwiftUI

struct ChatView: View {
    @EnvironmentObject var store: Store
    let peer: Peer

    @State private var draft = ""
    @State private var showProfile = false
    @State private var showMarket = false
    @State private var showMoney = false
    @State private var addAfter: UUID?
    @State private var localeHint: String?
    @State private var animatingGift: Gift?
    @State private var animatingMoney: (amount: Double, currency: Currency)?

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
                    .onChange(of: store.messages.count) { _, _ in
                        if let last = store.messages(for: peer.id).last {
                            withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                        }
                    }
                }

                ChatComposer(draft: $draft, onSend: send, onAttach: { showMoney = true })
            }

            if let g = animatingGift {
                GiftSendAnimationView(gift: g) { animatingGift = nil }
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
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button { showMarket = true } label: { Label("Отправить подарок", systemImage: "gift") }
                    Button { showMoney = true } label: { Label("Отправить деньги", systemImage: "banknote") }
                    Button { showProfile = true } label: { Label("Профиль", systemImage: "person.circle") }
                    Button(role: .destructive) { changeLocale() } label: { Label("Сменить локаль", systemImage: "character.book.closed") }
                } label: {
                    Image(systemName: "ellipsis").rotationEffect(.degrees(90))
                }
            }
        }
        .sheet(isPresented: $showProfile) {
            NavigationStack { PeerProfileView(peer: peer, onSendGift: { showProfile = false; showMarket = true }) }
        }
        .sheet(isPresented: $showMarket) {
            NavigationStack {
                GiftMarketView(peer: peer) { gift in
                    showMarket = false
                    if store.sendGift(gift, to: peer.id) {
                        animatingGift = gift
                    }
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

    private func send() {
        let t = draft.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return }
        store.sendText(t, to: peer.id)
        draft = ""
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

struct ChatComposer: View {
    @Binding var draft: String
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
