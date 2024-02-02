//
//  HomeViewModel.swift
//  People Puzzles
//
//  Created by Emmanuel Gyekye Atta-Penkra on 2/1/24.
//

import Foundation

class HomeViewModel: ObservableObject {
    
    @Published var names: [String] = ["billy", "robert", "omid", "tyler"]
    @Published var question: String = "I would rather"
    @Published var options: [Objects.Option] = [
        Objects.Option(id: 1, text: "Have all of the money and freedom in the world"),
        Objects.Option(id: 2, text: "Have good friends who look out for me"),
        Objects.Option(id: 3, text: "Feel a sense of security"),
        Objects.Option(id: 4, text: "Feel a sense of safety"),
    ]
    
    @Published var showReadView = false
//    @Published var selectedOption: String? = nil
    @Published var selectedOption: Int? = nil
}
