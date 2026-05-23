# Diario Terapéutico

App de iOS y watchOS para llevar un diario personal de terapia. Permite registrar notas, reflexiones y avances con sincronización automática via iCloud.

## Tecnologías

- **Swift + SwiftUI** — Desarrollo nativo iOS/watchOS
- **SwiftData** — Persistencia de datos local
- **CloudKit** — Sincronización con iCloud entre dispositivos
- **watchOS companion app** — App complementaria para Apple Watch

## Estructura del proyecto

```
DiarioTerapeutico/
├── DiarioTerapeuticoApp.swift    # Entry point, configuración SwiftData
├── HomeView.swift                # Interfaz principal del diario
├── WelcomeView.swift             # Pantalla de bienvenida / onboarding
├── NoteFormView.swift            # Formulario de creación/edición de notas
├── NewNoteIA.swift               # Integración con IA para análisis de notas
└── Model.swift                   # Modelos de datos (Notes)

DiarioTerapeuticoWatch Watch App/ # App complementaria para Apple Watch
```

## Funcionalidades

- Registro de notas terapéuticas con soporte de texto rico
- Sincronización automática entre iPhone y otros dispositivos via CloudKit
- App complementaria para Apple Watch
- Transiciones animadas en la navegación
- Análisis de notas con inteligencia artificial (NewNoteIA)

## Requisitos

- Xcode 15+
- iOS 17+ / watchOS 10+
- Cuenta de Apple Developer con CloudKit habilitado

## Configuración

1. Abre `DiarioTerapeutico.xcodeproj` en Xcode
2. Configura el Team y Bundle Identifier en los targets
3. Habilita las capacidades **CloudKit** e **iCloud** en Signing & Capabilities
4. Compila y corre en simulador o dispositivo físico
