//
//  HomeViewModel.swift
//  Simple-In-AppPurchase
//
//  Created by User on 04/05/26.
//

import Foundation
import Combine
@MainActor
class HomeViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var errorMessege:String?  = nil
    
    
    // DI
    init() {
       
    }
    
    deinit{
        
    }
    
    
}
