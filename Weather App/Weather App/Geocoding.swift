//
//  Geocoding.swift
//  Weather App
//
//  Created by Kadir Duraklı on 17.10.2025.
//

import Foundation
import CoreLocation
import MapKit

protocol GeocodingProvider {
    func reverseGeocode(_ location: CLLocation) async throws -> String?
}

@available(iOS 26, *)
class MapKitGeocoder: GeocodingProvider {
    func reverseGeocode(_ location: CLLocation) async throws -> String? {
        guard let req = MKReverseGeocodingRequest(location: location) else {return nil}
        let items = try await req.mapItems
        let pm = items.first?.placemark
        return pm?.locality ?? pm?.subLocality ?? pm?.administrativeArea ?? pm?.country
    }
}

class LegacyGeocoder: GeocodingProvider {
    private let geocoder = CLGeocoder()
    func reverseGeocode(_ location: CLLocation) async throws -> String? {
        try await withCheckedThrowingContinuation({cont in
            geocoder.reverseGeocodeLocation(location, completionHandler: {placemarks, error in
                if let error {
                    cont.resume(throwing: error); return
                }
                let pm = placemarks?.first
                cont.resume(returning: pm?.locality ?? pm?.subLocality ?? pm?.administrativeArea ?? pm?.country)
            })
        })
    }
}

func makeGeocoder() -> GeocodingProvider {
    if #available(iOS 26, *) { return MapKitGeocoder() }
    else { return LegacyGeocoder() }
}



