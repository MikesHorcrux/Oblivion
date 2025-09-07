//
//  ChatView.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI

struct ChatView: View {
    @State private var messages: [ChatMessage] = []
    @State private var inputText = ""
    @State private var apiService = OblivionAPIService()
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        VStack {
            // Error message
            if let errorMessage = errorMessage {
                ErrorBannerView(message: errorMessage) {
                    self.errorMessage = nil
                }
            }
            
            // Chat History
            ChatHistoryView(messages: messages, isLoading: isLoading)
            
            // Input Area
            ChatInputView(
                inputText: $inputText,
                isLoading: isLoading,
                onSend: sendMessage
            )
        }
        .navigationTitle("Obi")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Clear") {
                    messages.removeAll()
                }
                .disabled(messages.isEmpty)
            }
        }
    }
    
    private func sendMessage() {
        guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let userMessage = ChatMessage(role: .user, content: inputText)
        messages.append(userMessage)
        
        let messageText = inputText
        inputText = ""
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let chatInput = ChatIn(messages: [userMessage])
                let result = try await apiService.chat(chatInput)
                
                await MainActor.run {
                    let assistantMessage = ChatMessage(role: .assistant, content: result.body.reply)
                    messages.append(assistantMessage)
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to get response from Obi: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
}

struct ChatHistoryView: View {
    let messages: [ChatMessage]
    let isLoading: Bool
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    if messages.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "message.circle.fill")
                                .font(.system(size: 64))
                                .foregroundColor(.blue)
                            
                            VStack(spacing: 8) {
                                Text("Start a conversation with Obi")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                
                                Text("Ask about your business strategy, competitors, or market insights")
                                    .font(.body)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                    } else {
                        ForEach(Array(messages.enumerated()), id: \.offset) { index, message in
                            ChatBubbleView(message: message)
                                .id(index)
                        }
                        
                        if isLoading {
                            HStack {
                                Image(systemName: "brain.head.profile")
                                    .foregroundColor(.blue)
                                
                                Text("Obi is thinking...")
                                    .foregroundColor(.secondary)
                                
                                ProgressView()
                                    .scaleEffect(0.8)
                                
                                Spacer()
                            }
                            .padding()
                            .id("loading")
                        }
                    }
                }
                .padding()
            }
            .onChange(of: messages.count) {
                withAnimation {
                    proxy.scrollTo(messages.count - 1, anchor: .bottom)
                }
            }
            .onChange(of: isLoading) {
                if isLoading {
                    withAnimation {
                        proxy.scrollTo("loading", anchor: .bottom)
                    }
                }
            }
        }
    }
}

struct ChatBubbleView: View {
    let message: ChatMessage
    @State private var animateIn = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if message.role == .user {
                Spacer(minLength: 60)
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(message.content)
                        .font(.oblivionBody)
                        .foregroundColor(.white)
                        .padding(.horizontal, Spacing.lg)
                        .padding(.vertical, Spacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: CornerRadius.lg)
                                .fill(Color.primaryGradient)
                        )
                        .clipShape(
                            .rect(
                                topLeadingRadius: CornerRadius.lg,
                                bottomLeadingRadius: CornerRadius.lg,
                                bottomTrailingRadius: CornerRadius.sm,
                                topTrailingRadius: CornerRadius.lg
                            )
                        )
                    
                    Text("You")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding(.trailing, 4)
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(Color.oblivionSecondary.opacity(0.2))
                                .frame(width: 32, height: 32)
                            
                            Image(systemName: "brain.head.profile")
                                .font(.caption)
                                .foregroundColor(.oblivionSecondary)
                        }
                        
                        Text("Obi")
                            .font(.oblivionCaption)
                            .fontWeight(.semibold)
                            .foregroundColor(.oblivionSecondary)
                    }
                    
                    Text(message.content)
                        .font(.oblivionBody)
                        .foregroundColor(.primary)
                        .padding(.horizontal, Spacing.lg)
                        .padding(.vertical, Spacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: CornerRadius.lg)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: CornerRadius.lg)
                                        .stroke(Color.oblivionPrimary.opacity(0.2), lineWidth: 1)
                                )
                        )
                        .clipShape(
                            .rect(
                                topLeadingRadius: CornerRadius.sm,
                                bottomLeadingRadius: CornerRadius.lg,
                                bottomTrailingRadius: CornerRadius.lg,
                                topTrailingRadius: CornerRadius.lg
                            )
                        )
                }
                
                Spacer(minLength: 60)
            }
        }
        .opacity(animateIn ? 1.0 : 0.0)
        .offset(y: animateIn ? 0 : 20)
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: animateIn)
        .onAppear {
            animateIn = true
        }
    }
}

struct ChatInputView: View {
    @Binding var inputText: String
    let isLoading: Bool
    let onSend: () -> Void
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Subtle divider
            Rectangle()
                .fill(.ultraThinMaterial)
                .frame(height: 1)
            
            HStack(alignment: .bottom, spacing: Spacing.md) {
                // Enhanced text input
                HStack {
                    TextField("Ask Obi anything...", text: $inputText, axis: .vertical)
                        .font(.oblivionBody)
                        .lineLimit(1...4)
                        .disabled(isLoading)
                        .focused($isTextFieldFocused)
                        .onSubmit {
                            if canSend {
                                onSend()
                            }
                        }
                    
                    if isLoading {
                        HStack(spacing: 4) {
                            ForEach(0..<3) { index in
                                Circle()
                                    .fill(Color.oblivionPrimary)
                                    .frame(width: 6, height: 6)
                                    .opacity(0.3)
                                    .animation(
                                        .easeInOut(duration: 0.6)
                                            .repeatForever()
                                            .delay(Double(index) * 0.2),
                                        value: isLoading
                                    )
                            }
                        }
                        .padding(.trailing, 4)
                    }
                }
                .padding(.horizontal, Spacing.lg)
                .padding(.vertical, Spacing.md)
                .background(
                    RoundedRectangle(cornerRadius: CornerRadius.xl)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: CornerRadius.xl)
                                .stroke(isTextFieldFocused ? Color.oblivionPrimary.opacity(0.5) : Color.gray.opacity(0.3), lineWidth: 1)
                        )
                )
                .animation(.easeInOut(duration: 0.2), value: isTextFieldFocused)
                
                // Enhanced send button
                Button(action: onSend) {
                    ZStack {
                        Circle()
                            .fill(canSend ? AnyShapeStyle(Color.primaryGradient) : AnyShapeStyle(Color.gray.opacity(0.3)))
                            .frame(width: 44, height: 44)
                        
                        Image(systemName: "arrow.up")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .scaleEffect(canSend ? 1.0 : 0.8)
                    }
                }
                .disabled(!canSend)
                .scaleEffect(canSend ? 1.0 : 0.9)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: canSend)
                .oblivionCardShadow()
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
        }
        .background(.ultraThinMaterial)
    }
    
    private var canSend: Bool {
        !isLoading && !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

struct ErrorBannerView: View {
    let message: String
    let onDismiss: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.red)
            
            Text(message)
                .font(.caption)
                .foregroundColor(.red)
            
            Spacer()
            
            Button("Dismiss", action: onDismiss)
                .font(.caption)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color.red.opacity(0.1))
    }
}

#Preview {
    ChatView()
}
