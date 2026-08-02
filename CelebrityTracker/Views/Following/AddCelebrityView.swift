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
    //    @State private var handle = ""
    //    @State private var platform = "Instagram"

    @State private var showingDuplicateError = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                    TextField("Native Name (optional)", text: $nativeName)
                } footer: {
                    Text(
                        "Only needed if this celebrity is better known by a name in another script, e.g. Chinese."
                    )
                }

                //                Section("Platform") {
                //                    Picker("Platform", selection: $platform) {
                //                        Text("Instagram").tag("Instagram")
                //                        Text("Facebook").tag("Facebook")
                //                    }
                //                }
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

                        let generatedHandle = name.lowercased().filter {
                            $0.isLetter || $0.isNumber
                        }

                        let resolvedNativeName =
                            nativeName.isEmpty ? name : nativeName
                        let celebrity = Celebrity(
                            name: name,
                            nativeName: resolvedNativeName,
                            handle: generatedHandle,
                            //                            platform: platform,
                            initial: String(name.prefix(1)).uppercased()
                        )

                        do {
                            try celebrityStore.addCelebrity(celebrity)
                            dismiss()
                        } catch {
                            showingDuplicateError = true
                        }

                    }
                    .disabled(
                        name.isEmpty
                    )
                }
            }
        }
        .alert("Duplicate Celebrity", isPresented: $showingDuplicateError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("You're already following someone with this name")
        }
    }
}
