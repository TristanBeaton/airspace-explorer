//
//  AirspaceCell.swift
//  Nz Airspace
//
//  Created by Tristan on 2/01/17.
//  Copyright © 2017 Tristan Beaton. All rights reserved.
//

import UIKit
import MapKit

@IBDesignable class AirspaceCell: UITableViewCell {
    
    var airspace:Airspace!
    
    var isVisible:Bool = true
    
    override func draw(_ rect: CGRect) {
        
        self.tintColor.setFill()
        
        let center = (rect.height > 50 ? CGPoint(x: 25, y: 25) : CGPoint(x: 25, y: rect.midY))
        
        let path = UIBezierPath(arcCenter: center, radius: 5, startAngle: CGFloat(0).radians, endAngle: CGFloat(360).radians, clockwise: true)
        
        path.fill()
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}

extension CGFloat {
    var radians: CGFloat { return self * .pi / 180 }
    var degrees: CGFloat { return self * 180 / .pi }
}
