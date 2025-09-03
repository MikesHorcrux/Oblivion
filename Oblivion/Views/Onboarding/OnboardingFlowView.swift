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
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Text("Welcome to Oblivion")
            
            Text("Your AI-powered business intelligence platform")
            
            Spacer()
            
            Button("Get Started", action: onContinue)
            
            Spacer()
        }
        .padding()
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
