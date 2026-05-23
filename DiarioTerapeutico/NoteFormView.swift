//  NoteFormView.swift
//  Solo para EDITAR una nota existente

import SwiftUI
import SwiftData
import CloudKit

struct NoteFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let note: Notes  // SwiftData @Model; no @ObservedObject
    
    // Estados locales que siempre se inicializan con los valores actuales de la nota
    @State private var situacion: String
    @State private var fecha: Date
    @State private var pensamiento: String
    @State private var emocion: String
    @State private var conducta: String
    @State private var afronto: String
    @State private var impacto: Int
    
    init(note: Notes) {
        self.note = note
        
        // Inicializamos los @State con los valores reales de la nota
        _situacion = State(initialValue: note.situacion)
        _fecha = State(initialValue: note.date)
        _pensamiento = State(initialValue: note.pensamiento)
        _emocion = State(initialValue: note.emocion)
        _conducta = State(initialValue: note.conducta)
        _afronto = State(initialValue: note.afronto)
        _impacto = State(initialValue: note.impacto)
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                Form {
                    Section("Fecha")  {
                        DatePicker("Selecciona una fecha", selection: $fecha)
                            .frame(maxWidth: .infinity)
                    }
                    Section("TCC"){
                        TextField("Situación", text: $situacion, axis: .vertical)
                            .frame(maxWidth: .infinity)
                        TextField("Pensamiento", text: $pensamiento, axis: .vertical)
                            .frame(maxWidth: .infinity)
                        TextField("Emoción", text: $emocion, axis: .vertical)
                            .frame(maxWidth: .infinity)
                        TextField("Conducta", text: $conducta, axis: .vertical)
                            .frame(maxWidth: .infinity)
                        TextField("Afronto", text: $afronto, axis: .vertical)
                            .frame(maxWidth: .infinity)
                        VStack(alignment: .leading) {
                            HStack {
                                Text("Impacto emocional")
                                Spacer()
                                Text("\(impacto)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.blue)
                            }
                            Slider(value: Binding(
                                get: { Double(impacto) },
                                set: { impacto = Int($0.rounded()) }
                            ), in: 1...10, step: 1)
                            .tint(.blue)
                        }
                        .padding(.top, 8)
                    }
                }
            }
            .navigationTitle("Editar entrada")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true) // Ocultar el botón de "volver"
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        saveChanges()
                        dismiss()
                    }
                    .disabled(situacion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    private func saveChanges() {
        // Actualizamos TODOS los campos de la nota original
        note.date = fecha
        note.situacion = situacion
        note.pensamiento = pensamiento
        note.emocion = emocion
        note.conducta = conducta
        note.afronto = afronto
        note.impacto = impacto
        
        // Guardado explícito recomendado para empujar a disco/CloudKit
        try? context.save()
        
        #if DEBUG
        debugPrint("Nota editada y guardada correctamente 🎉")
        #endif
    }
}

#Preview {
    // Para el preview necesitamos una nota de ejemplo
    let container = try! ModelContainer(for: Notes.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let context = container.mainContext
    let sampleNote = Notes(
        date: Date(),
        situacion: "",
        pensamiento: "Todos son idiotas",
        emocion: "Ira",
        conducta: "Grité y toqué el claxon",
        afronto: "Respiré profundo",
        impacto: 8
    )
    context.insert(sampleNote)
    
    return NoteFormView(note: sampleNote)
        .modelContainer(container)
}
