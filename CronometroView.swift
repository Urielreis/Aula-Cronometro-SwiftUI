//
//  CronometroView.swift
//  Aula Cronometro SwiftUI
//
//  Created for iOS Labs
//

import SwiftUI

// MARK: - CronometroView
// Esta view implementa a funcionalidade de cronômetro com animação circular
struct CronometroView: View {
    // MARK: - Propriedades
    
    // Estados para controlar o cronômetro
    @State private var tempoDecorrido: TimeInterval = 0
    @State private var cronometroAtivo = false
    @State private var timer: Timer? = nil
    @State private var ultimoTempo: Date? = nil
    
    // Estados para controlar a animação
    @State private var escalaCirculo: CGFloat = 1.0
    @State private var rotacaoCirculo: Double = 0
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: 30) {
            // Título da tela
            Text("Cronômetro")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.top, 20)
            
            // Círculo animado que representa o cronômetro
            ZStack {
                // Círculo de fundo
                Circle()
                    .stroke(Color.blue.opacity(0.2), lineWidth: 15)
                    .frame(width: 250, height: 250)
                
                // Círculo de progresso
                Circle()
                    .trim(from: 0, to: min(CGFloat(tempoDecorrido / 60.0), 1.0))
                    .stroke(Color.blue, style: StrokeStyle(lineWidth: 15, lineCap: .round))
                    .frame(width: 250, height: 250)
                    .rotationEffect(.degrees(-90)) // Começa do topo
                
                // Círculo interno que pulsa como um batimento
                Circle()
                    .fill(cronometroAtivo ? Color.red.opacity(0.7) : Color.blue.opacity(0.5))
                    .frame(width: 200, height: 200)
                    .scaleEffect(escalaCirculo)
                    .rotationEffect(.degrees(rotacaoCirculo))
                
                // Exibição do tempo
                VStack {
                    Text(formatarTempo(tempoDecorrido))
                        .font(.system(size: 54, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    
                    Text("minutos : segundos : centésimos")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(20)
            
            // Botões de controle
            HStack(spacing: 30) {
                // Botão Iniciar/Pausar
                Button(action: {
                    if cronometroAtivo {
                        pausarCronometro()
                    } else {
                        iniciarCronometro()
                    }
                }) {
                    Image(systemName: cronometroAtivo ? "pause.fill" : "play.fill")
                        .font(.title)
                        .foregroundColor(.white)
                        .frame(width: 60, height: 60)
                        .background(cronometroAtivo ? Color.orange : Color.green)
                        .clipShape(Circle())
                }
                
                // Botão Reiniciar
                Button(action: {
                    reiniciarCronometro()
                }) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.title)
                        .foregroundColor(.white)
                        .frame(width: 60, height: 60)
                        .background(Color.red)
                        .clipShape(Circle())
                }
            }
            .padding()
            
            // Texto explicativo
            Text(cronometroAtivo ? "Cronômetro em execução" : "Cronômetro parado")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding()
            
            Spacer()
        }
        .padding()
        // Quando a view aparece, configuramos a animação
        .onAppear {
            // Inicia a animação de rotação
            withAnimation(Animation.linear(duration: 10).repeatForever(autoreverses: false)) {
                rotacaoCirculo = 360
            }
        }
        // Quando a view desaparece, cancelamos o timer
        .onDisappear {
            pausarCronometro()
        }
        // Observamos mudanças no estado do cronômetro para atualizar a animação
        .onChange(of: cronometroAtivo) { novoValor in
            if novoValor {
                // Inicia a animação de pulsação quando o cronômetro está ativo
                withAnimation(Animation.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                    escalaCirculo = 1.05
                }
            } else {
                // Para a animação de pulsação quando o cronômetro está parado
                withAnimation {
                    escalaCirculo = 1.0
                }
            }
        }
    }
    
    // MARK: - Métodos
    
    // Formata o tempo para exibição no formato MM:SS:CC
    private func formatarTempo(_ intervalo: TimeInterval) -> String {
        let minutos = Int(intervalo) / 60
        let segundos = Int(intervalo) % 60
        let centesimos = Int((intervalo.truncatingRemainder(dividingBy: 1)) * 100)
        
        return String(format: "%02d:%02d:%02d", minutos, segundos, centesimos)
    }
    
    // Inicia o cronômetro
    private func iniciarCronometro() {
        cronometroAtivo = true
        ultimoTempo = Date()
        
        // Configura um timer que atualiza a cada 0.01 segundos (centésimos)
        timer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { _ in
            if let ultimoTempo = ultimoTempo {
                let agora = Date()
                let delta = agora.timeIntervalSince(ultimoTempo)
                self.ultimoTempo = agora
                tempoDecorrido += delta
            }
        }
    }
    
    // Pausa o cronômetro
    private func pausarCronometro() {
        cronometroAtivo = false
        timer?.invalidate()
        timer = nil
        ultimoTempo = nil
    }
    
    // Reinicia o cronômetro
    private func reiniciarCronometro() {
        pausarCronometro()
        tempoDecorrido = 0
    }
}

// MARK: - Preview
struct CronometroView_Previews: PreviewProvider {
    static var previews: some View {
        CronometroView()
    }
}