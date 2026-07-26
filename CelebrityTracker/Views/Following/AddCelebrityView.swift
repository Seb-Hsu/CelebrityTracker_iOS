//
//  AddCelebrityView.swift
//  CelebrityTracker
//
//  Created by Sebastian Hsu on 18/7/2026.
//

import SwiftUI

struct AddCelebrityView: View {
    @Environment(\.dismiss) private var dismiss

    @EnvironmentObject private var celebrityStore: CelebrityStore

    @State private var name = ""
    @State private var nativeName = ""
    @State private var handle = ""
    @State private var platform = "Instagram"

    @State private var showingDuplicateError = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Celebrity") {
                    TextField("Name", text: $name)
                    TextField("Native Name", text: $nativeName)
                    TextField("Handle", text: $handle)
                }

                Section("Platform") {
                    Picker("Platform", selection: $platform) {
                        Text("Instagram").tag("Instagram")
                        Text("Facebook").tag("Facebook")
                    }
                }
            }
            .navigationTitle("Following celebrity")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let celebrity = Celebrity(
                            name: name,
                            nativeName: nativeName,
                            handle: handle,
                            platform: platform,
                            initial: String(name.prefix(1)).uppercased()
                        )

                        do {
                            try celebrityStore.addCelebrity(celebrity)
                            dismiss()
                        } catch {
                            showingDuplicateError = true
                        }

                    }
                    .disabled(name.isEmpty || nativeName.isEmpty || handle.isEmpty)
                }
            }
        }
        .alert("Duplicate Celebrity", isPresented: $showingDuplicateError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This celebrity handle is already in your following list.")
        }
    }
}
