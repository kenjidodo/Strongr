import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var heightFeet = 5
    @State private var heightInches = 10
    @State private var weight = ""
    @State private var age = ""
    @State private var currentStep = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress dots
                HStack(spacing: 8) {
                    ForEach(0..<3) { step in
                        Circle()
                            .fill(step <= currentStep ? .blue : Color(.systemGray4))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.top, 20)

                TabView(selection: $currentStep) {
                    // Step 1: Name
                    VStack(spacing: 24) {
                        Spacer()
                        Image(systemName: "figure.strengthtraining.traditional")
                            .font(.system(size: 60))
                            .foregroundStyle(.blue)

                        Text("Welcome to Strongr")
                            .font(.largeTitle.bold())

                        Text("Let's set up your profile")
                            .font(.title3)
                            .foregroundStyle(.secondary)

                        TextField("Your Name", text: $name)
                            .textFieldStyle(.roundedBorder)
                            .font(.title3)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)

                        Spacer()

                        Button {
                            withAnimation { currentStep = 1 }
                        } label: {
                            Text("Continue")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(name.trimmingCharacters(in: .whitespaces).isEmpty ? .gray : .blue, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                    }
                    .tag(0)

                    // Step 2: Body metrics
                    VStack(spacing: 24) {
                        Spacer()
                        Image(systemName: "figure.stand")
                            .font(.system(size: 60))
                            .foregroundStyle(.blue)

                        Text("Body Metrics")
                            .font(.largeTitle.bold())

                        Text("This helps track your progress")
                            .font(.title3)
                            .foregroundStyle(.secondary)

                        VStack(spacing: 16) {
                            // Height
                            HStack {
                                Text("Height")
                                    .font(.headline)
                                Spacer()
                                Picker("Feet", selection: $heightFeet) {
                                    ForEach(4...7, id: \.self) { ft in
                                        Text("\(ft)'").tag(ft)
                                    }
                                }
                                .pickerStyle(.menu)
                                Picker("Inches", selection: $heightInches) {
                                    ForEach(0...11, id: \.self) { inch in
                                        Text("\(inch)\"").tag(inch)
                                    }
                                }
                                .pickerStyle(.menu)
                            }
                            .padding(.horizontal, 20)

                            // Weight
                            HStack {
                                Text("Weight")
                                    .font(.headline)
                                Spacer()
                                TextField("160", text: $weight)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 80)
                                    .multilineTextAlignment(.center)
                                Text("lbs")
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 20)

                            // Age
                            HStack {
                                Text("Age")
                                    .font(.headline)
                                Spacer()
                                TextField("25", text: $age)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 80)
                                    .multilineTextAlignment(.center)
                                Text("years")
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 20)
                        }

                        Spacer()

                        Button {
                            withAnimation { currentStep = 2 }
                        } label: {
                            Text("Continue")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(.blue, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                    }
                    .tag(1)

                    // Step 3: Ready
                    VStack(spacing: 24) {
                        Spacer()
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(.green)

                        Text("You're All Set!")
                            .font(.largeTitle.bold())

                        Text("Time to start training")
                            .font(.title3)
                            .foregroundStyle(.secondary)

                        VStack(alignment: .leading, spacing: 12) {
                            ProfileSummaryRow(icon: "person.fill", label: "Name", value: name)
                            ProfileSummaryRow(icon: "ruler", label: "Height", value: "\(heightFeet)'\(heightInches)\"")
                            if let w = Double(weight) {
                                ProfileSummaryRow(icon: "scalemass", label: "Weight", value: "\(Int(w)) lbs")
                            }
                            if let a = Int(age) {
                                ProfileSummaryRow(icon: "calendar", label: "Age", value: "\(a)")
                            }
                        }
                        .padding(20)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal, 20)

                        Spacer()

                        Button {
                            saveProfile()
                        } label: {
                            Text("Let's Go!")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(.blue, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                    }
                    .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentStep)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if currentStep > 0 {
                    ToolbarItem(placement: .cancellationAction) {
                        Button {
                            withAnimation { currentStep -= 1 }
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                    }
                }
            }
        }
    }

    private func saveProfile() {
        let heightTotal = Double(heightFeet * 12 + heightInches)
        let weightVal = Double(weight) ?? 160
        let ageVal = Int(age) ?? 25

        let profile = UserProfile(
            name: name.trimmingCharacters(in: .whitespaces),
            heightInches: heightTotal,
            weightLbs: weightVal,
            age: ageVal
        )
        modelContext.insert(profile)
        try? modelContext.save()
        dismiss()
    }
}

struct ProfileSummaryRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 24)
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .bold()
        }
    }
}
