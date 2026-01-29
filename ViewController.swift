//
//  ViewController.swift
//  Airspace
//
//  Created by Tristan Beaton on 11/01/17.
//  Copyright © 2017 Tristan Beaton. All rights reserved.
//

import UIKit
import MapKit

class ViewController: UIViewController {
    
    @IBOutlet weak var map:MKMapView!
    
    let manager = AirspaceManager.shared
    
    var airspaces = [AirspaceOverlay]()

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view, typically from a nib.
        
        self.map.addOverlays(self.airspaces, level: .aboveRoads)
        
        /* manager.load { (data) in
            
            if let airspaces = data["QNH Zones (QNH)"] {
                
                for airspace in airspaces {
                    
                    self.map.add(airspace.polygon, level: .aboveRoads)
                }
            }
        } */
    }
}

extension ViewController : MKMapViewDelegate {
    
    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        
        if let airspace = overlay as? AirspaceOverlay {
            
            let renderer = MKPolygonRenderer(overlay: airspace)
            
            renderer.strokeColor = airspace.defaultColor
            
            renderer.fillColor = renderer.strokeColor?.withAlphaComponent(0.1)
            
            return renderer
        }
        
        return MKOverlayRenderer()
    }
}
