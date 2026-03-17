//
//  AuthView.swift
//  MedSync Pro - Features/Auth
//
//  Created by MedSync Team on 15/03/26.
//

import SwiftUI

// MARK: - Auth View

struct AuthView: View {
    @StateObject private var viewModel = AuthViewModel()
    @EnvironmentObject var coordinator: AppCoordinator
    @State private var selectedTab: AuthTab = .login
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Logo
                Image(systemName: "heart.text.square.fill")
                    .font(.system(size: 80))
                    .foregroundColor(DSColors.primary)
                    .padding(.top, 60)
                
                Text("MedSync Pro")
                    .font(DSFonts.headlineLarge)
                    .foregroundColor(DSColors.text)
                
                // Tab selector
                Picker("Auth Type", selection: $selectedTab) {
                    Text("Login").tag(AuthTab.login)
                    Text("Register").tag(AuthTab.register)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top, 32)
                
                // Forms
                TabView(selection: $selectedTab) {
                    LoginFormView(viewModel: viewModel)
                        .tag(AuthTab.login)
                    
                    RegisterFormView(viewModel: viewModel)
                        .tag(AuthTab.register)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                Spacer()
            }
            .background(DSColors.background)
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage)
            }
            .overlay {
                if viewModel.isLoading {
                    LoadingView()
                }
            }
            .onChange(of: viewModel.isAuthenticated) { _, newValue in
                if newValue, let user = viewModel.currentUser, let token = viewModel.authToken {
                    coordinator.login(user: user, token: token)
                }
            }
        }
    }
}

// MARK: - Login Form View

struct LoginFormView: View {
    @ObservedObject var viewModel: AuthViewModel
    @EnvironmentObject var coordinator: AppCoordinator
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    
    var body: some View {
        VStack(spacing: 20) {
            // Email field
            VStack(alignment: .leading, spacing: 8) {
                Text("Email")
                    .font(DSFonts.labelLarge)
                    .foregroundColor(DSColors.textSecondary)
                
                TextField("Enter your email", text: $email)
                    .textFieldStyle(DSTextFieldStyle())
                    .textContentType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
            }
            .padding(.horizontal)
            
            // Password field
            VStack(alignment: .leading, spacing: 8) {
                Text("Password")
                    .font(DSFonts.labelLarge)
                    .foregroundColor(DSColors.textSecondary)
                
                HStack {
                    if showPassword {
                        TextField("Enter your password", text: $password)
                    } else {
                        SecureField("Enter your password", text: $password)
                    }
                    
                    Button {
                        showPassword.toggle()
                    } label: {
                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                            .foregroundColor(DSColors.textSecondary)
                    }
                }
                .textFieldStyle(DSTextFieldStyle())
                .textContentType(.password)
            }
            .padding(.horizontal)
            
            // Biometric login
            if BiometricAuthManager.shared.isAvailable {
                Button {
                    Task {
                        await viewModel.authenticateWithBiometric()
                    }
                } label: {
                    HStack {
                        Image(systemName: BiometricAuthManager.shared.biometricType.icon)
                        Text("Login with \(BiometricAuthManager.shared.biometricType.displayName)")
                    }
                    .font(DSFonts.bodyMedium)
                    .foregroundColor(DSColors.primary)
                }
                .padding(.top, 8)
            }
            
            // Login button
            Button {
                Task {
                    await viewModel.login(email: email, password: password)
                }
            } label: {
                Text("Login")
                    .font(DSFonts.titleMedium)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(DSColors.primary)
                    .cornerRadius(12)
            }
            .disabled(email.isEmpty || password.isEmpty)
            .opacity(email.isEmpty || password.isEmpty ? 0.6 : 1.0)
            .padding(.horizontal)
            .padding(.top, 16)
            
            // Demo credentials
            Text("Demo: john.doe@example.com / password123")
                .font(DSFonts.caption)
                .foregroundColor(DSColors.textTertiary)
                .padding(.top, 8)
        }
        .padding(.vertical)
    }
}

// MARK: - Register Form View

