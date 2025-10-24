//
//  UIEdgeInsets+Ext.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import UIKit
import SwiftUI

extension UIEdgeInsets {
    func toEdgeInsets() -> EdgeInsets {
        EdgeInsets(top: self.top, leading: self.left, bottom: self.bottom, trailing: self.right)
    }
}
