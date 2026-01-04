import SwiftUI

public struct NewIdeaView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var ideaBody = ""
    
    let onSubmit: (String, String?) async -> Void
    
    public init(onSubmit: @escaping (String, String?) async -> Void) {
        self.onSubmit = onSubmit
    }
    
    public var body: some View {
        NavigationView {
            Form {
                Section("Title") {
                    TextField("Enter idea title", text: $title)
                }
                
                Section("Description") {
                    TextEditor(text: $ideaBody)
                        .frame(height: 150)
                }
            }
            .navigationTitle("New Idea")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Submit") {
                        Task {
                            await onSubmit(title, ideaBody.isEmpty ? nil : ideaBody)
                        }
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }
}