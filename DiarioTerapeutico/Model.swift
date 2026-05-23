//
//  Model.swift
//  DiarioTerapeutico
//

import Foundation
import SwiftData
import CloudKit

@Model
final class Notes {
    // ID único: ahora con default para CloudKit, SIN @Attribute(.unique) porque CloudKit no lo soporta
    var id: UUID = UUID()  // ← CAMBIO: Valor por defecto + quitamos .unique
    
    // Fecha de la entrada: ya tiene default, perfecto
    var date: Date = Date()
    
    // Campos del modelo cognitivo-conductual: TODOS con defaults vacíos para CloudKit
    var situacion: String = ""     // ← NUEVO: Default vacío
    var pensamiento: String = ""   // ← NUEVO: Default vacío
    var emocion: String = ""       // ← NUEVO: Default vacío
    var conducta: String = ""      // ← NUEVO: Default vacío
    var afronto: String = ""       // ← NUEVO: Default vacío
    
    // Impacto emocional del 1 al 10: con default medio
    var impacto: Int = 5           // ← Ya lo tenías, pero confirma que esté
    //modo inteligencia artificial
    var iaTitle: String = ""
    var iaDescription: String = ""
    
    // MARK: - Inicializador cómodo (usa los defaults automáticamente)
    init(
        date: Date = Date(),                    // Usa default si no pasas nada
        situacion: String = "",
        pensamiento: String = "",
        emocion: String = "",
        conducta: String = "",
        afronto: String = "",
        impacto: Int = 5,
        iaTitle: String = "",
        iaDescription: String = ""
        
    ) {
        self.date = date
        self.situacion = situacion
        self.pensamiento = pensamiento
        self.emocion = emocion
        self.conducta = conducta
        self.afronto = afronto
        self.impacto = impacto
        self.iaTitle = iaTitle
        self.iaDescription = iaDescription
        // id se inicializa automáticamente con el default
    }
}
