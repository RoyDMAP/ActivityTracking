//
//  MotivationalBanner.swift
//  ActivityTracking
//
//  Created by Roy Dimapilis on 10/22/25.
//

import SwiftUI

struct MotivationalBanner: View {
    let message: String
    
    var body: some View {
        HStack {
            Image(systemName: "star.fill")
                .foregroundColor(.yellow)
                .font(.title2)
            
            Text(message)
                .font(.headline)
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding()
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.blue, Color.purple]),
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 2)
        .padding(.horizontal)
    }
}

struct MotivationalBanner_Previews: PreviewProvider {
    static var previews: some View {
        MotivationalBanner(message: "Great job! Keep moving!")
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
