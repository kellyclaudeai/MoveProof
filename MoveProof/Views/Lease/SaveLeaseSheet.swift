import SwiftUI
import SwiftData

struct SaveLeaseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    let extractedText: String
    let flaggedClauses: [FlaggedClause]
    let onSaveComplete: () -> Void
    
    @State private var leaseAddress: String = ""
    @State private var showingError: Bool = false
    @State private var errorMessage: String = ""
    @State private var isSaving: Bool = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Icon
                Image(systemName: "folder.badge.plus")
                    .font(.system(size: 60))
                    .foregroundStyle(.blue)
                    .padding(.top, 40)
                
                // Instructions
                VStack(spacing: 12) {
                    Text("Save Lease")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Enter a name for this lease (e.g., apartment address)")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                
                // Text field
                VStack(alignment: .leading, spacing: 8) {
                    TextField("123 Main St Apt 4B", text: $leaseAddress)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal, 32)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                        .onSubmit {
                            saveLease()
                        }
                }
                
                Spacer()
                
                // Action buttons
                VStack(spacing: 12) {
                    // Save button
                    Button {
                        saveLease()
                    } label: {
                        HStack {
                            if isSaving {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Image(systemName: "checkmark")
                                Text("Save")
                            }
                        }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(leaseAddress.isEmpty ? Color.gray : Color.accentColor)
                        .cornerRadius(12)
                    }
                    .disabled(leaseAddress.isEmpty || isSaving)
                    
                    // Cancel button
                    Button {
                        dismiss()
                    } label: {
                        Text("Cancel")
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                    }
                    .disabled(isSaving)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 32)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarHidden(true)
            .alert("Error", isPresented: $showingError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
        .presentationDetents([.medium])
    }
    
    // MARK: - Save Logic
    
    private func saveLease() {
        // Validate input
        guard !leaseAddress.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter a lease name"
            showingError = true
            return
        }
        
        isSaving = true
        
        // Create Lease object
        let lease = Lease(address: leaseAddress.trimmingCharacters(in: .whitespaces))
        
        // Create LeaseScan object
        let scan = LeaseScan(extractedText: extractedText)
        scan.flaggedClauses = flaggedClauses
        
        // Establish relationship
        lease.scans.append(scan)
        
        // Insert into SwiftData context
        modelContext.insert(lease)
        
        // Save context
        do {
            try modelContext.save()
            
            // Success - provide haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
            
            // Dismiss and notify parent
            dismiss()
            onSaveComplete()
            
        } catch {
            // Handle save failure
            isSaving = false
            errorMessage = "Failed to save lease. Please try again."
            showingError = true
        }
    }
}

// MARK: - Preview

#Preview {
    SaveLeaseSheet(
        extractedText: "Sample lease text...",
        flaggedClauses: [.sampleHigh, .sampleMedium],
        onSaveComplete: {
            print("Save completed")
        }
    )
    .modelContainer(for: [Lease.self, LeaseScan.self], inMemory: true)
}
