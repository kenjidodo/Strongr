import SwiftUI
import SwiftData

struct WorkoutTab: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WorkoutTemplate.name)
    private var templates: [WorkoutTemplate]

    @Binding var activeWorkout: Workout?

    @State private var selectedTemplate: WorkoutTemplate?
    @State private var editingTemplate: WorkoutTemplate?
    @State private var showingNewTemplate = false

    private var strengthTemplates: [WorkoutTemplate] {
        templates.filter { $0.category == "Strength Training" }
    }

    private var cardioTemplates: [WorkoutTemplate] {
        templates.filter { $0.category == "Cardio" }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Quick Start") {
                    Button {
                        startEmptyWorkout()
                    } label: {
                        Label("Start an Empty Workout", systemImage: "plus.circle.fill")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(.blue, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }

                Section {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12)
                    ], spacing: 12) {
                        ForEach(strengthTemplates) { template in
                            TemplateCard(template: template)
                                .onTapGesture {
                                    selectedTemplate = template
                                }
                                .contextMenu {
                                    Button {
                                        editingTemplate = template
                                    } label: {
                                        Label("Edit Template", systemImage: "pencil")
                                    }
                                    Button(role: .destructive) {
                                        deleteTemplate(template)
                                    } label: {
                                        Label("Delete Template", systemImage: "trash")
                                    }
                                }
                        }
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowBackground(Color.clear)
                } header: {
                    HStack {
                        Text("Templates")
                        Spacer()
                        Button {
                            showingNewTemplate = true
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }

                if !cardioTemplates.isEmpty {
                    Section("Cardio") {
                        ForEach(cardioTemplates) { template in
                            Button {
                                selectedTemplate = template
                            } label: {
                                Text(template.name)
                            }
                            .contextMenu {
                                Button {
                                    editingTemplate = template
                                } label: {
                                    Label("Edit Template", systemImage: "pencil")
                                }
                                Button(role: .destructive) {
                                    deleteTemplate(template)
                                } label: {
                                    Label("Delete Template", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Workout")
            .sheet(item: $editingTemplate) { template in
                TemplateEditorView(template: template)
            }
            .sheet(isPresented: $showingNewTemplate) {
                NewTemplateView()
            }
        }
        .overlay {
            if let template = selectedTemplate {
                TemplateOverlay(
                    template: template,
                    activeWorkout: $activeWorkout,
                    onDismiss: { selectedTemplate = nil }
                )
            }
        }
    }

    private func startEmptyWorkout() {
        let workout = Workout(name: "Workout")
        modelContext.insert(workout)
        try? modelContext.save()
        activeWorkout = workout
    }

    private func deleteTemplate(_ template: WorkoutTemplate) {
        modelContext.delete(template)
        try? modelContext.save()
    }
}

struct TemplateCard: View {
    let template: WorkoutTemplate

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(template.name)
                .font(.title3.bold())

            VStack(alignment: .leading, spacing: 4) {
                ForEach(template.sortedExercises.prefix(3)) { exercise in
                    Text(exercise.exerciseName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                if template.templateExercises.count > 3 {
                    Text("+\(template.templateExercises.count - 3) more")
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                }
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 130, alignment: .leading)
        .padding(14)
        .background(.background, in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
    }
}

// MARK: - Template Editor

struct TemplateEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var template: WorkoutTemplate

    @State private var showingExercisePicker = false

    var body: some View {
        NavigationStack {
            List {
                Section("Details") {
                    HStack {
                        Text("Name")
                        Spacer()
                        TextField("Template Name", text: $template.name)
                            .multilineTextAlignment(.trailing)
                    }
                    Picker("Category", selection: $template.category) {
                        Text("Strength Training").tag("Strength Training")
                        Text("Cardio").tag("Cardio")
                    }
                }

                Section {
                    ForEach(template.sortedExercises) { exercise in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(exercise.displayName)
                                .font(.body)

                            HStack(spacing: 16) {
                                HStack {
                                    Text("Sets")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    TextField("0", value: Bindable(exercise).defaultSets, format: .number)
                                        .keyboardType(.numberPad)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 50)
                                        .multilineTextAlignment(.center)
                                }
                                HStack {
                                    Text("Reps")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    TextField("0", value: Bindable(exercise).defaultReps, format: .number)
                                        .keyboardType(.numberPad)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 50)
                                        .multilineTextAlignment(.center)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete { offsets in
                        deleteExercises(at: offsets)
                    }
                    .onMove { source, destination in
                        moveExercises(from: source, to: destination)
                    }

                    Button {
                        showingExercisePicker = true
                    } label: {
                        Label("Add Exercise", systemImage: "plus.circle")
                    }
                } header: {
                    HStack {
                        Text("Exercises")
                        Spacer()
                        EditButton()
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Edit Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        try? modelContext.save()
                        dismiss()
                    }
                    .bold()
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        modelContext.rollback()
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingExercisePicker) {
                ExercisePickerView { definition in
                    addExercise(from: definition)
                }
            }
        }
    }

    private func addExercise(from definition: ExerciseDefinition) {
        let sortOrder = template.templateExercises.count
        let exercise = TemplateExercise(
            exerciseName: definition.name,
            equipment: definition.equipment,
            defaultSets: 3,
            defaultReps: 10,
            sortOrder: sortOrder
        )
        exercise.template = template
    }

    private func deleteExercises(at offsets: IndexSet) {
        let sorted = template.sortedExercises
        for index in offsets {
            modelContext.delete(sorted[index])
        }
        renumberExercises()
    }

    private func moveExercises(from source: IndexSet, to destination: Int) {
        var sorted = template.sortedExercises
        sorted.move(fromOffsets: source, toOffset: destination)
        for (i, exercise) in sorted.enumerated() {
            exercise.sortOrder = i
        }
    }

    private func renumberExercises() {
        DispatchQueue.main.async {
            for (i, exercise) in template.sortedExercises.enumerated() {
                exercise.sortOrder = i
            }
        }
    }
}

// MARK: - New Template

struct NewTemplateView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var category = "Strength Training"
    @State private var exercises: [NewTemplateExercise] = []
    @State private var showingExercisePicker = false

    var body: some View {
        NavigationStack {
            List {
                Section("Details") {
                    HStack {
                        Text("Name")
                        Spacer()
                        TextField("Template Name", text: $name)
                            .multilineTextAlignment(.trailing)
                    }
                    Picker("Category", selection: $category) {
                        Text("Strength Training").tag("Strength Training")
                        Text("Cardio").tag("Cardio")
                    }
                }

                Section {
                    ForEach(Array(exercises.enumerated()), id: \.element.id) { index, exercise in
                        VStack(alignment: .leading, spacing: 8) {
                            Text("\(exercise.name) (\(exercise.equipment))")
                                .font(.body)

                            HStack(spacing: 16) {
                                HStack {
                                    Text("Sets")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    TextField("0", value: $exercises[index].sets, format: .number)
                                        .keyboardType(.numberPad)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 50)
                                        .multilineTextAlignment(.center)
                                }
                                HStack {
                                    Text("Reps")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    TextField("0", value: $exercises[index].reps, format: .number)
                                        .keyboardType(.numberPad)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 50)
                                        .multilineTextAlignment(.center)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete { offsets in
                        exercises.remove(atOffsets: offsets)
                    }
                    .onMove { source, destination in
                        exercises.move(fromOffsets: source, toOffset: destination)
                    }

                    Button {
                        showingExercisePicker = true
                    } label: {
                        Label("Add Exercise", systemImage: "plus.circle")
                    }
                } header: {
                    HStack {
                        Text("Exercises")
                        Spacer()
                        EditButton()
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("New Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveTemplate()
                    }
                    .bold()
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $showingExercisePicker) {
                ExercisePickerView { definition in
                    exercises.append(NewTemplateExercise(
                        name: definition.name,
                        equipment: definition.equipment,
                        sets: 3,
                        reps: 10
                    ))
                }
            }
        }
    }

    private func saveTemplate() {
        let template = WorkoutTemplate(
            name: name.trimmingCharacters(in: .whitespaces),
            category: category
        )
        modelContext.insert(template)

        for (i, ex) in exercises.enumerated() {
            let templateExercise = TemplateExercise(
                exerciseName: ex.name,
                equipment: ex.equipment,
                defaultSets: ex.sets,
                defaultReps: ex.reps,
                sortOrder: i
            )
            templateExercise.template = template
        }

        try? modelContext.save()
        dismiss()
    }
}

struct NewTemplateExercise: Identifiable {
    let id = UUID()
    var name: String
    var equipment: String
    var sets: Int
    var reps: Int
}
