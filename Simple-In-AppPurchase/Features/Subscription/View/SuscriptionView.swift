//
//  SuscriptionView.swift
//  Simple-In-AppPurchase
//
//  Created by User on 04/05/26.
//

import Foundation
import SwiftUI
struct SubscriptionView: View {
    @EnvironmentObject private var subcriptionVM : SubscriptionViewModel
    var body : some View {
        VStack {
            /// Maincontent
            Maincontent
        }
        
    }
}

// MARK: Subviews
extension SubscriptionView {
    private var Maincontent: some View {
        Text("Subscription View")
    }
    
    
}
