//
//  ContentView.swift
//  Aula Cronometro SwiftUI
//
//  Created for iOS Labs
//

import SwiftUI

// MARK: - ContentView
// Esta é a view principal que contém a TabView para navegação entre as três abas
struct ContentView: View {
    // Variável de estado para controlar a aba selecionada
    @State private var selectedTab = 0
    
    var body: some View {
        // TabView permite criar uma interface com abas na parte inferior da tela
        TabView(selection: $selectedTab) {
            // Primeira aba - Alarme
            AlarmeView()
                .tabItem {
                    Image(systemName: "alarm.fill") // Ícone de alarme
                    Text("Alarme") // Texto descritivo
                }
                .tag(0) // Tag para identificar esta aba
            
            // Segunda aba - Cronômetro
            CronometroView()
                .tabItem {
                    Image(systemName: "stopwatch.fill") // Ícone de cronômetro
                    Text("Cronômetro") // Texto descritivo
                }
                .tag(1) // Tag para identificar esta aba
            
            // Terceira aba - Timer
            TimerView()
                .tabItem {
                    Image(systemName: "timer") // Ícone de timer
                    Text("Timer") // Texto descritivo
                }
                .tag(2) // Tag para identificar esta aba
        }
        // Definindo a cor de acento do aplicativo para personalizar a aparência
        .accentColor(.blue)
    }
}

// MARK: - Preview
// Esta estrutura permite visualizar a interface no Canvas do Xcode
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}