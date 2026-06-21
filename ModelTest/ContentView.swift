//
//  ContentView.swift
//  ModelTest
//
//  Created by Madusha Lakruwan on 2026-06-17.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = SupportViewModel()
    @State private var text = ""
    @State private var showResult = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                Text("How can we help?")
                    .font(.title2.bold())

                TextField("Describe your issue...", text: $text, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3...6)
                    .padding(.horizontal)

                Button(action: submit) {
                    Label("Get Help", systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)
                .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                Spacer()
            }
            .navigationTitle("Support")
            .navigationDestination(isPresented: $showResult) {
                ResultView(viewModel: viewModel, onBack: {
                    showResult = false
                })
            }
        }
    }

    private func submit() {
        let prompt = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty else { return }
        text = ""
        showResult = true
        Task { await viewModel.send(prompt) }
    }
}

struct ResultView: View {
    @ObservedObject var viewModel: SupportViewModel
    let onBack: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if viewModel.isStreaming && viewModel.response == nil {
                    HStack {
                        Spacer()
                        ProgressView("Thinking...")
                        Spacer()
                    }
                    .padding(.top, 40)
                } else if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                } else if let response = viewModel.response {
                    if let title = response.title {
                        Text(title).font(.headline)
                    }
                    if let answer = response.answer {
                        Text(answer)
                    }

                    if !viewModel.isStreaming {
                        ResponseDetailsView(
                            toolsUsed: viewModel.toolsUsed,
                            tokenCount: viewModel.tokenCount,
                            contextSize: viewModel.contextSize
                        )
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Result")
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(action: {
                    viewModel.reset()
                    onBack()
                }) {
                    Label("New Question", systemImage: "chevron.left")
                }
            }
        }
    }
}

struct ResponseDetailsView: View {
    let toolsUsed: [String]
    let tokenCount: Int
    let contextSize: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()
                .padding(.vertical, 4)

            Label("Details", systemImage: "info.circle")
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            if !toolsUsed.isEmpty {
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "wrench.and.screwdriver")
                        .foregroundStyle(.secondary)
                        .frame(width: 16)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Tools used")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        ForEach(toolsUsed, id: \.self) { name in
                            Text(name)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(.tint.opacity(0.12), in: Capsule())
                                .foregroundStyle(.tint)
                        }
                    }
                }
            }

            HStack(spacing: 6) {
                Image(systemName: "text.bubble")
                    .foregroundStyle(.secondary)
                    .frame(width: 16)
                Text("Context: \(tokenCount) / \(contextSize) tokens")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, 8)
    }
}

#Preview {
    ContentView()
}
