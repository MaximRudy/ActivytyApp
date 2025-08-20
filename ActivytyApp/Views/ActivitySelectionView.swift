import SwiftUI

struct ActivitySelectionView: View {
    @StateObject private var viewModel = ActivityTrackingViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        if viewModel.isAuthorizationRequired {
                            authorizationView
                        } else if viewModel.isTracking {
                            trackingView
                        } else {
                            selectionView
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Screen Time Control")
            .navigationBarTitleDisplayMode(.large)
            .alert("Error", isPresented: .constant(viewModel.error != nil)) {
                Button("OK") {
                    viewModel.clearError()
                }
            } message: {
                if let error = viewModel.error {
                    Text(error)
                }
            }
        }
    }
    
    private var authorizationView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "shield.checkered")
                .font(.system(size: 80))
                .foregroundStyle(.blue)
                .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
            
            VStack(spacing: 12) {
                Text("Authorization Required")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("To monitor and control app usage, we need Screen Time and Family Controls permissions.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
            }
            
            Button(action: {
                Task {
                    await viewModel.requestAuthorization()
                }
            }) {
                HStack {
                    Image(systemName: "checkmark.shield")
                    Text("Grant Permissions")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [.blue, .purple]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
            }
            .padding(.horizontal)
            
            Spacer()
        }
    }
    
    private var selectionView: some View {
        VStack(alignment: .leading, spacing: 24) {
            
            RealAppPickerView(viewModel: viewModel)
            
            if !viewModel.useRealTimeMonitoring {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 30))
                        .foregroundColor(.orange)
                    
                    Text("Family Controls Required")
                        .font(.headline)
                        .fontWeight(.bold)
                    
                    Text("For real blocking, Family Controls permission is needed")
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                    
                    Button("Request Permission Again") {
                        Task {
                            await viewModel.requestAuthorization()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
                .background(Color.orange.opacity(0.1))
                .cornerRadius(16)
            }
            
            Spacer(minLength: 20)
        }
    }
    
    private var trackingView: some View {
        VStack(spacing: 24) {
            if let session = viewModel.currentSession {
                VStack(spacing: 12) {
                    Image(systemName: session.activity.iconName)
                        .font(.system(size: 50))
                        .foregroundColor(.blue)
                    
                    Text("Monitoring: \(session.activity.name)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(16)
                
                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "shield.checkered")
                            .foregroundColor(.green)
                        Text("Real-time monitoring active")
                            .font(.headline)
                            .fontWeight(.medium)
                            .foregroundColor(.green)
                    }
                    
                    Text("System is monitoring actual app usage")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
                
                VStack(spacing: 12) {
                    Text("How it works:")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top) {
                            Text("•")
                            Text("System monitors your actual app usage")
                        }
                        HStack(alignment: .top) {
                            Text("•")
                            Text("After 5 minutes of continuous use, the app will be blocked")
                        }
                        HStack(alignment: .top) {
                            Text("•")
                            Text("Block lasts for 1 minute, then resets")
                        }
                        HStack(alignment: .top) {
                            Text("•")
                            Text("You'll get notifications at 1, 2, 3, 4, and 5 minute marks")
                        }
                    }
                    .font(.body)
                    .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
                
                VStack(spacing: 12) {
                    Button(action: {
                        viewModel.stopTracking()
                    }) {
                        HStack {
                            Image(systemName: "stop.fill")
                            Text("Stop Monitoring")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .cornerRadius(12)
                    }
                    
                    Button(action: {
                        viewModel.stopRealMonitoring()
                    }) {
                        HStack {
                            Image(systemName: "trash")
                            Text("Clear App Selection")
                        }
                        .font(.headline)
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.red, lineWidth: 2)
                        )
                    }
                }
            }
            
            Spacer()
        }
    }
}

#Preview {
    ActivitySelectionView()
}
