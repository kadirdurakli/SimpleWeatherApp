//
//  ContentView.swift
//  Weather App
//
//  Created by Kadir Duraklı on 29.09.2025.
//

import SwiftUI
import Combine

struct ContentView: View {
    
    private let accentGradient = LinearGradient(
        colors: [
            Color(red: 0.60, green: 0.70, blue: 1.00), // açık mavi
            Color(red: 0.80, green: 0.50, blue: 1.00), // mor
            Color(red: 1.00, green: 0.60, blue: 0.80)  // pembe
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    @State private var screenH: CGFloat = 0

    @StateObject private var lm: LocationManager
    @StateObject private var viewModel: WeatherViewModel
    
    init() {
            let manager = LocationManager()
            _lm = StateObject(wrappedValue: manager)
            _viewModel = StateObject(wrappedValue: WeatherViewModel(locationManager: manager))
        }
    

    @State private var showSheet = true
    @State private var sheetDetent: PresentationDetent = .height(360)

    
    private var headerTexts: some View {
        VStack(spacing: -10) {
            Text(lm.city ?? "--")
                .font(.title).bold()

            Text("\(viewModel.currentTemp)°")
                .font(.system(size: 80, weight: .semibold))

            Text("H: \(viewModel.highTemp)°   L: \(viewModel.lowTemp)°")
                .font(.system(size: 15, weight: .medium))

            Text(viewModel.conditionText)
                .padding(.top, 15)
                .font(.subheadline)
                .opacity(0.7)
        }
        .onAppear {
            lm.requestWhenInUse()
            lm.requestOneShotLocation()
        }
    }

    var body: some View {
        ZStack {
            Image("weatherBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            GeometryReader { geo in
                Color.clear
                    .onAppear { screenH = geo.size.height }
            }
            
            
            
            headerTexts
                .compositingGroup()
                .overlay(alignment: .topLeading) {
                    accentGradient
                }
                .mask {
                    headerTexts
                }
                .padding(.top, -(screenH * 0.47))
                
                .padding(.horizontal)

            Spacer()
        }
        
        .task {
            await viewModel.loadWeather()
        }
        .onReceive(lm.$lastLocation.compactMap { $0 }) { _ in
            Task { await viewModel.loadWeather() }
        }
        
        
        .sheet(isPresented: $showSheet) {
            BottomSheetView(sheetDetent: $sheetDetent, viewModel: viewModel)
                .presentationDetents([.height(360), .large], selection: $sheetDetent)
                .onAppear { sheetDetent = .height(360) }
                .presentationBackgroundInteraction(.enabled)
                .preferredColorScheme(.dark)
                .interactiveDismissDisabled(true)
            
        }
    }
}

struct BottomSheetView: View {
    @Binding var sheetDetent: PresentationDetent
    @ObservedObject var viewModel: WeatherViewModel

    var body: some View {
        VStack {
            Text("Hourly Forecast")
                .padding(.top, 40)
                .padding(.bottom, 80)
                .frame(height: 20)
                .font(.system(size: 20))
                .font(.caption).bold()
                .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(red: 0.6, green: 0.7, blue: 1.0), // açık mavi
                                Color(red: 0.7, green: 0.5, blue: 1.0), // mor
                                Color(red: 1.0, green: 0.6, blue: 0.8)  // pembe tonunda yansıma
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    
                    let count = min(
                        viewModel.hourlyLabels.count,
                        viewModel.hourlyTemps.count,
                        viewModel.hourlySymbols.count
                    )
                    
                    ForEach(0..<count, id: \.self) { i in
                        VStack(spacing: 8) {
                            Text(i == 0 ? "Now" : viewModel.hourlyLabels[i])
                                .font(.system(size: 20))
                                .font(.caption).bold()
                                .foregroundStyle(.white)
                                .frame(width: 75, height: 60)

                            Image(systemName: viewModel.hourlySymbols[i])
                                .font(.title2)
                                .foregroundStyle(.white)
                                .frame(height: 60)

                            Text("\(viewModel.hourlyTemps[i])°")
                                .font(.system(size: 20))
                                .font(.caption).bold()
                                .foregroundStyle(.white)
                                .frame(height: 60)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 50, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color(red: 0.05, green: 0.10, blue: 0.35).opacity(0.9), // çok koyu mavi
                                            Color(red: 0.25, green: 0.05, blue: 0.45).opacity(0.9)  // çok koyu mor
                                        ]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                
                            
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 50)
                                .stroke(
                                    LinearGradient(
                                        colors: [.white.opacity(0.40), .white.opacity(0.12), .clear],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                        .shadow(color: .black.opacity(0.22), radius: 14, y: 8)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 50)
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
