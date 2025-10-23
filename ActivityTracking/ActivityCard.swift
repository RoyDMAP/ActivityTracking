//
//  ActivityCard.swift
//  ActivityTracking
//
//  Created by Roy Dimapilis on 10/22/25.
//

//
//  ActivityCard.swift
//  ActivityTracking
//
//  Reusable card component for displaying activity metrics
//

import SwiftUI

struct ActivityCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 30))
                    .foregroundColor(color)
                
                Spacer()
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text(value)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                }
                
                Spacer()
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct ActivityCard_Previews: PreviewProvider {
    static var previews: some View {
        ActivityCard(
            title: "Steps",
            value: "1234",
            icon: "figure.walk",
            color: .blue
        )
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
