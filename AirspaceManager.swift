//
//  AirspaceManager.swift
//  Airspace
//
//  Created by Tristan Beaton on 11/01/17.
//  Copyright © 2017 Tristan Beaton. All rights reserved.
//

import Foundation
import MapKit

class AirspaceManager {

    static var shared = AirspaceManager()

    internal private(set) var tableData = [String: [Airspace]]()

    private var cachedAirspaces = [Airspace]()

    func update(completion: ([AirspaceOverlay]) -> Void) {

        var airspaces = [AirspaceOverlay]()

        tableData.removeAll()
        cachedAirspaces.removeAll()

        guard let url = Bundle.main.url(forResource: "airspace", withExtension: "json") else {
            print("airspace.json not found in bundle")
            completion(airspaces)
            return
        }

        guard let data = try? Data(contentsOf: url) else {
            print("Failed to load airspace.json")
            completion(airspaces)
            return
        }

        guard let json = try? JSONSerialization.jsonObject(with: data, options: []),
              let dict = json as? [String: [String: Any]] else {
            print("Failed to parse airspace.json")
            completion(airspaces)
            return
        }

        var coordinateCount = 0

        for id in dict.keys.sorted() {

            guard let idData = dict[id] else { continue }

            print(id)

            let name = idData["name"] as? String ?? ""
            let lower = idData["lower"] as? Int ?? 0
            let upper = idData["upper"] as? Int ?? 0
            let type = idData["type"] as? String ?? ""
            let boundary = idData["boundary"] as? [[String: Any]] ?? []

            let airspace = Airspace(id: id, name: name, lower: lower, upper: upper, type: type)

            for coordinate in boundary {

                let latitude = coordinate["latitude"] as? Double ?? 0
                let longitude = coordinate["longitude"] as? Double ?? 0
                let center = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)

                if let radius = coordinate["radius"] as? Double,
                   let start = coordinate["start"] as? Int,
                   let end = coordinate["end"] as? Int {
                    // Arc coordinate
                    let clockwise = coordinate["clockwise"] as? Bool ?? true
                    airspace.addArc(center: center, start: start, end: end, radius: radius, clockwise: clockwise)
                } else if let angle = coordinate["angle"] as? Int,
                          let radius = coordinate["radius"] as? Double {
                    // Point coordinate
                    airspace.addPoint(center: center, angle: angle, radius: radius)
                } else {
                    // Line coordinate
                    airspace.addLine(to: center)
                }
            }

            let airspaceType = airspace.type.longAirspaceDescription

            if var existing = tableData[airspaceType] {
                existing.append(airspace)
                existing.sort { $0.id < $1.id }
                tableData[airspaceType] = existing
            } else {
                tableData[airspaceType] = [airspace]
            }

            cachedAirspaces.append(airspace)
            airspaces.append(airspace.polygon)
            coordinateCount += airspace.coordinates.count
        }

        print("Coordinate Count:", coordinateCount)

        completion(airspaces)
    }

    func update(type: String, completion: ([AirspaceOverlay]) -> Void) {

        var airspaces = [AirspaceOverlay]()

        // Filter cached airspaces by type
        for airspace in cachedAirspaces {
            if airspace.type.longAirspaceDescription == type {
                airspaces.append(airspace.polygon)
            }
        }

        completion(airspaces)
    }

    func load(completion: ([String: [Airspace]]) -> Void) {

        // If we have cached data, return it
        if !tableData.isEmpty {
            completion(tableData)
            return
        }

        // Otherwise, load from JSON
        update { _ in }
        completion(tableData)
    }
}

extension String {

    var longAirspaceDescription: String {

        switch self {

        case "CTA":

            return "Controlled Areas (CTA)"

        case "CTR":

            return "Controlled Zones (CTR)"

        case "D":

            return "Danger Areas (D)"

        case "FIR":

            return "Flight Information Region (FIR)"

        case "MBZ":

            return "Mandatory Broadcast Zones (MBZ)"

        case "MOA":

            return "Military Operating Areas (MOA)"

        case "QNH":

            return "QNH Zones (QNH)"

        case "R":

            return "Restricted Areas (R)"

        case "T":

            return "Transit Lanes (T)"

        default:

            return self
        }

    }

}

extension MKMapRect {

    var topLeft: MKMapPoint {

        return self.origin
    }

    var topRight: MKMapPoint {

        return MKMapPoint(x: self.origin.x + self.size.width, y: self.origin.y)
    }

    var bottomLeft: MKMapPoint {

        return MKMapPoint(x: self.origin.x, y: self.origin.y + self.size.height)
    }

    var bottomRight: MKMapPoint {

        return MKMapPoint(x: self.origin.x + self.size.width, y: self.origin.y + self.size.height)
    }

}