struct RegisterFormView: View {
    @ObservedObject var viewModel: AuthViewModel
    @State private var fullName = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var showPassword = false
    @State private var dateOfBirth = Date()
    @State private var selectedGender: Gender = .preferNotToSay
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Full Name
                VStack(alignment: .leading, spacing: 8) {
                    Text("Full Name")
                        .font(DSFonts.labelLarge)
                        .foregroundColor(DSColors.textSecondary)
                    
                    TextField("Enter your full name", text: $fullName)
                        .textFieldStyle(DSTextFieldStyle())
                        .textContentType(.name)
                }
                .padding(.horizontal)
                
                // Email
                VStack(alignment: .leading, spacing: 8) {
                    Text("Email")
                        .font(DSFonts.labelLarge)
                        .foregroundColor(DSColors.textSecondary)
                    
                    TextField("Enter your email", text: $email)
                        .textFieldStyle(DSTextFieldStyle())
                        .textContentType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                }
                .padding(.horizontal)
                
                // Phone
                VStack(alignment: .leading, spacing: 8) {
                    Text("Phone")
                        .font(DSFonts.labelLarge)
                        .foregroundColor(DSColors.textSecondary)
                    
                    TextField("Enter your phone", text: $phone)
                        .textFieldStyle(DSTextFieldStyle())
                        .textContentType(.telephoneNumber)
                        .keyboardType(.phonePad)
                }
                .padding(.horizontal)
                
                // Gender
                VStack(alignment: .leading, spacing: 8) {
                    Text("Gender")
                        .font(DSFonts.labelLarge)
                        .foregroundColor(DSColors.textSecondary)
                    
                    Picker("Gender", selection: $selectedGender) {
                        ForEach(Gender.allCases, id: \.self) { gender in
                            Text(gender.rawValue).tag(gender)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(DSColors.primary)
                }
                .padding(.horizontal)
                
                // Password
                VStack(alignment: .leading, spacing: 8) {
                    Text("Password")
                        .font(DSFonts.labelLarge)
                        .foregroundColor(DSColors.textSecondary)
                    
                    SecureField("Enter your password", text: $password)
                        .textFieldStyle(DSTextFieldStyle())
                        .textContentType(.newPassword)
                }
                .padding(.horizontal)
                
                // Confirm Password
                VStack(alignment: .leading, spacing: 8) {
                    Text("Confirm Password")
                        .font(DSFonts.labelLarge)
                        .foregroundColor(DSColors.textSecondary)
                    
                    SecureField("Confirm your password", text: $confirmPassword)
                        .textFieldStyle(DSTextFieldStyle())
                        .textContentType(.newPassword)
                }
                .padding(.horizontal)
                
                // Register button
                Button {
                    Task {
                        let patient = Patient(
                            fullName: fullName,
                            email: email,
                            phone: phone,
                            dateOfBirth: dateOfBirth,
                            gender: selectedGender
                        )
                        await viewModel.register(patient: patient, password: password)
                    }
                } label: {
                    Text("Create Account")
                        .font(DSFonts.titleMedium)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(DSColors.primary)
                        .cornerRadius(12)
                }
                .disabled(!isFormValid)
                .opacity(isFormValid ? 1.0 : 0.6)
                .padding(.horizontal)
                .padding(.top, 16)
            }
            .padding(.vertical)
        }
    }
    
    private var isFormValid: Bool {
        !fullName.isEmpty &&
        !email.isEmpty &&
        !phone.isEmpty &&
        !password.isEmpty &&
        password == confirmPassword &&
        password.count >= 6
    }
}

// MARK: - Auth Tab

enum AuthTab {
    case login
    case register
}

// MARK: - Custom Text Field Style

struct DSTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(DSColors.surfaceElevated)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(DSColors.border, lineWidth: 1)
            )
    }
}

// MARK: - Loading View

struct LoadingView: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
            
            ProgressView()
                .scaleEffect(1.5)
                .tint(.white)
                .padding(32)
                .background(DSColors.surface)
                .cornerRadius(16)
        }
    }
}

// MARK: - Preview

#Preview {
    AuthView()
        .environmentObject(AppCoordinator())
}
