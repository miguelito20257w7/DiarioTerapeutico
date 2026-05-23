//
//  NewNoteIA.swift
//  DiarioTerapeutico
//
//  Created by Miguel Angel Salazar Garcia on 12/14/25.
//

import SwiftUI
import SwiftData
import CloudKit

struct NewNoteIA: View {
    @Environment(\.modelContext) private var context
    @Environment(\.editMode) private var editMode
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                Text("Nota nueva")
                    .font(.title)
                    .padding()
                
                Spacer()
            }
            .navigationTitle("Funciones con IA")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack {
                        Button("Cancelar") {
                            dismiss()
                        }
                        
                    }
                }
            }
            
            .toolbar{
                        Button("Guardar") {
                        // Acción para "Hola"
                    }
                
            }
        }.navigationBarBackButtonHidden(true)
    }
}

#Preview {
    NewNoteIA()
}
