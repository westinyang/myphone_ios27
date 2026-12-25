import SwiftUI

struct IdentifierEditorSheet: View {
    let initial: Identifiers
    let onSave: (Identifiers) throws -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draft: IdentifierDraft
    @State private var saveFailure: String?
    @FocusState private var focusedField: IdentifierField?

    init(initial: Identifiers, onSave: @escaping (Identifiers) throws -> Void) {
        self.initial = initial
        self.onSave = onSave
        _draft = State(initialValue: IdentifierDraft(identifiers: initial))
    }

    private var errors: [IdentifierField: String] {
        IdentifierRules.errors(for: draft)
    }

    private var canSave: Bool {
        errors.isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("这些值只保存在此 App 中，用于生成演示条码，不代表真实设备标识符。")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(Color.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    fieldsPanel

                    if let saveFailure {
                        Label(saveFailure, systemImage: "exclamationmark.triangle.fill")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(PhoneTheme.destructive)
                            .accessibilityIdentifier("identifiers-save-error")
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(PhoneTheme.sheetSurface.ignoresSafeArea())
            .navigationTitle("编辑设备标识符")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                    .accessibilityIdentifier("identifiers-cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        save()
                    }
                    .fontWeight(.semibold)
                    .disabled(!canSave)
                    .accessibilityIdentifier("identifiers-save")
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("完成") {
                        focusedField = nil
                    }
                    .accessibilityIdentifier("keyboard-done")
                }
            }
        }
        .background(PhoneTheme.sheetSurface.ignoresSafeArea())
        .accessibilityIdentifier("identifiers-editor")
        .phoneSheetStyle()
        .onAppear {
            // A saved value must be valid; leaving focus empty avoids covering the form on entry.
            focusedField = nil
        }
    }

    private var fieldsPanel: some View {
        VStack(spacing: 0) {
            ForEach(Array(IdentifierField.allCases.enumerated()), id: \.element) { index, field in
                fieldRow(field)

                if index < IdentifierField.allCases.count - 1 {
                    Divider()
                        .padding(.leading, 16)
                }
            }
        }
        .padding(.horizontal, 16)
        .glassEffect(
            .regular,
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(PhoneTheme.controlRim, lineWidth: 0.6)
        }
    }

    private func fieldRow(_ field: IdentifierField) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(field.title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.secondary)

            fieldInput(field)

            if let message = errors[field] {
                Text(message)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(PhoneTheme.destructive)
                    .accessibilityIdentifier("error-\(field.rawValue)")
            }
        }
        .padding(.vertical, 13)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func fieldInput(_ field: IdentifierField) -> some View {
        let value = binding(for: field)

        if field == .serialNumber {
            TextField(field.placeholder, text: value)
                .font(.system(size: 17, weight: .medium))
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .keyboardType(.asciiCapable)
                .submitLabel(.done)
                .focused($focusedField, equals: field)
                .onSubmit { focusedField = nil }
                .accessibilityLabel(field.title)
                .accessibilityIdentifier(field.accessibilityIdentifier)
        } else {
            TextField(field.placeholder, text: value)
                .font(.system(size: 17, weight: .medium))
                .autocorrectionDisabled()
                .keyboardType(.numberPad)
                .focused($focusedField, equals: field)
                .accessibilityLabel(field.title)
                .accessibilityIdentifier(field.accessibilityIdentifier)
        }
    }

    private func binding(for field: IdentifierField) -> Binding<String> {
        Binding(
            get: {
                switch field {
                case .serialNumber: draft.serialNumber
                case .imei1: draft.imei1
                case .imei2: draft.imei2
                }
            },
            set: { newValue in
                saveFailure = nil
                switch field {
                case .serialNumber: draft.serialNumber = newValue
                case .imei1: draft.imei1 = newValue
                case .imei2: draft.imei2 = newValue
                }
            }
        )
    }

    private func save() {
        guard let validated = IdentifierRules.validated(draft) else { return }
        do {
            try onSave(validated)
            dismiss()
        } catch {
            saveFailure = "无法保存，请重试。"
        }
    }
}

