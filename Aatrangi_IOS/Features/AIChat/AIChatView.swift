import SwiftUI

struct AIChatView: View {
    @StateObject private var viewModel = ChatViewModel()
    private let botAssetBaseURL = "http://127.0.0.1:8080/bot_expressions"

    var body: some View {
        VStack(spacing: 0) {
            headerSection

            if viewModel.hasStarted {
                chatSection
            } else {
                modePickerSection
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $viewModel.summarySheetPresented) {
            summarySheet
        }
    }

    private var headerSection: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 10) {
                BotExpressionView(expression: viewModel.botExpression, baseURL: botAssetBaseURL)

                Text("\(viewModel.botExpression) MODE")
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)
                    .tracking(1.2)

                if let hint = viewModel.summarizeHint {
                    Text(hint)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.orange)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 16)
            .padding(.bottom, 8)

            chatOptionsMenu
                .padding(.trailing, 12)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
    }

    /// Hamburger menu: reset chat and generate session summary (matches web affordances).
    private var chatOptionsMenu: some View {
        Menu {
            Button {
                viewModel.resetChat()
            } label: {
                Label("Reset Chat", systemImage: "arrow.counterclockwise")
            }

            Button {
                viewModel.endAndSummarize()
            } label: {
                Label(
                    viewModel.isSummarizing ? "Summarizing…" : "End & Summarize",
                    systemImage: "sparkles"
                )
            }
            .disabled(viewModel.isSummarizing)
        } label: {
            Image(systemName: "line.3.horizontal")
                .font(.title3.weight(.medium))
                .foregroundStyle(.primary)
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(Color(.secondarySystemGroupedBackground))
                        .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
                )
                .accessibilityLabel("Chat options")
        }
    }

    private var modePickerSection: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("How can I help you today?")
                    .font(.title2)
                    .fontWeight(.bold)

                VStack(spacing: 12) {
                    ForEach(PragyaChatMode.all) { mode in
                        Button {
                            viewModel.selectedModeId = mode.id
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(mode.title)
                                    .font(.headline)
                                    .foregroundColor(viewModel.selectedModeId == mode.id ? Color.orange : Color.primary)
                                Text(mode.description)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(viewModel.selectedModeId == mode.id ? Color.orange.opacity(0.12) : Color(.systemBackground))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(viewModel.selectedModeId == mode.id ? Color.orange.opacity(0.6) : Color(.separator), lineWidth: viewModel.selectedModeId == mode.id ? 2 : 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                HStack {
                    Spacer()
                    Button(action: { viewModel.startChat() }) {
                        Text("Start Chatting")
                            .fontWeight(.bold)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    .disabled(viewModel.selectedModeId == nil)
                }
                .padding(.top, 8)
            }
            .padding(20)
        }
        .frame(maxWidth: .infinity)
        .background(Color(.systemGroupedBackground))
    }

    private var chatSection: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(viewModel.messages) { message in
                            ChatBubble(message: message)
                                .id(message.id)
                        }

                        if viewModel.isLoading {
                            HStack {
                                TypingIndicator()
                                Spacer()
                            }
                            .padding(.horizontal)
                            .id("typing")
                        }
                    }
                    .padding(.vertical)
                }
                .onChange(of: viewModel.messages) { _ in
                    scrollToBottom(proxy: proxy)
                }
                .onChange(of: viewModel.isLoading) { isLoading in
                    if isLoading {
                        withAnimation {
                            proxy.scrollTo("typing", anchor: .bottom)
                        }
                    }
                }
                .onAppear {
                    scrollToBottom(proxy: proxy)
                }
            }

            ChatInputBar(text: $viewModel.currentMessage, onSend: {
                viewModel.sendMessage()
            }, disabled: viewModel.isLoading)

            Text("Pragya may produce inaccurate information about people, places, or facts.")
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
                .padding(.bottom, 6)
        }
    }

    private var summarySheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                Text("For your reflection only — not a diagnosis or medical record.")
                    .font(.footnote)
                    .foregroundColor(.secondary)

                ScrollView {
                    if let err = viewModel.summaryError {
                        Text(err)
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    } else if let report = viewModel.summaryReport {
                        Text(report)
                            .font(.body)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding()
            .navigationTitle("Session summary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        viewModel.closeSummaryOnly()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("End session & reset") {
                        viewModel.endSessionAfterSummary()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func scrollToBottom(proxy: ScrollViewProxy) {
        if let lastMessage = viewModel.messages.last {
            withAnimation {
                proxy.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }
}

struct BotExpressionView: View {
    let expression: String
    let baseURL: String

    var body: some View {
        let url = URL(string: "\(baseURL)/\(expression).jpg")
        ZStack {
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.systemGray6))
            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    default:
                        fallback
                    }
                }
            } else {
                fallback
            }
        }
        .frame(width: 160, height: 160)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var fallback: some View {
        VStack(spacing: 2) {
            Image(systemName: "face.smiling.fill")
                .font(.title2)
                .foregroundColor(.orange)
            Text("AI")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

// Simple pulsing typing indicator
struct TypingIndicator: View {
    @State private var pulse = false

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .frame(width: 8, height: 8)
                .foregroundColor(.gray)
                .scaleEffect(pulse ? 1.2 : 0.8)
                .opacity(pulse ? 1 : 0.5)
                .animation(.easeInOut(duration: 0.6).repeatForever().delay(0), value: pulse)

            Circle()
                .frame(width: 8, height: 8)
                .foregroundColor(.gray)
                .scaleEffect(pulse ? 1.2 : 0.8)
                .opacity(pulse ? 1 : 0.5)
                .animation(.easeInOut(duration: 0.6).repeatForever().delay(0.2), value: pulse)

            Circle()
                .frame(width: 8, height: 8)
                .foregroundColor(.gray)
                .scaleEffect(pulse ? 1.2 : 0.8)
                .opacity(pulse ? 1 : 0.5)
                .animation(.easeInOut(duration: 0.6).repeatForever().delay(0.4), value: pulse)
        }
        .padding(12)
        .background(Color(.systemGray5))
        .cornerRadius(16)
        .onAppear {
            self.pulse = true
        }
    }
}
