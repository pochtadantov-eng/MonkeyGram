import SwiftUI

@available(iOS 16.0, *)
struct AddMessageSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    let peerId: String
    let afterMessageId: UUID
    var onDone: () -> Void

    @State private var text = ""
    @State private var fromMe = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Текст сообщения") {
                    TextField("Введите текст…", text: $text, axis: .vertical)
                        .lineLimit(2...6)
                }
                Section("Отправитель") {
                    Picker("От кого", selection: $fromMe) {
                        Text("Собеседник").tag(false)
                        Text("Вы").tag(true)
                    }
                    .pickerStyle(.segmented)
                }
                Section {
                    Text("Сообщение появится в чате сразу после выбранного. Виден только у вас на устройстве.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Добавить сообщение")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { onDone(); dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Вставить") {
                        store.insertSyntheticMessage(after: afterMessageId, text: text, fromMe: fromMe)
                        onDone()
                        dismiss()
                    }
                    .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
