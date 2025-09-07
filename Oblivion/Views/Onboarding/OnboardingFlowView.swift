//
//  OnboardingFlowView.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI

struct OnboardingFlowView: View {
    @State private var userManager = UserManager.shared
    @State private var currentStep = 0
    
    var body: some View {
        TabView(selection: $currentStep) {
            WelcomeView(onContinue: { currentStep = 1 })
                .tag(0)
            
            CompanyInfoView(onComplete: completeOnboarding)
                .tag(1)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .animation(.easeInOut, value: currentStep)
    }
    
    private func completeOnboarding() {
        // UserManager will handle the state change
        // App will automatically transition to main content
    }
}

struct WelcomeView: View {
    let onContinue: () -> Void
    @State private var animateElements = false
    
    var body: some View {
        ZStack {
            // Background gradient
            Color.primaryGradient
                .ignoresSafeArea()
            
            // Animated background shapes
            GeometryReader { geometry in
                WaveShape()
                    .fill(.white.opacity(0.1))
                    .offset(y: animateElements ? -20 : 20)
                    .animation(.easeInOut(duration: 3).repeatForever(autoreverses: true), value: animateElements)
            }
            
            VStack(spacing: 32) {
                Spacer()
                
                // App Icon/Logo
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.2))
                            .frame(width: 120, height: 120)
                        
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 60, weight: .light))
                            .foregroundColor(.white)
                    }
                    .scaleEffect(animateElements ? 1.0 : 0.8)
                    .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.2), value: animateElements)
                    
                    VStack(spacing: 8) {
                        Text("Welcome to Oblivion")
                            .font(.oblivionLargeTitle)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Text("Your AI-powered business intelligence platform")
                            .font(.oblivionTitle2)
                            .foregroundColor(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                    }
                    .opacity(animateElements ? 1.0 : 0.0)
                    .offset(y: animateElements ? 0 : 20)
                    .animation(.easeOut(duration: 0.8).delay(0.4), value: animateElements)
                }
                
                Spacer()
                
                // Feature highlights
                VStack(spacing: 16) {
                    FeatureRow(icon: "magnifyingglass", text: "Discover competitors with AI")
                    FeatureRow(icon: "doc.text.fill", text: "Generate detailed SWOT reports")
                    FeatureRow(icon: "message.fill", text: "Chat with Obi for strategic insights")
                }
                .opacity(animateElements ? 1.0 : 0.0)
                .offset(y: animateElements ? 0 : 30)
                .animation(.easeOut(duration: 0.8).delay(0.6), value: animateElements)
                
                // Get Started Button
                Button(action: onContinue) {
                    HStack {
                        Text("Get Started")
                        Image(systemName: "arrow.right")
                    }
                    .font(.oblivionHeadline)
                    .foregroundColor(.oblivionPrimary)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: CornerRadius.lg)
                            .fill(.white)
                    )
                }
                .scaleEffect(animateElements ? 1.0 : 0.8)
                .opacity(animateElements ? 1.0 : 0.0)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.8), value: animateElements)
                .oblivionFloatingShadow()
                
                Spacer()
            }
            .padding(Spacing.xl)
        }
        .onAppear {
            animateElements = true
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.white)
                .frame(width: 24)
            
            Text(text)
                .font(.oblivionBody)
                .foregroundColor(.white.opacity(0.9))
            
            Spacer()
        }
    }
}

struct CompanyInfoView: View {
    let onComplete: () -> Void
    
    @State private var userManager = UserManager.shared
    @State private var companyName = ""
    @State private var website = ""
    @State private var industry = ""
    @State private var region = ""
    @State private var companySize: UserCompany.CompanySize = .startup
    @State private var description = ""
    
    var isFormValid: Bool {
        !companyName.isEmpty && !industry.isEmpty && !region.isEmpty
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Company Information") {
                    TextField("Company Name", text: $companyName)
                    TextField("Website (optional)", text: $website)
                    TextField("Industry", text: $industry)
                    TextField("Region", text: $region)
                }
                
                Section("Company Size") {
                    Picker("Size", selection: $companySize) {
                        ForEach(UserCompany.CompanySize.allCases, id: \.self) { size in
                            Text(size.displayName).tag(size)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section("Description") {
                    TextField("Brief description (optional)", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section {
                    Button("Complete Setup") {
                        saveAndComplete()
                    }
                    .disabled(!isFormValid)
                }
            }
            .navigationTitle("Company Setup")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func saveAndComplete() {
        let company = UserCompany(
            name: companyName,
            website: website.isEmpty ? nil : website,
            industry: industry,
            region: region,
            size: companySize,
            description: description.isEmpty ? nil : description
        )
        
        userManager.saveCompany(company)
        onComplete()
    }
}

#Preview {
    OnboardingFlowView()
}
