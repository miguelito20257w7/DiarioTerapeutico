//
//  WelcomeView.swift
//  DiarioTerapeutico
//
//  Created by Miguel Angel Salazar Garcia on 6/12/25.
//

import SwiftUI

struct WelcomeView: View {
    
    // Esta variable guarda si el usuario ya vio la pantalla de inicio
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome: Bool = false
    
    //interfaz pantalla de bienvenida
    var body: some View {
        VStack {
            Image("Welcome")
                .resizable()
                .scaledToFit()
                .frame(width: 350, height: 350)
                .padding()
            Text("Bienvenido a tu diario terapéutico")
                .font(.largeTitle)
                .bold()
                .multilineTextAlignment(.center)//this put the text in the center
            
            
            Button("Comenzar"){//things that the buton is gonna do
            hasSeenWelcome = true
            }
            .buttonStyle(.glassProminent)//liquid glass efect (for buttons)
            .font(Font.largeTitle.bold())
            .padding()
            
            
        }
        }
        
    }
    
#Preview {
    WelcomeView()
}
