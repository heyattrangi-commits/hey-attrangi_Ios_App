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
        VStack(spacing: 16) {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 12) {
                    BotExpressionView(expression: viewModel.botExpression, baseURL: botAssetBaseURL)
                    
                    VStack(spacing: 4) {
                        Text("\(viewModel.botExpression.uppercased()) MODE")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.attrangiOrange)
                            .tracking(2.0)
                        
                        if let hint = viewModel.summarizeHint {
                            Text(hint)
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.6))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 24)
                
                chatOptionsMenu
                    .padding(.trailing, 16)
                    .padding(.top, 8)
            }
        }
        .background(Color.attrangiBackground)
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
                    .foregroundColor(.white)

                VStack(spacing: 12) {
                    ForEach(PragyaChatMode.all) { mode in
                        Button {
                            viewModel.selectedModeId = mode.id
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(mode.title)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Text(mode.description)
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.7))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .background(
                                ZStack {
                                    if viewModel.selectedModeId == mode.id {
                                        LinearGradient(
                                            colors: [.attrangiCoral, .attrangiRed],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    } else {
                                        Color.attrangiCard
                                    }
                                }
                            )
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(viewModel.selectedModeId == mode.id ? Color.white.opacity(0.5) : Color.white.opacity(0.1), lineWidth: 1)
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
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 14)
                            .background(viewModel.selectedModeId != nil ? Color.attrangiOrange : Color.gray)
                            .cornerRadius(12)
                    }
                    .disabled(viewModel.selectedModeId == nil)
                }
                .padding(.top, 8)
            }
            .padding(20)
        }
        .frame(maxWidth: .infinity)
        .background(Color.attrangiBackground)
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
        ZStack {
            Circle()
                .fill(Color.attrangiCard)
                .frame(width: 120, height: 120)
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(colors: [.attrangiYellow.opacity(0.6), .clear], startPoint: .top, endPoint: .bottom),
                            lineWidth: 2
                        )
                )
                .shadow(color: .attrangiYellow.opacity(0.2), radius: 15)

            Image("AICompanionBot")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 120, height: 120)
                .clipShape(Circle())
        }
        .frame(width: 120, height: 120)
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
