import SwiftUI
import SwiftData
import CloudKit

struct HomeView: View {// view de la pantalla de inicio
    
    // Accedemos al contexto de swift data
    @Environment(\.modelContext) private var context
    
    //    consultamos las tablas
    @Query(sort: \Notes.date, order: .reverse) private var notes: [Notes] // buscamos si hya rgistros ,y si tienen  fecha
    var body: some View {
        NavigationStack {
            ZStack {
                
                if notes.isEmpty { //ponemos condicional de si no tiene contenido , va a  mostrar la pantalla de coienzo (no hay nada)
                    VStack {
                        NavigationLink { //Este actua como un boton que manda a otra pagina NO HAY QUE USAR BOTTON SI USO ESTE
                            NewNoteView()
                        } label: {
                            Image(systemName: "plus")
                            
                        }
                        .font(.system(size: 20))
                        .buttonStyle(.glass)
                        .padding()
                        Text("¿No hay nada?")
                            .font(.title3)
                        Text("¡Crea tu primer registro ya!")
                            .font(.callout)
                            .onAppear {
                            }
                        
                    }
                } else {//caso contrario mostrar la pantalla de notas
                    NotesList(notes: notes)
                }
            }
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(for: Notes.self, inMemory: true) // ¡Importante! Sino crashea el preview
}

struct NewNoteView: View {//iniciar el contexto y swift data
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State var situacion: String = ""
    @State var fecha: Date = Date()
    @State var pensamiento: String = ""
    @State var emocion: String = ""
    @State var conducta: String = ""
    @State var afronto: String = ""
    @State var impacto: Int = 5
   
    var body: some View {
        NavigationStack {//formulario Diario
            VStack {
                Form {
                    Section("TCC"){
                        TextField("Situación", text: $situacion, axis: .vertical) //el Axis vertical sirve para que se valla agrandando el contenedor de masnera vetical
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
            .navigationTitle("Nueva entrada")//poner aquí para evitar problemas de optimización
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true) // Ocultar el botón de "volver"
            .toolbar {//barra para poner los botones guardar y cancelar
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss() //se cancela todo
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        let nuevaNota = Notes(
                            date: fecha,
                            situacion: situacion,
                            pensamiento: pensamiento,
                            emocion: emocion,
                            conducta: conducta,
                            afronto: afronto,
                            impacto: impacto
                        )
                        context.insert(nuevaNota)
                        // Guardado explícito recomendado para empujar a disco/CloudKit
                        try? context.save()
                        dismiss()
#if DEBUG // solo para cuando estoy haciendo un begguger de errores
                        do {
                            let todas = (try? context.fetch(FetchDescriptor<Notes>())) ?? [] //DEBUG , para verificar que las notas si se guarden
                            print("=== TUS NOTAS GUARDADAS ===")
                            for nota in todas {
                                print("📅 \(nota.date.formatted(date: .abbreviated, time: .shortened))")
                                print("   Situación: \(nota.situacion)")
                                print("   Emoción: \(nota.emocion) | Impacto: \(nota.impacto)/10\n")
                                print("Total: \(todas.count) notas")
                            }
                        }
#endif // DEBUG
                }
                    .disabled(situacion.isEmpty)
                }
            }
        }
    }
}
#Preview  ("Nueva nota"){
    NewNoteView()
}

struct NotesList: View {
    // Aceptamos el arreglo de SwiftData Notes desde fuera
    let notes: [Notes]
    @State private var selectedNote: Notes? = nil
    
    var body: some View {
        NavigationStack {
            List(notes) { note in
                NavigationLink(destination: WatchNoteDetailView(note: note)) {
                    VStack(alignment: .leading, spacing: 4) {
                        // Solo fecha e impacto en la lista
                        Text(note.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(note.situacion)
                            .font(.footnote)
                            .lineLimit(2)
                        
                        HStack {
                            Image(systemName: "heart.fill")
                                .font(.caption2)
                                .foregroundColor(impactColor(note.impacto))
                            Text("\(note.impacto)/10")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Registros")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    NavigationLink(destination: NewNoteView()) {
                    Image(systemName: "plus")
                            .font(.headline)
                            .foregroundColor(.blue)
                    }
                }
            }
        }
    }
    
    // Helper para color según impacto
    func impactColor(_ impact: Int) -> Color {
        switch impact {
        case 1...3: return .green
        case 4...6: return .yellow
        case 7...10: return .red
        default: return .gray
        }
    }
}

// Vista de detalle para Apple Watch
struct WatchNoteDetailView: View {
    let note: Notes
    
    var body: some View {
        
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                // Fecha e impacto
                VStack(alignment: .leading, spacing: 4) {
                    Text(note.date.formatted(date: .long, time: .shortened))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        Text("Impacto:")
                            .font(.caption)
                            .bold()
                        Text("\(note.impacto)/10")
                            .font(.caption)
                            .foregroundColor(impactColor(note.impacto))
                    }
                }
                .padding(.bottom, 8)
                
                Divider()
                
                // Situación
                SectionView(title: "Situación", content: note.situacion)
                
                // Campos opcionales
                if !note.pensamiento.isEmpty {
                    SectionView(title: "Pensamiento", content: note.pensamiento)
                }
                
                if !note.emocion.isEmpty {
                    SectionView(title: "Emoción", content: note.emocion)
                }
                
                if !note.conducta.isEmpty {
                    SectionView(title: "Conducta", content: note.conducta)
                }
                
                if !note.afronto.isEmpty {
                    SectionView(title: "Afronto", content: note.afronto)
                }
            }
            .padding(.horizontal, 8)
        }
        .navigationTitle("Detalle")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    func impactColor(_ impact: Int) -> Color {
        switch impact {
        case 1...3: return .green
        case 4...6: return .yellow
        case 7...10: return .red
        default: return .gray
        }
    }
}

// Componente reutilizable para secciones
struct SectionView: View {
    let title: String
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .bold()
                .foregroundColor(.accentColor)
            
            Text(content)
                .font(.footnote)
                .foregroundColor(.primary)
        }
        .padding(.bottom, 8)
    }
}

// ERROR CORREGIDO #8: El Preview ahora está FUERA del struct NotesList
#Preview("Pantalla lista de notas") {
    // Creamos el contenedor en memoria para pruebas locales en Preview
    let container = try! ModelContainer(
        for: Notes.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    
    let sampleNotes: [Notes] = {
        let context = container.mainContext
        
        let nota1 = Notes(
            date: Date(),
            situacion: "Me peleé con mi pareja",
            pensamiento: "Nunca me entiende",
            emocion: "Ira",
            conducta: "Le grité y me fui dando un portazo",
            afronto: "Salí a caminar 30 min y respiré",
            impacto: 8
        )
        
        let nota2 = Notes(
            date: Calendar.current.date(byAdding: .day, value: -1, to: Date())!,
            situacion: "Aprobé el examen final",
            pensamiento: "¡Sí puedo cuando me esfuerzo!",
            emocion: "Alegría",
            conducta: "Lloré de emoción y llamé a mi mamá",
            afronto: "Me compré un helado",
            impacto: 2
        )
        
        [nota1, nota2].forEach { context.insert($0) }
        return [nota1, nota2]
    }()
    
    NotesList(notes: sampleNotes)
        .modelContainer(container)
}
