//
//  LeaseListViewModel.swift
//  MoveProof
//
//  Created by Amelia (iOS Developer) on 2026-02-28.
//  Story 5.5: Sort Leases (Date vs Address)
//

import Foundation
import Observation

@Observable
final class LeaseListViewModel {
    // MARK: - Properties
    
    var sortOption: SortOption {
        didSet {
            // Persist sort preference to UserDefaults
            UserDefaults.standard.set(sortOption.rawValue, forKey: UserDefaultsKey.leaseSortOption)
        }
    }
    
    // MARK: - Initialization
    
    init() {
        // Load saved sort preference from UserDefaults, default to .date
        let savedRawValue = UserDefaults.standard.string(forKey: UserDefaultsKey.leaseSortOption) ?? SortOption.date.rawValue
        self.sortOption = SortOption(rawValue: savedRawValue) ?? .date
    }
    
    // MARK: - Sort Option
    
    enum SortOption: String {
        case date = "date"
        case address = "address"
        
        var displayName: String {
            switch self {
            case .date:
                return "Sort by Date"
            case .address:
                return "Sort by Address"
            }
        }
        
        var accessibilityAnnouncement: String {
            switch self {
            case .date:
                return "Sort option changed to Date"
            case .address:
                return "Sort option changed to Address"
            }
        }
    }
}
