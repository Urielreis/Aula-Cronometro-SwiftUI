//
//  TimerView.swift
//  Aula Cronometro SwiftUI
//
//  Created for iOS Labs
//

import SwiftUI

// MARK: - TimerView
// Esta view implementa a funcionalidade de timer com animação de progresso circular
struct TimerView: View {
    // MARK: - Propriedades
    
    // Estados para controlar o timer
    @State private var tempoSelecionado: TimeInterval = 60 // 1 minuto por padrão
    @State private var tempoRestante: TimeInterval = 60
    @State private var timerAtivo = false
    @State private var timer: Timer? = nil
    
    // Estados para controlar a animação
    @State private var rotacaoCirculo: Double = 0
    @State private var escalaCirculo: CGFloat = 1.0
    @State private var timerConcluido = false
    
    // Seleção de tempo em minutos e segundos
    @State private var minutosSelecionados = 1
    @State private var segundosSelecionados = 0
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: 30) {
            // Título da tela
            Text("Timer")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.top, 20)
            
            // Círculo animado que representa o timer
            ZStack {
                // Círculo de fundo
                Circle()
                    .stroke(Color.purple.opacity(0.2), lineWidth: 15)
                    .frame(width: 250, height: 250)
                
                // Círculo de progresso
                Circle()
                    .trim(from: 0, to: max(CGFloat(tempoRestante / tempoSelecionado), 0.0))
                    .stroke(timerConcluido ? Color.green : Color.purple, style: StrokeStyle(lineWidth: 15, lineCap: .round))
                    .frame(width: 250, height: 250)
                    .rotationEffect(.degrees(-90)) // Começa do topo
                
                // Círculo interno que pulsa quando o timer está ativo
                Circle()
                    .fill(timerConcluido ? Color.green.opacity(0.7) : (timerAtivo ? Color.purple.opacity(0.7) : Color.purple.opacity(0.3)))
                    .frame(width: 200, height: 200)
                    .scaleEffect(escalaCirculo)
                    .rotationEffect(.degrees(rotacaoCirculo))
                
                // Exibição do tempo restante
                VStack {
                    Text(formatarTempo(tempoRestante))
                        .font(.system(size: 54, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    
                    Text("minutos : segundos")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(20)
            
            // Seleção de tempo (apenas visível quando o timer não está ativo)
            if !timerAtivo && !timerConcluido {
                HStack(spacing: 20) {
                    // Seleção de minutos
                    VStack {
                        Text("Minutos")
                            .font(.headline)
                        
                        Picker("Minutos", selection: $minutosSelecionados) {
                            ForEach(0..<60) { minuto in
                                Text("\(minuto)")
                            }
                        }
                        .pickerStyle(WheelPickerStyle())
                        .frame(width: 100, height: 100)
                        .clipped()
                        .onChange(of: minutosSelecionados) { _ in
                            atualizarTempoSelecionado()
                        }
                    }
                    
                    // Seleção de segundos
                    VStack {
                        Text("Segundos")
                            .font(.headline)
                        
                        Picker("Segundos", selection: $segundosSelecionados) {
                            ForEach(0..<60) { segundo in
                                Text("\(segundo)")
                            }
                        }
                        .pickerStyle(WheelPickerStyle())
                        .frame(width: 100, height: 100)
                        .clipped()
                        .onChange(of: segundosSelecionados) { _ in
                            atualizarTempoSelecionado()
                        }
                    }
                }
                .padding(.horizontal)
            }
            
            // Botões de controle
            HStack(spacing: 30) {
                // Botão Iniciar/Pausar
                Button(action: {
                    if timerAtivo {
                        pausarTimer()
                    } else {
                        iniciarTimer()
                    }
                }) {
                    Image(systemName: timerAtivo ? "pause.fill" : "play.fill")
                        .font(.title)
                        .foregroundColor(.white)
                        .frame(width: 60, height: 60)
                        .background(timerAtivo ? Color.orange : Color.green)
                        .clipShape(Circle())
                }
                .disabled(timerConcluido || (tempoSelecionado <= 0 && !timerAtivo))
                
                // Botão Reiniciar
                Button(action: {
                    reiniciarTimer()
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
            Text(timerConcluido ? "Timer concluído!" : (timerAtivo ? "Timer em execução" : "Configure e inicie o timer"))
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding()
            
            Spacer()
        }
        .padding()
        // Quando a view aparece, configuramos a animação
        .onAppear {
            // Inicia a animação de rotação
            withAnimation(Animation.linear(duration: 20).repeatForever(autoreverses: false)) {
                rotacaoCirculo = 360
            }
            
            // Inicializa o tempo restante com o tempo selecionado
            tempoRestante = tempoSelecionado
        }
        // Quando a view desaparece, cancelamos o timer
        .onDisappear {
            pausarTimer()
        }
        // Observamos mudanças no estado do timer para atualizar a animação
        .onChange(of: timerAtivo) { novoValor in
            if novoValor {
                // Inicia a animação de pulsação quando o timer está ativo
                withAnimation(Animation.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                    escalaCirculo = 1.05
                }
            } else {
                // Para a animação de pulsação quando o timer está parado
                withAnimation {
                    escalaCirculo = 1.0
                }
            }
        }
    }
    
    // MARK: - Métodos
    
    // Atualiza o tempo selecionado com base nos valores dos pickers
    private func atualizarTempoSelecionado() {
        tempoSelecionado = TimeInterval(minutosSelecionados * 60 + segundosSelecionados)
        tempoRestante = tempoSelecionado
        timerConcluido = false
    }
    
    // Formata o tempo para exibição no formato MM:SS
    private func formatarTempo(_ intervalo: TimeInterval) -> String {
        let minutos = Int(intervalo) / 60
        let segundos = Int(intervalo) % 60
        
        return String(format: "%02d:%02d", minutos, segundos)
    }
    
    // Inicia o timer
    private func iniciarTimer() {
        // Se o timer já foi concluído, reinicie-o
        if timerConcluido {
            reiniciarTimer()
            return
        }
        
        // Se o tempo selecionado for zero, não faça nada
        if tempoSelecionado <= 0 {
            return
        }
        
        timerAtivo = true
        
        // Configura um timer que atualiza a cada segundo
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if tempoRestante > 0 {
                tempoRestante -= 1
            } else {
                // Timer concluído
                timerConcluido = true
                pausarTimer()
                
                // Animação de conclusão
                withAnimation {
                    escalaCirculo = 1.2
                }
                
                // Volta ao tamanho normal após um breve período
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation {
                        escalaCirculo = 1.0
                    }
                }
            }
        }
    }
    
    // Pausa o timer
    private func pausarTimer() {
        timerAtivo = false
        timer?.invalidate()
        timer = nil
    }
    
    // Reinicia o timer
    private func reiniciarTimer() {
        pausarTimer()
        timerConcluido = false
        tempoRestante = tempoSelecionado
    }
}

// MARK: - Preview
struct TimerView_Previews: PreviewProvider {
    static var previews: some View {
        TimerView()
    }
}