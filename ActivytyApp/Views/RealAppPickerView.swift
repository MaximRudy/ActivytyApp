import SwiftUI
import FamilyControls

struct RealAppPickerView: View {
    @ObservedObject var viewModel: ActivityTrackingViewModel
    @State private var selection = FamilyActivitySelection()
    @State private var isPickerPresented = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Choose Real Apps to Monitor")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Select actual apps installed on your device for real monitoring and blocking")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Select Apps") {
                isPickerPresented = true
            }
            .buttonStyle(.borderedProminent)
            .familyActivityPicker(isPresented: $isPickerPresented, selection: $selection)
            
            if hasSelectedItems {
                VStack(spacing: 16) {
                    if !selection.applicationTokens.isEmpty {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("\(selection.applicationTokens.count) apps selected")
                                .font(.headline)
                        }
                    }
                    
                    if !selection.categoryTokens.isEmpty {
                        HStack {
                            Image(systemName: "folder.fill")
                                .foregroundColor(.blue)
                            Text("\(selection.categoryTokens.count) categories selected")
                                .font(.headline)
                        }
                    }
                    
                    Button("Start Monitoring") {
                        viewModel.startRealMonitoring(with: selection)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    .disabled(viewModel.isTracking)
                }
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
            }
            
            if viewModel.isRealMonitoringActive && viewModel.isTracking {
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "shield.checkered")
                            .foregroundColor(.green)
                        Text("Monitoring Active")
                            .font(.headline)
                            .foregroundColor(.green)
                    }
                    
                    Button("Stop Monitoring") {
                        viewModel.stopTracking()
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                }
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(12)
            }
        }
        .padding()
    }
    
    private var hasSelectedItems: Bool {
        !selection.applicationTokens.isEmpty || !selection.categoryTokens.isEmpty
    }
}

#Preview {
    RealAppPickerView(viewModel: ActivityTrackingViewModel())
}
