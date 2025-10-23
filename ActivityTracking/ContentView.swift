//
//  ContentView.swift
//  ActivityTracking
//
//  Main view displaying activity data
//

import SwiftUI

struct ContentView: View {
    @StateObject private var motionManager = MotionManagerService()  // Changed this line
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Step Count Section
                    ActivityCard(
                        title: "Steps",
                        value: "\(motionManager.stepCount)",
                        icon: "figure.walk",
                        color: .blue
                    )
                    
                    // Distance Section
                    ActivityCard(
                        title: "Distance",
                        value: String(format: "%.2f km", motionManager.distance / 1000),
                        icon: "location.fill",
                        color: .green
                    )
                    
                    // Acceleration Section
                    ActivityCard(
                        title: "Acceleration",
                        value: String(format: "%.2f m/s²", motionManager.acceleration),
                        icon: "speedometer",
                        color: .orange
                    )
                    
                    // Rotation Section
                    ActivityCard(
                        title: "Rotation",
                        value: String(format: "%.2f°", motionManager.rotation),
                        icon: "rotate.3d",
                        color: .purple
                    )
                    
                    // Motivational Message
                    if !motionManager.motivationalMessage.isEmpty {
                        MotivationalBanner(message: motionManager.motivationalMessage)
                    }
                    
                    // Control Button
                    Button(action: {
                        if motionManager.isTracking {
                            motionManager.stopTracking()
                        } else {
                            motionManager.startTracking()
                        }
                    }) {
                        Text(motionManager.isTracking ? "Stop Tracking" : "Start Tracking")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(motionManager.isTracking ? Color.red : Color.blue)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal)
                    
                    // Creator Credit
                    Text("Created by Roy Dimapilis")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.top, 10)
                }
                .padding()
            }
            .navigationTitle("Activity Tracker")
            .onAppear {
                motionManager.requestPermissions()
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
