//
//  DiarioTerapeuticoApp.swift
//  DiarioTerapeutico
//
//  Created by Miguel Angel Salazar Garcia on 6/12/25.
//

import SwiftUI
import SwiftData
import CloudKit

// Punto de entrada de la app (equivalente a @UIApplicationMain en UIKit).
// Conforma el protocolo App, lo que permite definir las escenas (ventanas) y su contenido.
@main
struct DiarioTerapeuticoApp: App {
    // @AppStorage almacena y lee valores desde UserDefaults de forma automática.
    // Clave: "hasSeenWelcome". Si no existe, toma el valor por defecto (false).
    // Este valor persiste entre lanzamientos de la app.
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome: Bool = false

    // MARK: - SwiftData: ModelContainer
    // Este contenedor es el "stack" de persistencia de SwiftData (similar a Core Data).
    // Aquí lo creamos explícitamente para:
    // - Asegurar que no sea "in-memory" (o sea, que persiste en disco).
    // - Permitir que use CloudKit si iCloud/CloudKit están habilitados en el target.
    // - Inyectarlo a toda la app a través del Scene.
    //
    // IMPORTANTE:
    // - Para que sincronice con iCloud, en el target (Signing & Capabilities):
    //   * Añade "iCloud" y marca "CloudKit".
    //   * Selecciona un "iCloud Container" válido (por ejemplo: iCloud.com.tu.bundle.id).
    // - Usa el MISMO Bundle ID y el mismo container en todos los dispositivos donde pruebes.
    // - La sincronización puede tardar algunos segundos/minutos. Revisa la consola por errores.
    private let modelContainer: ModelContainer = {
        // ModelConfiguration controla cómo se comporta el almacenamiento.
        // Sin parámetros = persistente por defecto en disco (isStoredInMemoryOnly = false).
        // Si tuvieras múltiples modelos o quisieras particionar, puedes crear más configuraciones.
        let configuration = ModelConfiguration()

        do {
            // Registramos el/los modelos (@Model) que va a manejar este contenedor.
            // En este caso, solo "Notes".
            // Si tuvieras más modelos, los agregas aquí.
            return try ModelContainer(for: Notes.self, configurations: configuration)
        } catch {
            // Si algo falla al crear el contenedor, es un error crítico.
            // En una app real, podrías mostrar una pantalla de error o intentar recuperarte.
            fatalError("No se pudo crear el ModelContainer: \(error)")
        }
    }()

    // MARK: - Scene
    // Aquí definimos la(s) escena(s) de la app. En iOS típicamente hay una WindowGroup.
    // Todo lo que pongas dentro se muestra en la ventana principal.
    var body: some Scene {
        WindowGroup {
            // NavigationStack proporciona navegación tipo "push" moderna (sustituye a NavigationView).
            NavigationStack {
                // Lógica de ruteo inicial:
                // - Si el usuario ya vio la pantalla de bienvenida, lo mandamos a HomeView.
                // - Si NO la ha visto, mostramos WelcomeView.
                if hasSeenWelcome {
                    HomeView()
                        // Efecto de transición cuando aparece HomeView (desde abajo).
                        .transition(.move(edge: .bottom))
                        // Título de la barra de navegación para esta vista.
                        .navigationBarTitle("Diario Terapéutico")
                } else {
                    WelcomeView()
                        // Efecto de transición cuando aparece WelcomeView (desde arriba).
                        .transition(.move(edge: .top))
                }
            }
            // Animación para cuando cambie "hasSeenWelcome".
            // Usamos un resorte suave para que el cambio entre pantallas se vea fluido.
            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: hasSeenWelcome)
        }
        // Inyectamos el ModelContainer (SwiftData) a toda la escena.
        // Esto permite que en cualquier vista puedas usar:
        // - @Environment(\.modelContext) para obtener el contexto.
        // - @Query para consultar tus modelos (@Model) como "Notes".
        .modelContainer(modelContainer)
    }
}
