//
//  HomeView.swift
//  DiarioTerapeutico
//
//  Created by Miguel Angel Salazar Garcia on 6/12/25.
//

// pantalla principal de la app

import SwiftUI
import SwiftData
import CloudKit

struct HomeView: View {// view de la pantalla de inicio
    
    // Accedemos al contexto de swift data
    @Environment(\.modelContext) private var context
    @Environment(\.editMode) private var editMode
    
    //    consultamos las tablas
    @Query(sort: \Notes.date, order: .reverse) private var notes: [Notes] // buscamos si hya rgistros ,y si tienen  fecha
    var body: some View {
        NavigationStack {
            ZStack {
                //                fondo bonito jaja
                Color(.systemGroupedBackground).ignoresSafeArea(edges: .all)
                
                if notes.isEmpty { //ponemos condicional de si no tiene contenido , va a  mostrar la pantalla de coienzo (no hay nada)
                    VStack {
                        NavigationLink { //Este actua como un boton que manda a otra pagina NO HAY QUE USAR BOTTON SI USO ESTE
                            NewNoteView()
                        } label: {
                            Image(systemName: "plus")
                            
                        }
                        .font(.system(size: 60))
                        .buttonStyle(.glass)
                        .padding()
                        Text("¿No hay nada?")
                            .font(.largeTitle)
                        Text("¡Crea tu primer registro ya!")
                            .font(.title)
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
                    Section("Fecha")  {
                        DatePicker("Selecciona una fecha", selection: $fecha)
                            .frame(maxWidth: .infinity)
                    }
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



struct NotesList: View { // ya la vista de las notas ya guardadas
    let notes: [Notes]
    @Environment(\.modelContext) private var context // accedemos al contexto
    @Environment(\.editMode) private var editMode   // verificamos si estamos en modo de edicion
    @State private var selection = Set<Notes.ID>() // guardara las notas que vamos a eliminar
    @State private var noteToEdit: Notes? = nil    // estado para navegación basada en datos
    @State private var showDialog: Bool = false
    
    // NUEVO: conjunto de filas expandidas (múltiples)
    @State private var expanded: Set<Notes.ID> = []
    
    // Devuelve la única nota seleccionada (si existe exactamente una)
    private var selectedNote: Notes? {
        guard selection.count == 1, let id = selection.first else { return nil }
        return notes.first { $0.id == id }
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
    func deleteSelected() { // funcion para borrar las entradas
        for id in selection {
            if let note = notes.first(where: { $0.id == id }) {
                context.delete(note)
            }
        }
        selection.removeAll()
    }
    // Botones para modo edición
    private var editModeButtons: some View {
        HStack {
            Button {
                showDialog = true
            } label: {
                Label("Eliminar", systemImage: "trash")
                    .foregroundStyle(!selection.isEmpty ? .red : .secondary)
            }
            .disabled(selection.isEmpty)
            
            Button {
                if let note = selectedNote {
                    noteToEdit = note
                }
            } label: {
                Image(systemName: "pencil.circle")
                    .foregroundStyle(selection.count == 1 ? .blue : .secondary)
            }
            .disabled(selection.count != 1)
        }
    }

    // Botones para crear notas
    private var createButtons: some View {
        HStack(spacing: 16) {
            NavigationLink(destination: NewNoteView()) {
                Image(systemName: "square.and.pencil")
            }
            
            NavigationLink(destination: NewNoteIA()) {
                Image(systemName: "sparkles")
            }
        }
    }
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea(edges: .all)
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(notes) { note in
                        // ERROR CORREGIDO #1: Ahora toda la tarjeta está dentro de un VStack con padding y background
                        VStack(alignment: .leading, spacing: 8) {
                            // Cabecera (la fecha y impacto siempre visible)
                            HStack(alignment: .firstTextBaseline) {
                                Text(note.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.headline)
                                Image(systemName: "heart.fill")
                                    .font(.caption2)
                                    .foregroundColor(impactColor(note.impacto))
                                Text("Impacto: \(note.impacto)/10")
                                    .font(.caption)
                                Spacer() // indicador expandir y reducir
                                Image(systemName: expanded.contains(note.id) ? "chevron.down" : "chevron.right")
                                    .font(.caption)
                            }
                            
                            // ERROR CORREGIDO #2: Ahora "Situacion" está DENTRO del VStack principal
                            Text("Situacion:")
                                .font(.headline)
                                .padding(.top, 8)
                            Text(note.situacion)
                                .font(.body)
                            
                            // ahora, si expando el contenido
                            if expanded.contains(note.id) {
                                VStack(alignment: .leading, spacing: 8) { // contenedor vertical del contenido oculto
                                    if !note.pensamiento.isEmpty {
                                        Text("Pensamiento:")
                                            .font(.headline)
                                            .padding(.top, 8)
                                        Text(note.pensamiento)
                                            .font(.body)
                                    }
                                    if !note.emocion.isEmpty {
                                        Text("Emocion:")
                                            .font(.headline)
                                            .padding(.top, 8)
                                        Text(note.emocion)
                                            .font(.body)
                                    }
                                    if !note.conducta.isEmpty {
                                        Text("Conducta:")
                                            .font(.headline)
                                            .padding(.top, 8)
                                        Text(note.conducta)
                                            .font(.body)
                                    }
                                    if !note.afronto.isEmpty {
                                        Text("Afronto:")
                                            .font(.headline)
                                            .padding(.top, 8)
                                        Text(note.afronto)
                                            .font(.body)
                                    }
                                }
                                .transition(.opacity.animation(.easeInOut(duration: 0.2)))
                            }
                        } // <- FIN del VStack principal de la tarjeta
                        .padding(14) // Espaciado interno de la tarjeta
                        // Fondo adaptativo con colores de sistema:
                        // secondarySystemBackground crea "islas" que contrastan con systemGroupedBackground en claro/oscuro.
                        .background(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Color(uiColor: .secondarySystemBackground))
                        )
                        // Trazo/borde sutil siempre visible:
                        // - Si la nota está seleccionada en modo edición: usa el color de acento y grosor 2.
                        // - Si no está seleccionada: usa el color de separador del sistema con opacidad 0.6 y grosor 1.
                        // Esto mejora la visibilidad del contorno especialmente en modo oscuro.
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .stroke(
                                    selection.contains(note.id)
                                    ? Color.accentColor
                                    : Color(uiColor: .separator).opacity(0.6),
                                    lineWidth: selection.contains(note.id) ? 2 : 1
                                )
                        )
                        // Sombra ligera para separar las tarjetas del fondo:
                        // En oscuro la sombra se nota menos; 10% de opacidad da un realce sutil sin exagerar.
                        .shadow(color: Color.black.opacity(0.10), radius: 5, x: 0, y: 3)
                        // contentShape(Rectangle()) asegura que toda el área visible cuente como objetivo táctil (no solo el texto).
                        .contentShape(Rectangle())
                        // al tocar
                        .onTapGesture {
                            // ERROR CORREGIDO #4: Ahora la lógica tiene un else correcto
                            if editMode?.wrappedValue == .active {
                                // cuando esta en el modo de seleccion
                                if selection.contains(note.id) {
                                    selection.remove(note.id) // deselecciona si ya estaba
                                } else {
                                    selection.insert(note.id) // selecciona si no estaba
                                }
                            } else {
                                // cuando esta en el modo normal - expandir/contraer
                                withAnimation(.easeInOut) {
                                    if expanded.contains(note.id) {
                                        expanded.remove(note.id) // contrae
                                    } else {
                                        expanded.insert(note.id) // expande
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()
            }
        }
        // ERROR CORREGIDO #5: .toolbar y demás modifiers ahora están al nivel correcto (después del ZStack)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                if editMode?.wrappedValue == .active {
                    editModeButtons
                } else {
                    createButtons
                }
            }
        }
        .confirmationDialog("¿Estás seguro?", isPresented: $showDialog) {
            Button("Sí", role: .destructive) {
                deleteSelected()
                showDialog = false
                editMode?.wrappedValue = .inactive
            }
        } message: {
            Text("¿Estás seguro de que deseas eliminar esta nota?")
        }
        // ERROR CORREGIDO #6: Este código estaba suelto con un "if" mal formado (if EditMode?.wrappedValue == .inactive)
        // Ahora usa .onChange correctamente para limpiar la selección cuando sales del modo edición
        .onChange(of: editMode?.wrappedValue) { oldValue, newValue in
            if newValue == .inactive && !showDialog {
                selection.removeAll() // se deseleccionan todas
                withAnimation { expanded.removeAll() } // contrae todas las tarjetas
            }
        }
        // ERROR CORREGIDO #7: Navegación basada en datos: cuando noteToEdit tenga valor, empuja NoteFormView
        // IMPORTANTE: Necesitas crear la vista NoteFormView para que esto funcione
        .navigationDestination(item: $noteToEdit) { note in
            NoteFormView(note: note)
        }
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
