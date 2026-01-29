//
//  Airspace.swift
//  Airspace
//
//  Created by Tristan Beaton on 10/01/17.
//  Copyright © 2017 Tristan Beaton. All rights reserved.
//

import Foundation
import MapKit

// MARK: Classes

final class Airspace {

    var id: String = ""

    var name: String = ""

    var lower: Int = 0

    var upper: Int = 0

    var type: String = ""

    var polygon: AirspaceOverlay {

        var _coordinates = [CLLocationCoordinate2D]()

        for coordinate in self.coordinates {

            _coordinates.append(CLLocationCoordinate2D(coordinate: coordinate))
        }

        let overlay = AirspaceOverlay(coordinates: &_coordinates, count: _coordinates.count)

        overlay.id = self.id

        overlay.name = self.name

        overlay.lower = self.lower

        overlay.upper = self.upper

        overlay.type = AirspaceType(rawValue: self.type) ?? .Unknown

        return overlay
    }

    // Initialisers

    internal private(set) var coordinates = [Coordinate]()

    init() {}

    convenience init(id i: String, name n: String, lower l: Int = 0, upper u: Int = -1, type t: String) {

        self.init()

        self.id = i

        self.name = n

        self.lower = l

        self.upper = u

        self.type = AirspaceType(rawValue: t.components(separatedBy: "/")[0])?.rawValue ?? ""
    }

    var description: String {

        return "Airspace(id: \(self.id), name: \(self.name), lower: \(self.lower.string), upper: \(self.upper.string), type: \(self.type))"
    }

    // Creator Methods

    func addLine(to c: CLLocationCoordinate2D) {

        self.coordinates.append(Coordinate(coordinate: c))
    }

    func addArc(center: CLLocationCoordinate2D, start: Int, end: Int, radius: Double, clockwise: Bool) {

        var coords = [Coordinate]()

        var s = start

        var e = end

        if !clockwise && start < end {
            s += 360
        } else if clockwise && end < start {
            e += 360
        }

        for i in min(s, e) ... max(s, e) {

            coords.append(self.point(center: center, angle: i, radius: radius))
        }

        if !clockwise {
            self.coordinates.append(contentsOf: coords.reversed())
        } else {
            self.coordinates.append(contentsOf: coords)
        }
    }

    func addPoint(center c: CLLocationCoordinate2D, angle: Int, radius: Double) {

        self.coordinates.append(self.point(center: c, angle: angle, radius: radius))
    }

    private func point(center: CLLocationCoordinate2D, angle: Int, radius: Double) -> Coordinate {
        let centerMP = MKMapPoint(center)
        let radiusMeters = radius * 1852
        
        var r = MKMapPointsPerMeterAtLatitude(center.latitude) * radiusMeters
        
        var mp = MKMapPoint(
            x: r * cos(Double(angle - 90) * .pi / 180.0) + centerMP.x,
            y: r * sin(Double(angle - 90) * .pi / 180.0) + centerMP.y)
        
        var distance = centerMP.distance(to: mp)
        
        while Int(round(distance)) != Int(round(radiusMeters)) {
            r = radiusMeters / distance * r
            
            mp = MKMapPoint(
                x: r * cos(Double(angle - 90) * .pi / 180.0) + centerMP.x,
                y: r * sin(Double(angle - 90) * .pi / 180.0) + centerMP.y)
            
            distance = centerMP.distance(to: mp)
        }
        
        return Coordinate(coordinate: mp.coordinate)
    }
}

final class Coordinate {

    var latitude: Double = 0

    var longitude: Double = 0

    init() {}

    convenience init(coordinate: CLLocationCoordinate2D) {

        self.init()

        self.latitude = coordinate.latitude

        self.longitude = coordinate.longitude
    }
}

// MARK: Extensions

extension CLLocationCoordinate2D {

    init(coordinate: Coordinate) {

        self.init(latitude: coordinate.latitude, longitude: coordinate.longitude)
    }
}

extension Int {

    var string: String {

        if self <= 0 {

            if self == -1 {

                return "NOTAM"
            }

            return "SFC"

        } else if self > 0 && self <= 13000 {

            return "\(self)FT"

        } else {

            return "FL\(self/100)"
        }
    }
}

extension UIColor {

    convenience init(hex: HexColor) {
        let components = (
            R: CGFloat((hex.rawValue >> 16) & 0xff) / 255,
            G: CGFloat((hex.rawValue >> 08) & 0xff) / 255,
            B: CGFloat((hex.rawValue >> 00) & 0xff) / 255
        )
        self.init(red: components.R, green: components.G, blue: components.B, alpha: 1)
    }

    convenience init(type: AirspaceType) {

        var hex: HexColor = .black

        switch type {

        case .CommonFrequencyZone:

            hex = .lightBlue

        case .ControlledArea:

            hex = .purple

        case .ControlledZone:

            hex = .blue

        case .DangerArea:

            hex = .red

        case .FlightInformationRegion:

            hex = .black

        case .GeneralAviationArea:

            hex = .lightBlue

        case .LowFlyingZone:

            hex = .lightBlue

        case .MandatoryBroadcastZone:

            hex = .blue

        case .MilitaryOperatingArea:

            hex = .red

        case .ParachuteLandingArea:

            hex = .lightBlue

        case .QNHZone:

            hex = .yellow

        case .RestrictedArea:

            hex = .red

        case .TransitLane:

            hex = .lightBlue

        case .VolcanicHazardZone:

            hex = .red

        case .Unknown:

            hex = .black
        }

        let components = (
            R: CGFloat((hex.rawValue >> 16) & 0xff) / 255,
            G: CGFloat((hex.rawValue >> 08) & 0xff) / 255,
            B: CGFloat((hex.rawValue >> 00) & 0xff) / 255
        )
        self.init(red: components.R, green: components.G, blue: components.B, alpha: 1)
    }

}

// MARK: Data Types

enum HexColor: Int {

    case red        = 0xD8232A

    case blue       = 0x0067A5

    case lightBlue  = 0x77A6CD

    case purple     = 0x812C7C

    case yellow     = 0xFFFF00

    case black      = 0x000000
}

enum AirspaceType: String {

    case CommonFrequencyZone        = "CFZ"

    case ControlledArea             = "CTA"

    case ControlledZone             = "CTR"

    case DangerArea                 = "D"

    case FlightInformationRegion   = "FIR"

    case GeneralAviationArea        = "GAA"

    case LowFlyingZone              = "LFZ"

    case MandatoryBroadcastZone     = "MBZ"

    case MilitaryOperatingArea      = "MOA"

    case ParachuteLandingArea       = "PLA"

    case QNHZone                    = "QNH"

    case RestrictedArea             = "R"

    case TransitLane                = "T"

    case VolcanicHazardZone         = "VHZ"

    case Unknown                    = ""
}
