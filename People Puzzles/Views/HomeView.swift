//
//  HomeView.swift
//  People Puzzles
//
//  Created by Emmanuel Gyekye Atta-Penkra on 2/1/24.
//

import SwiftUI

struct HomeView: View {
    
    @StateObject var homeVM = HomeViewModel()
    
    var body: some View {
        VStack (spacing: 0) {
//            GeometryReader { proxy in
            VStack (spacing: 0) {
                Image("logo_text")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 17.5)
                    .padding(20)
                
                ZStack {
                    Text(homeVM.question)
                        .font(.system(size: 16))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.lightGray)
                .cornerRadius(25)
                
                VStack (spacing: 12) {
                    ForEach(homeVM.options, id: \.id) { option in
//                        Button {
//                            homeVM.selectedOption = option.id
//                        } label: {
                            ZStack {
                                Text(option.text)
                                    .font(.system(size: 16))
                                    .multilineTextAlignment(.center)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                            }
                            .frame(height: 75)
                            .frame(maxWidth: .infinity)
                            .background(.defaultGreen)
                            .cornerRadius(25)
                            .transition(.opacity)
                            .opacity(homeVM.selectedOption == nil || homeVM.selectedOption == option.id ? 1 : 0.48)
                            .onTapGesture { _ in
                                if homeVM.selectedOption != nil { return }
                                
                                withAnimation (.easeIn(duration: 0.1)) {
                                    homeVM.selectedOption = option.id
                                }
                                
                                Defaults.General.simpleCountDown(duration: 2) {
                                    homeVM.selectedOption = nil
                                }
                            }
//                        }
                    }
                }
                .padding(.vertical, 12)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 20)
            .padding(.top, (UIApplication.shared.keyWindow?.safeAreaInsets.top ?? 0))
//                .frame(width: proxy.size.width, height: proxy.size.height)
            .background(.darkGray)
            .navigationKitModifier(isPresented: $homeVM.showReadView, edge: .trailing) {
                ReadView()
            }
//            }
//            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    Button {
                        let shareLink = "Hey Robert ! This a mothafuckin invite code for yo app !!!\npeoplepuzzles.co/invite/ballinlikeRobert"
                        Defaults.General.share(items: [shareLink]){ activity in
                            
                        }
                    } label: {
                        VStack {
                            ZStack {
                                Image("plus")
                                    .resizable()
                                    .frame(width: 20, height: 20)
                                    .scaledToFit()
                            }
                            .frame(width: 60, height: 60)
                            .background(.defaultGreen)
                            .cornerRadius(30)
                            
                            Text("invite friends")
                                .font(.system(size: 11))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        }
                    }
                    
                    Button {
                        
                    } label: {
                        VStack {
                            ZStack {
                                Image("contact")
                                    .resizable()
                                    .frame(width: 20, height: 20)
                                    .scaledToFit()
                            }
                            .frame(width: 60, height: 60)
                            .background(.defaultGreen)
                            .cornerRadius(30)
                            
                            Text("contacts")
                                .font(.system(size: 11))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        }
                    }
                    
                    ForEach(homeVM.names, id: \.self) { name in
                        Button {
                            homeVM.showReadView = true
                        } label: {
                            VStack {
                                Image(name)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .cornerRadius(30)
                                
                                Text(name)
                                    .font(.system(size: 11))
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
                .padding(20)
            }
        }
        .background(.black)
        .edgesIgnoringSafeArea(.top)
//        .ignoresSafeArea()
    }
}

//#Preview {
//    HomeView()
//}
