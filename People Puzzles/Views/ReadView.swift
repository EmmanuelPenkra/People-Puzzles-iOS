//
//  ReadView.swift
//  People Puzzles
//
//  Created by Emmanuel Gyekye Atta-Penkra on 2/1/24.
//

import SwiftUI

struct ReadView: View {
    
    @EnvironmentObject var navigationKitVM: NavigationKitViewModel
    
    var body: some View {
        ZStack (alignment: .topLeading) {
            Button {
                navigationKitVM.dismissView()
            } label: {
                Image(systemName: "chevron.left")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 17.5)
            }
            
            VStack {
                Text("This is your Read")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black)
        .onAppear {
            navigationKitVM.canSwipeAway = true
        }
    }
}

//#Preview {
//    ReadView()
//}
