//
//  WeatherView.swift
//  WeatherAppClass
//
//  Created by Ramone Hayes on 1/15/26.
//

import SwiftUI

struct WeatherView: View {
    @StateObject private var weatherViewModel = WeatherViewModel()
    @State private var showSearchSheet = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .topLeading) {
                
                // BACKGROUND
                Color.clear
                    .background {
                        ZStack {
                            Image("Road")
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                            
                            Color.black.opacity(0.5)
                        }
                        .ignoresSafeArea()
                    }

                // MAIN CONTENT
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 25) {
                        
                        // LOGO
                        logoSection
                            .padding(.top, 60)

                        // TITLE
                        Text("Ride Forecast")
                            .font(.system(size: 48, weight: .black, design: .serif))
                            .foregroundStyle(.white)
                            .shadow(radius: 5)

                        // SEARCH BUTTON
                        if weatherViewModel.cityName.isEmpty {
                            Button {
                                showSearchSheet = true
                            } label: {
                                HStack {
                                    Image(systemName: "magnifyingglass")
                                        .foregroundColor(.gray)
                                    Text("Search City...")
                                        .foregroundColor(.gray)
                                    Spacer()
                                }
                                .padding()
                                .frame(height: 55)
                                .background(Color.white)
                                .cornerRadius(10)
                            }
                            .padding(.horizontal)
                        }

                        // RIDE SAFETY BANNER
                        if !weatherViewModel.rideSafetyMessage.isEmpty {
                            safetyBanner
                        }

                        // 7-DAY OUTLOOK
                        if !weatherViewModel.dailyForecasts.isEmpty {
                            VStack(spacing: 0) {
                                ForEach(weatherViewModel.dailyForecasts) { day in
                                    HStack {
                                        Text(day.day)
                                            .font(.system(size: 16, weight: .bold))
                                            .frame(width: 75, alignment: .leading)
                                            .foregroundStyle(.black)
                                        
                                        Spacer()
                                        
                                        Image(systemName: day.iconName)
                                            .symbolRenderingMode(.multicolor)
                                            .font(.title3)
                                        
                                        Spacer()
                                        
                                        HStack(spacing: 4) {
                                            Text(day.lowTemp).opacity(0.7)
                                            Text("/")
                                            Text(day.highTemp).bold()
                                        }
                                        .foregroundStyle(.black)
                                        .frame(width: 90, alignment: .trailing)
                                    }
                                    .padding()
                                    .background(Color.white)
                                    
                                    if day.id != weatherViewModel.dailyForecasts.last?.id {
                                        Divider().background(Color.gray.opacity(0.3))
                                    }
                                }
                            }
                            .cornerRadius(15)
                            .padding(.horizontal)
                            .shadow(color: .black.opacity(0.3), radius: 10)
                        }
                    }
                    .padding(.bottom, 40)
                }
                
                // BACK BUTTON
                if !weatherViewModel.cityName.isEmpty {
                    backButton
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .overlay {
                if weatherViewModel.isLoading {
                    loadingOverlay
                }
            }
            .sheet(isPresented: $showSearchSheet) {
                SearchSheet(weatherViewModel: weatherViewModel, isPresented: $showSearchSheet)
            }
        }
    }

    // MARK: - Subviews
    private var logoSection: some View {
        ZStack {
            Image(systemName: "shield.fill").font(.system(size: 80)).foregroundColor(.yellow)
            VStack(spacing: -2) {
                Text("ON").font(.system(size: 12, weight: .black))
                Text("THA").font(.system(size: 10, weight: .black))
                Text("SET").font(.system(size: 15, weight: .black))
            }.foregroundColor(.black).offset(y: -4)
        }
    }

    private var safetyBanner: some View {
        HStack(spacing: 15) {
            ZStack {
                Image(systemName: "shield.fill").font(.system(size: 45)).foregroundColor(.yellow)
                VStack(spacing: -1) {
                    Text("ON").font(.system(size: 7, weight: .black))
                    Text("THA").font(.system(size: 6, weight: .black))
                    Text("SET").font(.system(size: 9, weight: .black))
                }.foregroundColor(.black).offset(y: -2)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(weatherViewModel.rideSafetyMessage).font(.headline).fontWeight(.black)
                Text(weatherViewModel.cityName.uppercased()).font(.caption2).tracking(2)
            }
            Spacer()
        }
        .padding()
        .background(weatherViewModel.rideSafetyColor.opacity(0.95))
        .cornerRadius(12)
        .foregroundStyle(.white)
        .padding(.horizontal)
    }

    private var backButton: some View {
        Button { weatherViewModel.reset() } label: {
            HStack {
                Image(systemName: "chevron.left")
                Text("Back")
            }
            .fontWeight(.bold).foregroundStyle(.white).padding(.horizontal, 16).padding(.vertical, 8)
            .background(Color.black.opacity(0.7)).clipShape(Capsule())
        }
        .padding(.leading, 20).padding(.top, 10)
    }

    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            ProgressView("ANALYZING...").tint(.yellow).foregroundStyle(.yellow)
        }
    }
}

// MARK: - Search Sheet
struct SearchSheet: View {
    @ObservedObject var weatherViewModel: WeatherViewModel
    @Binding var isPresented: Bool
    @FocusState private var isFieldFocused: Bool
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Search Location")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.top)
                
                TextField("Enter city name", text: $weatherViewModel.searchText)
                    .focused($isFieldFocused)
                    .textFieldStyle(.roundedBorder)
                    .font(.title3)
                    .padding(.horizontal)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.words)
                    .onSubmit {
                        performSearch()
                    }
                
                Button {
                    performSearch()
                } label: {
                    Text("SEARCH WEATHER")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.yellow)
                        .foregroundStyle(.black)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
            }
            .onAppear {
                isFieldFocused = true
            }
        }
    }
    
    private func performSearch() {
        Task {
            await weatherViewModel.searchWeather()
            isPresented = false
        }
    }
}
