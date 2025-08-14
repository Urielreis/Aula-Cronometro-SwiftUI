//
//  AlarmeView.swift
//  Aula Cronometro SwiftUI
//
//  Created for iOS Labs
//

import SwiftUI

// MARK: - AlarmeView
// Esta view implementa a funcionalidade de alarme com animação de pulsação
struct AlarmeView: View {
    // MARK: - Propriedades
    
    // Estado para controlar se o alarme está ativo
    @State private var alarmeAtivo = false
    
    // Estado para armazenar a hora selecionada para o alarme
    @State private var horaAlarme = Date()
    
    // Estados para controlar a animação de pulsação
    @State private var escala: CGFloat = 1.0
    @State private var opacidade: Double = 1.0
    
    // Timer para simular o disparo do alarme (em um app real, usaríamos notificações)
    @State private var timer: Timer? = nil
    @State private var alarmeDisparado = false
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: 30) {
            // Título da tela
            Text("Alarme")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.top, 20)
            
            // Círculo que pulsa quando o alarme está disparado
            Circle()
                .fill(alarmeDisparado ? Color.red : Color.blue.opacity(0.3))
                .frame(width: 200, height: 200)
                .scaleEffect(alarmeDisparado ? escala : 1.0)
                .opacity(alarmeDisparado ? opacidade : 1.0)
                // Aplicamos a animação apenas quando o alarme está disparado
                .onChange(of: alarmeDisparado) { novoValor in
                    if novoValor {
                        // Inicia a animação de pulsação
                        withAnimation(Animation.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                            escala = 1.2
                            opacidade = 0.7
                        }
                    } else {
                        // Reseta a animação
                        withAnimation {
                            escala = 1.0
                            opacidade = 1.0
                        }
                    }
                }
            
            // Seletor de hora para o alarme
            DatePicker(
                "Selecione a hora:",
                selection: $horaAlarme,
                displayedComponents: .hourAndMinute
            )
            .datePickerStyle(WheelDatePickerStyle())
            .labelsHidden()
            .padding()
            .disabled(alarmeAtivo) // Desabilita quando o alarme está ativo
            
            // Exibe a hora selecionada em formato legível
            Text("Hora selecionada: \(formatarHora(horaAlarme))")
                .font(.headline)
            
            // Botão para ativar/desativar o alarme
            Button(action: {
                // Alterna o estado do alarme
                alarmeAtivo.toggle()
                
                if alarmeAtivo {
                    // Configura o timer para simular o disparo do alarme
                    // Em um app real, usaríamos notificações locais
                    configurarAlarme()
                } else {
                    // Cancela o alarme
                    cancelarAlarme()
                }
            }) {
                Text(alarmeAtivo ? "Desativar Alarme" : "Ativar Alarme")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(width: 200)
                    .background(alarmeAtivo ? Color.red : Color.blue)
                    .cornerRadius(10)
            }
            
            // Botão para parar o alarme quando disparado
            if alarmeDisparado {
                Button(action: {
                    pararAlarmeDisparado()
                }) {
                    Text("Parar Alarme")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(width: 200)
                        .background(Color.orange)
                        .cornerRadius(10)
                }
                .transition(.scale)
            }
            
            // Texto explicativo
            Text(alarmeAtivo ? "Alarme configurado para \(formatarHora(horaAlarme))" : "Configure e ative o alarme")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding()
            
            Spacer()
        }
        .padding()
        // Quando a view desaparece, cancelamos o timer
        .onDisappear {
            cancelarAlarme()
        }
    }
    
    // MARK: - Métodos
    
    // Formata a hora para exibição
    private func formatarHora(_ data: Date) -> String {
        let formatador = DateFormatter()
        formatador.timeStyle = .short
        return formatador.string(from: data)
    }
    
    // Configura o alarme (simulação)
    private func configurarAlarme() {
        // Em um app real, usaríamos UNUserNotificationCenter para agendar notificações
        // Para fins didáticos, vamos simular com um Timer que verifica a cada segundo
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            let agora = Date()
            let calendario = Calendar.current
            
            // Compara apenas hora e minuto
            let horaMinutoAgora = calendario.dateComponents([.hour, .minute], from: agora)
            let horaMinutoAlarme = calendario.dateComponents([.hour, .minute], from: horaAlarme)
            
            // Se a hora e minuto atuais correspondem ao alarme, dispara
            if horaMinutoAgora.hour == horaMinutoAlarme.hour && 
               horaMinutoAgora.minute == horaMinutoAlarme.minute {
                // Dispara o alarme
                if !alarmeDisparado {
                    alarmeDisparado = true
                }
            }
        }
    }
    
    // Cancela o alarme
    private func cancelarAlarme() {
        timer?.invalidate()
        timer = nil
        alarmeAtivo = false
        pararAlarmeDisparado()
    }
    
    // Para o alarme quando está disparado
    private func pararAlarmeDisparado() {
        alarmeDisparado = false
        // Não cancela o timer para que o alarme possa disparar novamente
        // se ainda estiver ativo e a hora corresponder
    }
}

// MARK: - Preview
struct AlarmeView_Previews: PreviewProvider {
    static var previews: some View {
        AlarmeView()
    }
}